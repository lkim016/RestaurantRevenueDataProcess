# loadDB.PractI.KimL
# Lori Kim / CS5200 / Northeastern University
# Fall 2025 / Oct 28, 2025
# Reference: https://www.geeksforgeeks.org/r-language/how-to-write-entire-dataframe-into-mysql-table-in-r/

library(sqldf)
library(RMySQL)
library(DBI)
library(lubridate)

# clean workspace enviornment
rm(list=ls())
# set sqldf option to force sqldf to use SQLite as its backing store
options(sqldf.driver = "SQLite")

## Functions
#' Connect CSV
#' 
#' CSV - original dataset connection
#' This function reads the csv file into a dataframe.
#'
#' @param file str - filename of csv to connect to.
#' @return Returns the read in csv file as a dataframe
connectCSV <- function(file) {
  
  # file name and url of csv to connect to
  # fn <- "https://s3.us-east-2.amazonaws.com/artificium.us/datasets/restaurant-visits-200.csv"
  df <- read.csv(file = file,
                      header = T,
                      stringsAsFactors = F
  )
  return(df)
}


#' Connect SQLite
#' 
#' SQLite - Restaurants table connection
#' This function connects to the SQLite restaurants table.
#'
#' @param file str - filename of sqlite file to connect to.
#' @return Returns the read in csv file as a dataframe
connectSQLite <- function(file) {
  
  db <- dbConnect(RSQLite::SQLite(), file)
  
  ## List SQLITE Tables
  dbListTables(db)
  return(db)
}


#' Connect MYSQL
#' 
#' MYSQL - aiven connection
#' This function connects to the MYSQL tables.
#'
#' @return Returns the MYSQL db connection
connectMYSQL <- function() {
  
  ## define settings
  db_host_aiven <- "cs5200-mysql-dev-northeastern-1b67.b.aivencloud.com"
  db_port_aiven <- 20430
  db_name_aiven <- "defaultdb"
  db_user_aiven <- "avnadmin"
  db_pwd_aiven <- "AVNS_nyJSRycCmy4w02ev_Bf"
  
  ## connect to remote MySQL server and database
  ## mydb.aiven
  db <- dbConnect(RMySQL::MySQL(),
                  user = db_user_aiven,
                  password = db_pwd_aiven,
                  dbname = db_name_aiven,
                  host = db_host_aiven,
                  port = db_port_aiven
  )
  
  
  ## List SQLITE Tables
  dbListTables(db)
  return(db)
}


#' Get Search Cols
#' 
#' This function searches for the csv columns using regexp to build sql INSERT.
#'
#' @param search str - the search strings to match to the columns.
#' @param cols vector - the csv dataframe column name vector to search through
#' @return Returns the searched for csv column names as a vector
getSearchCols <- function(search, cols) {
  vColIndex = grep(search, cols, ignore.case = TRUE)
  
  result = c()
  if (length(vColIndex) > 0) {
    for (i in vColIndex) {
      result = c(result, cols[i])
    }
  }
  return(result) # returns vector of matching column names
}


#' Build DF Select
#' 
#' This function constructs an R dataframe select statement string for sqldf
#'
#' @param part1 str - the sql "select" statement part
#' @param colStr str - the specified column names to "select"
#' @param table str - the table to sql select from
#' @return Returns the complete sql "select" statement
buildDfSelect <- function(part1, colStr, table) {
  part2 = paste0("FROM '", table, "';")
  result = paste(part1, colStr, part2, collapse = " ")
  return(result)
}


#' Build SQL Select
#' 
#' This function constructs a SQL select statement string for dbGetQUery
#'
#' @param part1 str - the sql "select" statement part
#' @param colStr str - the specified column names to "select"
#' @param table str - the table to sql select from
#' @return Returns the complete sql "select" statement
buildSqlSelect <- function(part1, colStr, table) {
  part2 = paste0("FROM ", table, ";")
  result = paste(part1, colStr, part2, collapse = " ")
  return(result)
}


