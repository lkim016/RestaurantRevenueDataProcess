# configBusinessLogic.PractI.KimL
# Lori Kim / CS5200 / Northeastern University
# Fall 2025 / Oct 28, 2025

library(RMySQL)
library(DBI)

# clean workspace enviornment
rm(list=ls())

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
                  port = db_port_aiven,
                  client.flag = CLIENT_MULTI_STATEMENTS
                  )
  
  
  ## List SQLITE Tables
  dbListTables(db)
  return(db)
}

## Functions
#' Build SP Def SQL
#' 
#' This function builds the string for the stored procedure sql statement definition
#'
#' @param spName str - the name of the stored procedure
#' @param tables vector - the table names as a vector
#' @return Returns the pieced stored procedure definition statement
buildSPDefSql <- function(spName, tables) {
  # get MYSQL table column definitions
  insertSql = c()
  paramDef = c()
  colnum = 0
  for (table in tables) {
    query = paste("SHOW COLUMNS FROM", table, ";", collapse = " ")
    tableDefDf = dbGetQuery(mysqldb, query)
    
    cols = tableDefDf$Field
    colSql = paste(cols, collapse = ", ")
    print(cols)
    
    paramName = rep("val", times = length(cols))
    paramNum = c(1 : length(cols))
    paramNum = paramNum + colnum
    colnum = colnum + length(cols)
    vParams = sprintf("%s%s", paramName, paramNum)
    
    paramSql = paste(vParams, collapse = ", ")
    paramDef = c(paramDef, paste(sprintf("IN %s %s", vParams, tableDefDf$Type), collapse = ", "))
    
    insertSql = c(insertSql, paste("insert into", table, "(", colSql,") VALUES
  (", paramSql ,");", collapse = " "))
  }
  
  paramDefSqls = paste(paramDef, collapse = ", ")
  insert = paste(insertSql, collapse = " ")
  result = paste("CREATE PROCEDURE", spName, paste0("(", paramDefSqls, ")"),
                 "BEGIN", insert, "END;", collapse = " ")
  
  return(result)
}


#' Check Values
#' 
#' This function compares the values of resulting insert against the input values
#'
#' @param test str - the name of the table which identifies the test
#' @param v vector - the result and the expected
#' @return Returns a string that indicates if the test was a success or not
checkValues <- function(test, v) {
  if (v[[1]] == v[[2]]) {
    return(paste(test, "works - insert values match MYSQL result", collapse = " "))
  } else {
    return(paste(test, "results do not match", collapse = " "))
  }
}

# MYSQL connection
mysqldb = connectMYSQL()

# Adds a new visit to the database. Name the stored procedure `storeVisit`. The stored procedure should take arguments
# for the restaurant, customer, date of visit, party size, food and alcohol bill, and any other information required.
# You may assume that the server, customer, and restaurant already exist in the appropriate tables
# (so you can pass their PK values). Show that the stored procedure works.

# drop storeVisit(..) procedure
spNames = c("storeVisit", "storeNewVisit")
for (spName in spNames) {
  ddl = paste("DROP PROCEDURE IF EXISTS", spName,";", collapse = " ")
  rs <- dbExecute(mysqldb, ddl)
}

tables = c("RestaurantVisits")

# build insert values - get already existing server, customer, and restaurant values for insert
valSql = ""
for (table in tables) {
  select = paste("select rv.rid, rv.ServerEmpID, rv.customerID from",
                 table,
                 "rv where rv.rid is not null and rv.ServerEmpID is not null and rv.customerID is not null limit 1;"
                 , collapse = " ")
  vals <- dbGetQuery(mysqldb, select)
  vals = c("NULL", vals$rid, vals$ServerEmpID, vals$customerID, paste0("'", format(Sys.Date(), "%Y-%m-%d"), "'")
           , paste0("'", format(Sys.time(), "%H:%M:%S"), "'"), 2, 50, 5.47, 1.50, 0.1, 1, 1, 4.25)
  valStr = paste(vals, collapse = ", ")
  valSql = paste(valSql, valStr, collapse = ", ")
  valSql = trimws(valSql)
}

print(valSql)


# build stored procedure definition query and execute definition
sql = buildSPDefSql(spNames[1], tables)
print(sql)
rs <- dbExecute(mysqldb, sql)

# execute stored procedure
sql = paste("CALL", spNames[1], paste0("(", valSql,");"), collapse = " ")
rs <- dbExecute(mysqldb, sql)
print(rs)



# disconnect from MYSQL - need to disconnect after the stored procedure
dbDisconnectStatus = dbDisconnect(mysqldb)

# MYSQL
mysqldb = connectMYSQL()


# Show that the stored procedure works.
select = paste("select * from",
               table,
               "rv order by visitID desc limit 1;"
               , collapse = " ")
check <- dbGetQuery(mysqldb, select)
checkStr = paste(check[2:length(check)], collapse = ",")
valStr = paste(vals[2:length(vals)], collapse = ",")
valStr = gsub("'", "", valStr)
print(checkStr)
print(valStr)
checkVals = c(checkStr, valStr)
checkMsg = checkValues("Stored Procedure 1", checkVals)
print(checkMsg)

# delete inserted row
select = paste("select max(visitID) from", table, collapse = " ")
id <- dbGetQuery(mysqldb, select)[1, 1]
ddl = paste("DELETE FROM", table, "WHERE visitID =", id, ";", collapse = " ")
rs <- dbExecute(mysqldb, ddl)

# check deletion of inserted row
select = paste("select count(visitID) from", table, collapse = " ")
id <- dbGetQuery(mysqldb, select)[1, 1]
print(paste0(table, " Count: ", id))



# Adds a new visit to the database. Name the stored procedure `storeNewVisit`. The stored procedure
# should take arguments for the restaurant, customer, date of visit, party size, food and alcohol bill,
# and any other information required., but you should not assume that the server, customer, and restaurant
# already exist in the appropriate tables (so you can pass their PK values), but that they may need to be
# added if they do not already exist. Show that the stored procedure works.

tables = data.frame(names = c("Restaurants", "Server", "Customer", "RestaurantVisits"),
                    idcolnames = c("rid", "ServerEmpID", "customerID", "visitID"))

# build insert values - build new server, customer, and restaurant values for insert
vals = c()
for (table in tables$names) {
  if (table %in% tables$names[[1]]) {
    vals = c(vals, c("NULL", "'Chipotle'", 1, 1))
    next
  } else if (table %in% tables$names[[2]]) {
    birthdate = as.Date("02/23/1999", "%m/%d/%Y")
    vals = c(vals, c("NULL", "'Winterland, Selena'", paste0("'", format(birthdate, "%Y-%m-%d"), "'"), "'123-55-7891'"))
    next
  } else if (table %in% tables$names[[3]]) {
    vals = c(vals, c("NULL", "'Sam Washer'", "'2224569923'", "'sam.w123@yahoo.com'"))
    next
  } else if (table %in% tables$names[[4]]) {
    selectTables = tables$names[-length(tables$names)]
    ids = c()
    for (i in 1:length(selectTables)) {
      select = paste("select max(", tables$idcolnames[i],") from",
                     selectTables[i],
                     ";"
                     , collapse = " ")
      id <- dbGetQuery(mysqldb, select)
      ids = c(ids, id)
    }
    vals = c(vals, c("NULL", ids[1], ids[2], ids[3], paste0("'", format(Sys.Date(), "%Y-%m-%d"), "'")
             , paste0("'", format(Sys.time(), "%H:%M:%S"), "'"), 1, 16, 20.55, 0, 0.2, 3, 0, 0))

  }
  
}


valSql = paste(vals, collapse = ", ")


# build stored procedure definition query and execute definition
sql = buildSPDefSql(spNames[2], tables$names)
print(sql)
rs <- dbExecute(mysqldb, sql)

# execute stored procedure
sql = paste("CALL", spNames[2], paste0("(", valSql,");"), collapse = " ")
rs <- dbExecute(mysqldb, sql)
print(rs)

# check MYSQL result against valSQL

# Show that the stored procedure works.
# get the columns and replace the ids with "NULL" and remove "'"
check = c()
i = 1
for (table in tables$names) {
  select = paste("select * from",
                 table,
                 "rv order by", tables$idcolnames[[i]], "desc limit 1;"
                 , collapse = " ")
  sResult = dbGetQuery(mysqldb, select)
  result = c("NULL", sResult[2: length(sResult)])
  check <- c(check, result)
  i = i + 1
}
checkStr = paste(check, collapse = ", ")
valStr = gsub("'", "", valSql)
print(checkStr)
print(valStr)
checkVals = c(checkStr, valStr)
checkMsg = checkValues("Stored Procedure 2", checkVals)
print(checkMsg)

# delete inserted row
i = 1
for (table in tables$names) {
  select = paste("select max(", tables$idcolnames[[i]], ") from", table, collapse = " ")
  id <- dbGetQuery(mysqldb, select)[1, 1]
  ddl = paste("DELETE FROM", table, "WHERE", tables$idcolnames[[i]],"=", id, ";", collapse = " ")
  rs <- dbExecute(mysqldb, ddl)
  
  
  # check deletion of inserted row
  select = paste("select count(", tables$idcolnames[[i]], ") from", table, collapse = " ")
  id <- dbGetQuery(mysqldb, select)[1, 1]
  print(paste0(table, " Count: ", id))
  
  i = i + 1
}


# disconnect from MYSQL
dbDisconnectStatus = dbDisconnect(mysqldb)