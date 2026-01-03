# createDB.PractI.KimL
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

## connect to local SQLite
sqlitefile = "restaurants-db.sqlitedb"

sqlitedb <- dbConnect(RSQLite::SQLite(), sqlitefile)

## List SQLITE Tables
dbListTables(sqlitedb)


### Main
# Enable foreign key constraints,
# dbExecute(db, "PRAGMA foreign_keys = ON")

## Create tables - construct create table definitions
ddls <- c(
  "CREATE TABLE IF NOT EXISTS RestaurantCity (
  cityID INTEGER AUTO_INCREMENT PRIMARY KEY,
  city CHAR(30) NOT NULL,
  state CHAR(2) NOT NULL
  );",

  "CREATE TABLE IF NOT EXISTS Restaurants (
  rid INTEGER AUTO_INCREMENT PRIMARY KEY,
  rname CHAR(50) NOT NULL,
  cityID INTEGER NOT NULL,
  hasService BOOL NOT NULL DEFAULT 0,
  FOREIGN KEY (cityID) REFERENCES RestaurantCity(cityID) ON DELETE CASCADE
  );",

  "CREATE TABLE IF NOT EXISTS Customer (
  customerID INTEGER AUTO_INCREMENT PRIMARY KEY,
  CustomerName CHAR(30) DEFAULT 'Unknown',
  CustomerPhone VARCHAR(10) DEFAULT '0000000000' CHECK(CustomerPhone REGEXP '[0-9]{10}'),
  CustomerEmail VARCHAR(150) NOT NULL CHECK(customerEmail REGEXP '^[a-zA-Z0-9\\._%\\+-]+@[a-zA-Z0-9\\.-]+\\.[a-zA-Z]{2,}$'),
  UNIQUE (CustomerEmail)
  );",

  "CREATE TABLE IF NOT EXISTS RestaurantCustomer (
  rid INTEGER,
  customerID INTEGER,
  LoyaltyMember BOOL DEFAULT 0,
  PRIMARY KEY(rid, customerID),
  FOREIGN KEY (rid) REFERENCES Restaurants(rid) ON DELETE CASCADE,
  FOREIGN KEY (customerID) REFERENCES Customer(customerID) ON DELETE CASCADE
  );",

  "CREATE TABLE IF NOT EXISTS Server (
  ServerEmpID INTEGER AUTO_INCREMENT PRIMARY KEY,
  ServerName CHAR(30) DEFAULT 'Unknown',
  ServerBirthDate DATE CHECK(serverBirthDate < subdate(sysdate(), INTERVAL 18 YEAR)),
  ServerTIN VARCHAR(11) DEFAULT '000-00-0000' CHECK(serverTIN REGEXP '^[0-9]{3}-[0-9]{2}-[0-9]{4}$')
  );",

  "CREATE TABLE IF NOT EXISTS RestaurantServer (
  rid INTEGER,
  ServerEmpID INTEGER,
  StartDateHired DATE NOT NULL DEFAULT (CURDATE()),
  EndDateHired DATE DEFAULT NULL, -- CHECK(EndDateHired > startDateHired OR endDateHired IS NULL)
  HourlyRate DECIMAL(4, 2) CHECK(HourlyRate >= 0) NOT NULL DEFAULT 0,
  PRIMARY KEY(rid, ServerEmpID, StartDateHired),
  FOREIGN KEY (rid) REFERENCES Restaurants(rid) ON DELETE CASCADE,
  FOREIGN KEY (ServerEmpID) REFERENCES Server(ServerEmpID) ON DELETE CASCADE,
  CONSTRAINT check_EndDateHired CHECK(EndDateHired > StartDateHired OR EndDateHired IS NULL)
  );",
  
  "CREATE TABLE IF NOT EXISTS Gender (
  genderCode INTEGER AUTO_INCREMENT PRIMARY KEY,
  Genders CHAR(1) NOT NULL
  );",
  
  "CREATE TABLE IF NOT EXISTS MealDesc (
  mealCode INTEGER AUTO_INCREMENT PRIMARY KEY,
  MealType CHAR(25) NOT NULL
  );",
  
  "CREATE TABLE IF NOT EXISTS PaymentDesc(
  paymentType INTEGER AUTO_INCREMENT PRIMARY KEY,
  PaymentMethod CHAR(25) NOT NULL
  )",
  
  "CREATE TABLE IF NOT EXISTS RestaurantVisits (
  visitID INTEGER AUTO_INCREMENT PRIMARY KEY,
  rid INTEGER,
  ServerEmpID INTEGER,
  customerID INTEGER,
  VisitDate DATE,
  VisitTime TIME,
  mealCode INTEGER NOT NULL,
  WaitTime INTEGER CHECK(WaitTime >= 0) DEFAULT 0,
  FoodBill DECIMAL(6, 2) CHECK(FoodBill >= 0) DEFAULT 0,
  TipAmount DECIMAL(5,2) CHECK(TipAmount >= 0) DEFAULT 0,
  DiscountApplied DECIMAL(4, 2) CHECK(DiscountApplied >= 0) DEFAULT 0,
  paymentType INTEGER NOT NULL,
  orderedAlcohol BOOL DEFAULT 0,
  AlcoholBill DECIMAL(6, 2) CHECK(AlcoholBill >= 0) NOT NULL DEFAULT 0,
  FOREIGN KEY (rid) REFERENCES Restaurants(rid) ON DELETE CASCADE,
  FOREIGN KEY (ServerEmpID) REFERENCES Server(ServerEmpID) ON DELETE CASCADE,
  FOREIGN KEY (customerID) REFERENCES Customer(customerID) ON DELETE CASCADE,
  FOREIGN KEY (mealCode) REFERENCES MealDesc(mealCode) ON DELETE CASCADE,
  FOREIGN KEY (paymentType) REFERENCES PaymentDesc(paymentType) ON DELETE CASCADE
  );",
  
  "CREATE TABLE IF NOT EXISTS VisitParty (
  visitPersonID INTEGER AUTO_INCREMENT PRIMARY KEY,
  visitID INTEGER,
  genderCode INTEGER,
  FOREIGN KEY (visitID) REFERENCES RestaurantVisits(visitID) ON DELETE CASCADE,
  FOREIGN KEY (genderCode) REFERENCES Gender(genderCode) ON DELETE CASCADE
  );",
  
  "CREATE TRIGGER IF NOT EXISTS trg_before_insert_RestaurantVisits_DiscountApplied
  BEFORE INSERT ON RestaurantVisits
  FOR EACH ROW
  BEGIN
  
    DECLARE customer_LoyaltyMember BOOL;

    -- Get the customer's membership status
    SELECT LoyaltyMember INTO customer_LoyaltyMember
    FROM RestaurantCustomer
    WHERE CustomerID = NEW.CustomerID and rid = NEW.rid;

    -- If membership is FALSE and DiscountApplied to visit, raise an error
    IF customer_LoyaltyMember <> TRUE AND NEW.DiscountApplied > 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Customer is not a loyalty member at this restaurant.';
    END IF;
  END;"
)

# loop through ddl commands and execute in MYSQL
for (ddl in ddls) {
  n <- dbExecute(mysqldb, ddl)
  if (n != 0) {
    print("Error: Unsuccessful - table creation")
  }
}

## List MYSQL Tables - check inserted tables
dbListTables(mysqldb)

# disconnect from SQLite and MYSQL
mysqlstatus <- dbDisconnect(mysqldb)
sqlitestatus <- dbDisconnect(sqlitedb)