#' Convert Str To Date
#' 
#' This function converts string dates to date value
#'
#' @param strDates str - the vector of string dates to convert to date type
#' @return Returns the converted dates as a vector
convertStrToDate <- function(strDates) {
  # dates <- as.Date(strDates, format = "%m/%d/%Y") # ServerBirthDate
  # dates <- as.Date(strDates, format = fmt)
  dates <- as.Date(parse_date_time(strDates, orders = c("ymd", "dmy", "mdy")))
  result = format(dates, "%Y-%m-%d")
  return(result)
}

#' Get MYSQL Cols
#' 
#' This function queries specified MYSQL table
#'
#' @param db obj - the MYSQL db connection
#' @param table str - the table to sql select from
#' @return Returns the column names as a vector
getMYSQLCols <- function(db, table) {
  select <- buildSqlSelect("select", "*", table)
  mysqldf <- dbGetQuery(db, select)
  result = colnames(mysqldf)
  return(result)
}


#' Clean Data
#' 
#' This function cleans the dataset that has been built guided by
#' the MYSQL table column definitions
#'
#' @param db obj - the MYSQL db connection
#' @param tableID str - the identifying MYSQL table name
#' @param data df - the dataframe built from the original csv
#' @return Returns the cleaned dataframe for sql insert
cleanData <- function(db, tableID, data) { # tableID is either from the search or from the mysqlTable to clean the data accordingly
  
  # get MYSQL table column definitions
  query = paste("SHOW COLUMNS FROM", tableID, ";", collapse = " ")
  tableDefDf = dbGetQuery(db, query)
  
  vCols = colnames(data)
  ## General cleaning
  # drop rows that have all NA in columns of row - "NULL" will be ok since is not NA
  data <- data[!rowSums(is.na(data)) == ncol(data), ]
  # clean df - remove leading and trailing spaces
  data[] <- lapply(data, function(x) {
    if (is.character(x)) {
      x <- trimws(x)                   # remove leading/trailing
      gsub("\\s+", " ", x)             # replace multiple spaces with single
    } else x
  })
  
  # drop whole row if key column is NA
  for (col in vCols) { # loop through each column
    # access row in tableDef
    keyDef = tableDefDf[tableDefDf$"Field" == col, ]$"Key"
    typeDef = tableDefDf[tableDefDf$"Field" == col, ]$"Type"
    nullDef = tableDefDf[tableDefDf$"Field" == col, ]$"Null"
    
    # need to do data[[col]] not data$col for access issue reasons
    if(grepl("pri|uni", keyDef, ignore.case = TRUE) & grepl("no", nullDef, ignore.case = TRUE)) {
      data <- data[!is.na(data[[col]]), ] # need this to remove rows with primary keys that have a NULL
    }
    
    # table-column cleaning by column type
    if (grepl("char", typeDef, ignore.case = TRUE)) {
      # convert value to have \'%s\' for SQL INSERT
      data[[col]] <- gsub("'", "''", data[[col]]) # escape single ' in rname
      data[[col]] <- ifelse(is.na(data[[col]]), data[[col]], sprintf("\'%s\'", data[[col]]) )
    } else if (grepl("date", typeDef, ignore.case = TRUE)) {
      
      data[[col]] <- convertStrToDate(data[[col]]) # converts StartDateHired to proper sql date format
      
      data[[col]] <- ifelse(is.na(data[[col]]), data[[col]], sprintf("\'%s\'", data[[col]]) )
    } else if (grepl("tinyint", typeDef, ignore.case = TRUE)) {
      data[[col]] <- as.numeric(ifelse(grepl("yes|true", data[[col]], ignore.case = TRUE), 1, 0) ) # change yes/no to bool
    } else if (grepl("time", typeDef, ignore.case = TRUE)) {
      data[[col]] <- as.POSIXct(data[[col]], format = "%H:%M") #  convert strings to suitable time format
      data[[col]] <- strftime(data[[col]], format = "%H:%M:%S") # format to insert into sql
      
      data[[col]] <- ifelse(is.na(data[[col]]), data[[col]], sprintf("\'%s\'", data[[col]]) )
    }
    
    # table-column cleaning by name
    if (grepl("phone", col, ignore.case = TRUE)) {
      data[[col]] <- gsub("[^0-9]", "", data[[col]]) # converts CustomerPhone to proper format
    }
    if (grepl("^waittime$|bill$|tip^|^discount", col, ignore.case = TRUE)) {
      data[[col]] <- ifelse(data[[col]] < 0, 0, data[[col]])
    }
  }
  
  data[] <- lapply(data, function(x) replace(x, is.na(x), "NULL")) # convert all NA to NULL
  
  
  return(data)
}

