# deleteDB.PractI.KimL
# Lori Kim / CS5200 / Northeastern University
# Fall 2025 / Oct 28, 2025


## load required library
library(RMySQL)
library(RSQLite)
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
                  port = db_port_aiven
  )
  
  
  ## List SQLITE Tables
  dbListTables(db)
  return(db)
}

## connect to remote MySQL server and database
## mydb.aiven
mysqldb <- connectMYSQL()


## List MYSQL Tables
dbListTables(mysqldb)

## drop any tables that may already exist
tables <- c("RestaurantCustomer", "RestaurantServer", "VisitParty", "RestaurantVisits",
            "Gender", "MealDesc", "PaymentDesc", "Server", "Restaurants", "Customer", "RestaurantCity")

for (table in tables) {
  exec = paste0("DROP TABLE IF EXISTS ", table) # paste0 does not default " "
  n <- dbExecute(mysqldb, exec)
  if (n != 0) { # returns how many rows were affected
    print("Error: Unsuccessful - table not dropped")
  }
}

## List MYSQL Tables
dbListTables(mysqldb)

# disconnect from MYSQL
mysqlstatus <- dbDisconnect(mysqldb)