#' Build Table From Search
#' 
#' This function cleans the dataset that has been built guided by
#' the MYSQL table column definitions
#'
#' @param search str - the search string to get the relevant column names from the df
#' @param mysqlTable str - the identifying MYSQL table name
#' @param df df - the dataframe to build insert dataset from
#' @param autoIncColName str - the new column that needs to be set as NULL for AUTO_INCREMENT
#' @return Returns the extracted dataset
buildTableFromSearch <- function(search, mysqlTable, df, autoIncColName) {
  
  tableStr = deparse(substitute(df)) # turn variable name into string
  cols <- colnames(df)
  vCols <- getSearchCols(search, cols)
  
  colStr <- paste(vCols, collapse = ",")
  # build SELECT statement - get the distinct csv data
  query = buildDfSelect("SELECT DISTINCT", colStr, tableStr)
  data = sqldf(query)
  
  
  if (!is.na(autoIncColName)) {
    dfrow = nrow(data)
    
    vCols = c(autoIncColName, vCols)
    newCol = rep("NULL", times = dfrow)
    data <- cbind(newCol, data)
    colnames(data) <- vCols
  }
  
  return(data)
}


#' Build Table From Search
#' 
#' This function constructs a sql insert VALUE statement using sprtinf
#' for each insert value dynamic to its table column position in MYSQL insert statement
#'
#' @param colnames str - the MYSQL column names for insert position
#' @param cleanedData df - the extracted, transformed, and cleaned dataset
#' @return Returns the sql insert VALUE statement PORTION
#' @ref:  https://www.geeksforgeeks.org/r-language/how-to-write-entire-dataframe-into-mysql-table-in-r/
buildInsertDDL <- function(colnames, cleanedData) {
  
  combStr = paste(apply(cleanedData, 1, function(row){
    result = c()
    for (i in 1:length(row)) {
      val = row[i]
      if (i == 1) {
        string = sprintf("(%s", val)
        result = c(string)
        next
      }
      if (i == length(colnames)) {
        fmt = "%s)" #"\'%s\')"
        string = sprintf(fmt, val)
        result = c(result, string)
        next
      }
      fmt = "%s" # "\'%s\'"
      string = sprintf(fmt, val)
      result = c(result, string)
    }
    return(result)
  }), collapse = ",")
  
  return(combStr)
}


# insert finalized data into MYSQL
insertData <- function(cols, df) {
  # build INSERT statement
  colStr = paste(cols, collapse = ",")
  insertVals <- buildInsertDDL(cols, df)
  
  query <- paste("insert into", mysqlTable,"(", colStr, ") VALUES", collapse = " ")
  finalQuery <- paste0(query, insertVals)
  
  # execute INSERT statement
  sendStatus <- dbExecute(mysqldb, finalQuery)
  
  # sql check
  select <- paste("select * from", mysqlTable, ";", collapse = " ")
  # Sample query: check Customer table inserts
  data <- dbGetQuery(mysqldb, select)
  
  
  count = dbGetQuery(mysqldb, paste("DESCRIBE", mysqlTable, ";", collapse = " "))
}

## Connections
# csv df
fn <- "restaurant-visits-179719.csv"
df.orig = connectCSV(fn)

# clean original data
df.orig[df.orig == ""] <- NA # convert empty string value to NA

# SQLite
sqlitefile = "restaurants-db.sqlitedb"
sqlitedb = connectSQLite(sqlitefile)

# SQLite df
select <- "select * from restaurants;"
restaurantdf <- dbGetQuery(sqlitedb, select)

# MYSQL
mysqldb = connectMYSQL()


## Truncate MYSQL tables
execStatus = dbExecute(mysqldb, "SET FOREIGN_KEY_CHECKS = 0;")
# List MYSQL Tables
tables <- dbListTables(mysqldb)

for (table in tables) {
  exec = paste0("TRUNCATE TABLE ", table) # paste0 does not default " "
  n <- dbExecute(mysqldb, exec)
  if (n != 0) { # returns how many rows were affected
    print("Error: Unsuccessful - table not truncated")
  }
}


################################################################################## MAIN
# structural Modifications:

# missing values or unreasonable values
# restaurant to serverEmpID
# - why might there not be a server info at a restaurant for a visit?

# restaurant to customer
# - why might there not be a customer info at a restaurant for a customer?

# PartySize might have value of 99 and doesn't match Genders count

### Base Tables
# 1. insert into Customer
mysqlTable = "Customer"
search = "customer"
autoColName = "customerID"
df = buildTableFromSearch(search, mysqlTable, df.orig, autoColName)
# only select MYSQL table columns and reorder data to match MYSQL table column order
cols = getMYSQLCols(mysqldb, mysqlTable)
df <- subset(df, select = cols)
df <- df[cols]
# clean the data to insert into MYSQL
cleandf <- cleanData(mysqldb, mysqlTable, df)
# insert data into MYSQL
insertData(cols, cleandf)


# 2. insert into RestaurantCity
mysqlTable = "RestaurantCity"
search = "state|city"
autoColName = "cityID"
# if need to build data from search of csv - add auto_increment PK
df = buildTableFromSearch(search, mysqlTable, restaurantdf, autoColName)
# only select MYSQL table columns and reorder data to match MYSQL table column order
cols = getMYSQLCols(mysqldb, mysqlTable)
df <- subset(df, select = cols)
df <- df[cols]
# clean the data to insert into MYSQL
cleandf <- cleanData(mysqldb, mysqlTable, df)
# insert data into MYSQL
insertData(cols, cleandf)


# 3. insert into Server
mysqlTable = "Server"
search = "server"
autoColName = NA
df = buildTableFromSearch(search, mysqlTable, df.orig, autoColName)
# only select MYSQL table columns and reorder data to match MYSQL table column order
cols = getMYSQLCols(mysqldb, mysqlTable)
df <- subset(df, select = cols)
df <- df[cols]
# clean the data to insert into MYSQL
cleandf <- cleanData(mysqldb, mysqlTable, df)
# insert data into MYSQL
insertData(cols, cleandf)


# 4. insert into MealDesc
mysqlTable = "MealDesc"
search = "meal"
autoColName = "mealCode"
df = buildTableFromSearch(search, mysqlTable, df.orig, autoColName)
# only select MYSQL table columns and reorder data to match MYSQL table column order
cols = getMYSQLCols(mysqldb, mysqlTable)
df <- subset(df, select = cols)
df <- df[cols]
# clean the data to insert into MYSQL
cleandf <- cleanData(mysqldb, mysqlTable, df)
# insert data into MYSQL
insertData(cols, cleandf)


# 5. insert into PaymentDesc
mysqlTable = "PaymentDesc"
search = "payment"
autoColName = "paymentType"
df = buildTableFromSearch(search, mysqlTable, df.orig, autoColName)
# only select MYSQL table columns and reorder data to match MYSQL table column order
cols = getMYSQLCols(mysqldb, mysqlTable)
df <- subset(df, select = cols)
df <- df[cols]
# clean the data to insert into MYSQL
cleandf <- cleanData(mysqldb, mysqlTable, df)
# insert data into MYSQL
insertData(cols, cleandf)


### FK Derived Tables
# 6. insert into Restaurants
mysqlTable = "Restaurants"
assocTable = c("RestaurantCity")
search = "*"
autoColName = NA
# Extract
df = buildTableFromSearch(search, mysqlTable, restaurantdf, autoColName)
# MYSQL query for associated table
for (table in assocTable) {
  select <- buildSqlSelect("select", "*", table)
  assign(table, dbGetQuery(mysqldb, select))
}
# Transform - merge dfs
# get column names of the MYSQL table to order the df
cols = getMYSQLCols(mysqldb, mysqlTable)
mergedf <- sqldf(paste("select", paste(cols, collapse = ","), "from 'df' as csv
                 left join ", assocTable[1]," mysql1 on csv.city = mysql1.city and csv.state = mysql1.state;", collapse = " "))

mergedf <- subset(mergedf, select = cols)
df <- mergedf[cols]
# Clean
cleandf <- cleanData(mysqldb, mysqlTable, df)
# Load
insertData(cols, cleandf)


# 7. insert into RestaurantVisits
mysqlTable = "RestaurantVisits"
assocTable = c("Restaurants", "Customer", "MealDesc", "PaymentDesc")
search = "restaurant|empid|email|meal|payment|visit|wait|food|tip|discount|alcohol"
autoColName = "visitID"
# Extract
df = buildTableFromSearch(search, mysqlTable, df.orig, autoColName)
# MYSQL query for associated table
for (table in assocTable) {
  select <- buildSqlSelect("select", "*", table)
  assign(table, dbGetQuery(mysqldb, select))
}
# Transform - merge dfs
# get column names of the MYSQL table to order the df
cols = getMYSQLCols(mysqldb, mysqlTable)
mergedf <- sqldf(paste("select", paste(cols, collapse = ","), "from 'df' as csv
                 left join ", assocTable[1]," mysql1 on csv.Restaurant = mysql1.rname
                 left join ", assocTable[2]," mysql2 on csv.CustomerEmail = mysql2.CustomerEmail
                 left join ", assocTable[3]," mysql3 on csv.MealType = mysql3.MealType
                 left join ", assocTable[4]," mysql4 on csv.PaymentMethod = mysql4.PaymentMethod;", collapse = " "))

mergedf <- subset(mergedf, select = cols)
df <- mergedf[cols]
# Clean
cleandf <- cleanData(mysqldb, mysqlTable, df)
# Load
insertData(cols, cleandf)


# 8. insert into RestaurantServer
mysqlTable = "RestaurantServer"
assocTable = c("RestaurantVisits")
search = "empid|startdate|enddate|hourly"
autoColName = NA
# Extract
df = buildTableFromSearch(search, mysqlTable, df.orig, autoColName)
# MYSQL query for associated table
for (table in assocTable) {
  select <- buildSqlSelect("select", "*", table)
  assign(table, dbGetQuery(mysqldb, select))
}
# Transform - merge dfs
# mergedf <- sqldf("select distinct rid, ServerEmpID, ServerName, StartDateHired, EndDateHired, HourlyRate from 'sqlitedata' r join 'csvdata' f on r.rname = f.restaurant;")
# get column names of the MYSQL table to order the df
cols = getMYSQLCols(mysqldb, mysqlTable)
mergedf <- sqldf(paste("select", paste(cols, collapse = ","), "from 'df' as csv
                 join (select distinct rid, ServerEmpID as rvEmpID from ", assocTable[1],") mysql1 on csv.ServerEmpID = mysql1.rvEmpID;", collapse = " "))

mergedf <- subset(mergedf, select = cols)
df <- mergedf[cols]
# Clean
cleandf <- cleanData(mysqldb, mysqlTable, df)
# Load
insertData(cols, cleandf)


# 9. insert into RestaurantCustomer
mysqlTable = "RestaurantCustomer"
assocTable = c("Customer", "RestaurantVisits")
search = "email|loyalty"
autoColName = NA
# Extract
df = buildTableFromSearch(search, mysqlTable, df.orig, autoColName)
# MYSQL query for associated table
for (table in assocTable) {
  select <- buildSqlSelect("select", "*", table)
  assign(table, dbGetQuery(mysqldb, select))
}
# Transform - merge dfs
# mergedf <- sqldf("select distinct rid, ServerEmpID, ServerName, StartDateHired, EndDateHired, HourlyRate from 'sqlitedata' r join 'csvdata' f on r.rname = f.restaurant;")
# get column names of the MYSQL table to order the df
cols = getMYSQLCols(mysqldb, mysqlTable)
mergedf <- sqldf(paste("select", paste(cols, collapse = ","), "from 'df' as csv
                join (select distinct customerID, CustomerEmail as cEmail from ", assocTable[1],") mysql1 on csv.CustomerEmail = mysql1.cEmail
                join (select distinct rid, customerID as rvCustomerID from ", assocTable[2],") mysql2 on mysql1.customerID = mysql2.rvCustomerID;"
                       , collapse = " "))

mergedf <- subset(mergedf, select = cols)
df <- mergedf[cols]
# Clean
cleandf <- cleanData(mysqldb, mysqlTable, df)
# Load
insertData(cols, cleandf)


# 10. / 11. insert into Gender & VisitParty
search = "restaurant|empid|email|visit|foodbill|gender"
autoColName = NA
# Extract
df = buildTableFromSearch(search, mysqlTable, df.orig, autoColName)

visitID = c(1:nrow(df))
df <- cbind(df, visitID)
cols = getMYSQLCols(mysqldb, mysqlTable)
df <- subset(df, select = c("visitID", "Genders"))


countGenders = unlist(lapply(df$"Genders", nchar))
# generate row_number of df
gendersdf = data.frame(visitID = rep(df$"visitID", times = countGenders),
                       Genders = unlist(strsplit(df$"Genders", "")))
# 10. insert into Gender 
mysqlTable = "Gender"
search = "gender"
autoColName = "genderCode"
# Extract
df = buildTableFromSearch(search, mysqlTable, gendersdf, autoColName)
# only select MYSQL table columns and reorder data to match MYSQL table column order
cols = getMYSQLCols(mysqldb, mysqlTable)
df <- subset(df, select = cols)
df <- df[cols]
# clean the data to insert into MYSQL
cleandf <- cleanData(mysqldb, mysqlTable, df)
# insert data into MYSQL
insertData(cols, cleandf)


# 11. insert into VisitParty
mysqlTable = "VisitParty"
assocTable = c("Gender")
search = "*"
autoColName = "visitPersonID"
# Extract
df = buildTableFromSearch(search, mysqlTable, gendersdf, autoColName)
# MYSQL query for associated table
for (table in assocTable) {
  select <- buildSqlSelect("select", "*", table)
  assign(table, dbGetQuery(mysqldb, select))
}
# Transform - merge dfs
# get column names of the MYSQL table to order the df
cols = getMYSQLCols(mysqldb, mysqlTable)
mergedf <- sqldf(paste("select", paste(cols, collapse = ","), "from 'df' as csv
                join", assocTable[1]," mysql1 on csv.Genders = mysql1.Genders;"
                       , collapse = " "))

mergedf <- subset(mergedf, select = cols)
df <- mergedf[cols]
# Clean
cleandf <- cleanData(mysqldb, mysqlTable, df)
# Load
insertData(cols, cleandf)


# disconnect from MYSQL and SQLite
sqlitestatus <- dbDisconnect(sqlitedb)
mysqlstatus <- dbDisconnect(mysqldb)
