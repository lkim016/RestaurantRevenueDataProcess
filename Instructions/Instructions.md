# PRACTICUM I
## Nota Bene
Read the instructions full at least twice from beginning to end before you get started.

> Complete the practicum individually; while you may discuss your approach and share results, you may not share code or collaborate on the code. All of the work must be your own.  
<br>The due date is **October 28 at 11:59pm ET**. Late submissions are accepted (with the usual per day late penalty) until November 6 at 11:59pm ET. No submissions are accepted after this date.  
<br>Work on the practicum for at least three hours every day and use the time during the week prior to the practicum to start working on it, especially the configuration of the MySQL Server and the loading of the data. Do not wait to get started. The average time to complete the practicum is 18-20 hours. Seek help early. Submit often and as soon as you have enough code that works. We will only grade the last submission. Check your submission before you submit and after. A gentle reminder that the average of both practicums must be above 70% to pass this course, so be sure to complete on time and seek help right away.  
<br>Do not procrastinate -- things that appear simple often take more time than expected and, of course, programming is fraught with potholes on the road to success. So plan accordingly. Do not wait until shortly before it is due.

## Learning Objectives
In this practicum you will learn how to:

- configure and connect to a cloud-hosted MySQL from R
- implement a normalized relational schema for an existing data set
- load data from CSV files into a relational database through R
- perform simple analytics with SQL in R using literate programming
## Overview
In this practicum you will build a database to analyze restaurants visits, revenue, and sales transactions. For an existing data set (generated synthetically), you will build a logical data model, a relational schema, realize the relational schema in a MySQL/MariaDB relational database, load data into the database, execute SQL queries, a finally perform some simple analysis of the data. 

More specifically, you will create a (normalized) relational database that has a structure that can accommodate data contained in one (or more) CSV files that may be the result of a data dump from an external party, another database, or generated in some other way. This relational database will be a MySQL (rather than a SQLite) database that is hosted on a cloud-sever so it becomes accessible from anywhere. While we recommend you use Aiven to host the MySQL database, you may use any cloud-based MySQL database server. You will then load the data from the CSV files into the various (normalized) tables in the cloud-based MySQL database. After that the CSV files are no longer used and all of your work and queries will be done against the database.

In practice, it is more likely that you will write a program or SQL script to create the database tables, a different program to load the data from the CSV files into the database, and then write other programs to use the data in the database. In this practicum we are simulating this pipeline by writing multiple R programs as well as R Notebooks.

Read all practicum instructions first; the questions are not necessarily sequential as the process is iterative. So, if a later question requires fields you didn't build in when you first created the table, then go back to the previous code, update the code to create the correct table, and then re-build the table (drop it, then create again). We will grade the database and not the sequence of the creation.

Use the provided time estimates for each tasks to time-box your time. Seek assistance if you spend more time than specified on a task -- you are likely not solving the problem correctly. A key objective is to learn how to look things up, how to navigate complex problems, and how to identify and resolve programming errors.

**Read the Hints & Tips section frequently and before posting questions.**

## Preliminary Tasks & Requirements
Before you start with the tasks below, read the Hints and Tips section below and go back to them often when you encounter problem. Most problems are addressed in that section. Consult the list before contacting us for help as you'll be able to resolve the issue more quickly.

1. Create a new project in R Studio named "CS5200.Practicum-I.LastNameF" where LastName is your last name and F is your first initial, e.g., "CS5200.Practicum-I.SmithJ".

2. Download the (compressed) CSV file [restaurant-visits-179719.csv.zip](https://s3.us-east-2.amazonaws.com/artificium.us/datasets/restaurant-visits-179719.csv.zip) and save it locally to your R Project folder. The CSV file is compressed (zipped) and must be unzipped first before you can load it -- you can do that outside of R.
<br><br>A second (uncompressed) CSV file [restaurant-visits-200.csv](https://s3.us-east-2.amazonaws.com/artificium.us/datasets/restaurant-visits-200.csv) is available for development as the actual CSV file from above is very large and requires significant time to load. You may wish to use this (smaller) data file that is a subset of the full data for development so loading takes less time. This is a common strategy in practice. Eventually, the entire data from all CSV files must be loaded.  
<br>Information about the restaurants is in a SQLite database ([restaurants-db.sqlitedb](https://s3.us-east-2.amazonaws.com/artificium.us/datasets/restaurants-db.sqlitedb)) in the table *restaurants*. Download the SQLite database file so you can connect to it later and associate data from the CSV with data from the SQLite database.  
<br>To download the files, use the right mouse button and choose "Save Link As..." or a similar menu choice on your browser on each link. Do not click on the link as that may cause the browser to try to display the file which is unlikely to work.
<br><br>The data has been artificially generated, so the data is synthetic. If you are interested in the creation process, see [3.981 -- Synthetic Engineering of a Dataset on Restaurant Visits](http://artificium.us/lessons/03.ml/l-3-981-wk-exmpl-synth-restaurant-visit-data/l-3-981.html).

3. Inspect the CSV data file and SQLite database that you downloaded so you are familiar with its columns, data types, and overall structure. You may wish to create a "sandbox" R Notebook in which you can do your inspection; you do not need to submit this notebook.
4. In R Notebooks, all R and SQL code blocks must be named, as shown in the example below. This is necessary so that you can reference your code blocks. The names of code blocks must be unique.
```
```{r nameOfRCodeBlock, eval = T, warning = F}

```{sql nameOfSQLCodeBlock, connection = xDB}
```
You may add any additional block parameters as needed. Code blocks should be echoed (displayed) in your knitted result documents unless otherwise instructed.

5. Use functions to structure your code so that it becomes more readable and easier to develop and debug. Use headers to segment your notebook and add explanations as to what each code block means. Follow common coding practices and format your code so it is readable, and use functions to break down complex code. Echo all your code (although this is not always the right thing to do in practice). Do not print large data frame or query results -- print only a few rows.

> The order of the questions may not necessarily suit the structure of your code, so you can answer questions out of order.

## Part A / Configure Cloud Database
All of your data must be stored in a cloud database, so the database is accessible to not just you. We will use a MySQL database hosted on a cloud provider of your choice, although we recommend [Aiven](http://aiven.io/). While Aiven has some restrictions, we found it to be an easy-to-configure and use database cloud provider.

1. (0 pts / 2.0 hrs) Set up and configure a MySQL Server database on a cloud host. While there are several options and you may choose any MySQL cloud database, we recommend the [free tier](https://aiven.io/free-mysql-database) on [Aiven](http://aiven.io/). Be sure to sign up for the free tier rather than a 30-day trial for a premium tier.
<br><br>Note that you may use SQLite instead of MySQL but you will not get credit for this question nor credit for the question below that asks you to create a stored procedure, as those are not supported in SQLite. If you have difficulty setting up a cloud database, you should use SQLite and continue and resolve the cloud database setup once you've completed all steps of the practicum that are possible with SQLite; that way you do not lose any time.
<br><br><u>**CAUTION:**</u> *Aiven* <u>**does not allow**</u> the use of `dbWriteTable()`; this approach of bulk-loading does not scale, so it should be avoided anyway. So, you must use INSERT SQL statements to write the data into Aiven. In addition, for Aiven, all text fields must be enclosed in single rather than double quotes.
<br><br>
Both Amazon AWS and Google Cloud offer free credits, should you wish to experiment with those in lieu of Aiven, but be sure to monitor usage so you do not exceed the free credit or are prepared to pay (they can be a bit costly, so be careful to suspend your database when not in use and delete it after the Practicum has been graded).
<br><br>A cloud MySQL installation is necessary for us to run your code as we cannot connect to a local installation of MySQL. However, you may use one for testing and development. In a team you obviously must have a cloud installation of MySQL so everyone on the development team connects to the same database; and since you are accessing the database concurrently and making modifications you need to have proper transaction logic in your code.
<br><br>If you cannot set up and connect to a MySQL cloud-host after you have thoroughly debugged the issue, contact us.
<br><br>**Related Lesson:** <u>[6.941 ┆ Configure Aiven Cloud MySQL Service and Connect from R](http://artificium.us/lessons/06.r/l-6-941-Aiven-cloudMySQL-from-r/l-6-941.html)</u>  
<br>If you have created an account on Aiven and a database and you cannot connect, then here's how to debug this:

    1. check to ensure the database service is running (and go to the Aiven console and verify)
    2. check that the parameters are correctly copied
    3. if there's a connection error, then it could be due to a firewall issues -- to test this, upload the connection code (a sandbox that quickly checks) to posit.cloud and run from there
    4. if it runs on posit.cloud and not locally, it is a firewall or anti-virus issue -- us providing a database won't make a difference
    5. if you cannot connect from posit.cloud either, then contact us so we can debug this (it is unlikely that it won't work on posit.cloud; after all, over 600+ students have successfully created and connected to an Aiven database over the past two years)  

The most common reason is that the server hasn't been started. Go to the Aiven console and make sure it's running:

![alt text](image.png)

2. (0 pts / 20 min) Write a small "sandbox" R program to connect to your newly created MySQL database to test the connection. You can use this connection code in Part C below. You do not need to submit this test program. If you have trouble connecting to your cloud MySQL, be sure to disable any firewall or anti-virus software that may be clocking port 3306 (or whatever port the cloud database uses) -- or add the port to the list of open ports in your firewall software configuration.
## Part B / Design Normalized Database
The data in the CSV file contains information about visits to restaurants owned by a restaurant management group. The file is the result of a "data dump" from a third-party SAAS-based point-of-sale system that the restaurant group wants to replace with an internally-built database and web application. The first step is to design a relational database schema that can hold the data. The schema must be normalized to at least 3NF. Follow the steps below in your database design and record the steps in a document (you may use any document writing tool of your choice). Be sure to add your name, course name, semester, and the exact questions you are answering. Be professional in your preparation.  
<br>Create an R Notebook named "designDBSchema.PractI.LastNameF.Rmd" where LastName is your last name and FirstInitial is the first letter of your first name in which to write your answers for your design; use embedded LaTeX for the equations and functional dependencies. When knitted, we should only see your design and normalization approach, but no code (as there is no code in this part).  
1. (2 pts / 1 hr) For the relation represented by all of the columns in the CSV file and the table in the SQLite database, define all functional dependencies and list them.

2. (3 pts / 1 hr) Using the functional dependencies and the rules of normalization, decompose the relational from the CSV and the SQLite database into several relations that all satisfy 3NF; give the relations reasonable names.

3. (5 pts / 1 hr) For the relations resulting from the normalization, create an ERD in the IE (Crow's Feet) notation. Add all attributes, attribute name, primary and foreign keys, data types, and entity descriptions. You may use any modeling tool of your choosing, e.g., LucidChart or mermaid.

4. (0 pts / 10 mins) Embed the ERD into your document.

5. (5 pts / 20 mins) Knit the notebook to PDF (not HTML). Use posit.cloudLinks to an external site. if you cannot knit to PDF locally.
## Part C / Realize Database
1. (0 pts / 10 min) Create an R Script (R Program) named "createDB.PractI.LastNameF.R" where LastName is your last name and FirstInitial is the first letter of your first name, e.g., "createDB.PractI.GilesM.R". Add a header comment containing the name of the program, your name, and current semester.

2. (0 pts / 10 min) In your R Program connect to your cloud-hosted MySQL database as well as the download (local) SQLite database containing restaurant information. If you have difficulty connecting to or setting up MySQL, then use the SQLite database and proceed. You can always come back to this question and change your configuration so that you connect to MySQL. This is the benefit of relational databases: you can easily switch between databases without changing your code. 

3. (10 pts / 1.5 hrs) Using R, realize the 3NF normalized database schema designed in Part B in the cloud MySQL database. Add appropriate constraints, primary key and foreign key definitions. Add either lookup tables for categorical fields that are not Boolean or constraints. After creating the schema, be sure to disconnect from the database. Be sure to only create tables if they do not already exist. Add appropriate default values for each column. Add constraints as appropriate and allow NULL values only when appropriate.
## Part D / Delete Database
1. (0 pts / 10 min) Create an R Script (R Program) named "deleteDB.PractI.LastNameF.R" where LastName is your last name and FirstInitial is the first letter of your first name, e.g., "deleteDB.PractI.GilesM.R". Add a header comment containing the name of the program, your name, and current semester.

2. (4 pts / 30 min) In your R Program connect to your cloud-hosted MySQL database and delete (DROP) all tables if they exist. You can use this program to "re-initialize" your database, before you create the schema again using the program from Part C.
## Part E / Populate Database
1. (0 pts / 10 min) Create an R Script (R Program) named "loadDB.PractI.LastNameF.R" where LastName is your last name and FirstInitial is the first letter of your first name, e.g., "loadDB.PractI.GilesM.R". Add a header comment containing the name of the program, your name, and current semester.

2. (1 pts / 10 min) Load the full data from its CSV file into a dataframe called df.orig. You may use the smaller CSV file for testing for now, but eventually you must load all data.

3. (30 pts / 6 hrs) Using the table definitions from Part C, the data in the dataframe df.orig from above, and the data in the SQLite database, write R code to populate the tables in the cloud MySQL database with the data from the appropriate columns. Load all data, but, for now, you may use the smaller file as it loads faster. Write efficient code -- code that works is great, but it must run fast enough to be useful. Watch for loops as they are slow -- use vector operations instead when possible. Be creative in your programming.
<br><br>Use appropriate default values for missing values. Note that some missing values have a "sentinel value", e.g., 99 is used when the party size is not know or "0000-00-00" is used for some missing dates. There are other such values; identify them and handle them as you believe will work and is reasonable. After loading the data, be sure to disconnect from the database.
<br><br>**All data manipulation and importing work must occur in you R Script. You may not modify the original data outside of R -- that would not be reproducible work**. It may be helpful to create an even smaller subset of the data for development and testing as the full file is quite large and takes time to load.

## Part F / Test Data Loading Process
1. (0 pts / 10 min) Create an R Script named "testDBLoading.PractI.LastNameF.R" where LastName is your last name and FirstInitial is the first letter of your first name, e.g., "testDBLoading.PractI.GilesM.R". Add a header comment containing the name of the program, your name, and current semester.

2. (5 pts / 1.5 hrs) In this R program, load the original CSV into a dataframe and also connect to your databases. Then perform the following tests with appropriate messages indicating whether the results are what is expected: count the number of unique restaurants, customers, servers, and visits in the CSV and compare against the total number of rows in the appropriate tables. Sum up the total amount spent on food, alcohol, and tips in the CSV and compare against the same in the database. Compare your results with your fellow learners.
## Part G / Use Data for Reporting & Analytics
1. (0 pts / 10 min) Create an R Notebook (.Rmd file) named "RevenueReport.PractI.LastNameF.Rmd" where LastName is your last name and FirstInitial is the first letter of your first name, e.g., "RevenueReport.PractI.GilesM.Rmd". Use "Analyze Sales" as the title parameter, "CS5200 Practicum I" as the subtitle, your name as the author, and the current semester as the date. Write an R code chunk to connect to your cloud MySQL database; do NOT load the CSV data nor connect to the SQLite database we provided. Do not echo any code in the knitted document for this or any of the questions below. You must run the report against the full data and not a subset, i.e.,do not run the report against only the data in the "200" CSV.

2. (5 pts / 1.5 hrs) Add a level two (##) header with the title "Analysis by Restaurant". Create a SQL query (using either a SQL or an R code block) against your database to find the total number of visits, total number of unique customers, total number of customers in the loyalty program, and total spent on food and alcohol (but not tips) for each restaurant. Display the result in a nicely formatted table using the **kableExtra** package. Use appropriate headers for the table. The look of the table is up to you. The restaurants should be the rows of the tables.

3. (5 pts / 1 hrs) Add a level two (##) header with the title "Sales & Visit Analytics". Create a SQL query against your database to find the total revenue (food and alcohol sold, but not tips), average per party spent, and average party size by restaurant (for the prior 2 years). Put the restaurants in either the columns or rows. Use code to find the years; do not hard code them, so the document adjusts to new data if re-knitted. Format the result with appropriate table headers using the **kableExtra** package.

4. (5 pts / 2 hrs) Add a level two (##) header with the title "Trend by Year for Florida". Write appropriate queries to construct a line chart that plots year along the x-axis versus total revenue from both food and alcohol across all restaurants in Florida. Adorn the graph with appropriate axis labels, titles, legend, data labels, etc. You should use the standard R `plot()` function; you do not need to use packages such as **ggplot**, **ggplot2**, or **plotly** -- although you may, of course. This [tutorial](https://www.statmethods.net/graphs/scatterplot.html) may help you get started. 

5. (5 pts / 30 min) Knit the notebook to a PDF.

**N.B.** If you cannot knit to PDF after trying to knit on [posit.cloud](http://posit.cloud/). You <u>must</u> knit to PDF.
## Part H / Add Business Logic
1. (0 pts / 10 min) Create an R Script named "configBusinessLogic.PractI.LastNameF.R" where *LastName* is your last name and *FirstInitial* is the first letter of your first name, e.g., "configBusinessLogic.PractI.GilesM.R". Add a header comment containing the name of the program, your name, and current semester.

2. (5 pts / 2 hrs) Create a stored procedure in MySQL (note that if you used SQLite, then you cannot complete this step) that adds a new visit to the database. Name the stored procedure \`storeVisit\`. The stored procedure should take arguments for the restaurant, customer, date of visit, party size, food and alcohol bill, and any other information required. You may assume that the server, customer, and restaurant already exist in the appropriate tables (so you can pass their PK values). Show that the stored procedure works.

3. (5 pts / 2 hrs) Create a stored procedure in MySQL (note that if you used SQLite, then you cannot complete this step) that adds a new visit to the database. Name the stored procedure \`storeNewVisit\`. The stored procedure should take arguments for the restaurant, customer, date of visit, party size, food and alcohol bill, and any other information required., but you should not assume that the server, customer, and restaurant already exist in the appropriate tables (so you can pass their PK values), but that they may need to be added if they do not already exist. Show that the stored procedure works.
## Submission Details
Before submitting your all R programs, R Notebook, and knitted PDF/HTML, complete the self-evaluation rubric (separate "assignment"; see Canvas).

1. All programs must run from start to end and the notebook must knit to PDF, so be sure to test carefully, load any required libraries, and ensure that the code runs sequentially from start to end. Clean your environment (rm(list=ls())) and knit the notebook to ensure there are no out-of-order dependencies and that the notebook will knit for us.
2. Your code has to run, obviously, but it also has to run somewhat efficiently; if everyone else's code runs in less than 10 minutes but yours takes an hour or several hours then clearly it is due to poor programming and not due to the inherent complexity of the problem. We expect that you follow common coding strategies for writing efficient code such as factoring out invariants from loops, not calling functions repeatedly, pre-allocating memory, not copying objects needlessly, not calling expensive functions when simpler ones will do (e.g., call substring() instead of doing regular expressions), use which() when searching, use sqldf only when necessary, batching insertions to reduce round-trip SQL requests, and so forth. These practices are not specific to R, although there are R specific performance issues, but those are less likely to be a concern here. 
3. Create professionally developed code that is well documented, commented, and all chunks in notebooks are labeled.
## Required Next Steps
- Check your submission carefully to ensure the correct files have been submitted
- Complete and submit the self-evaluation rubric
- Schedule demo when (and if) required (aka review or viva voce)

### Hints and Tips
- Ask clarifying questions in the "Practicum I QnA" channel on Teams and ask questions as soon as you encounter them.
- While you need to look up details for functions and R, the solution cannot be found via Google.
- Do not spend extraordinary time on code errors; ask for help if you cannot resolve them within 30-minutes. First through Teams and then by going to TA office hours -- the TAs will alert the instructor if there are doubts they cannot resolve. The TA can help you and answer questions, but they are not your personal tutors; do not rely on them to debug your code. Code small, test often.
- You may use AI assistants as needed but let us know which ones you used and for what; add acknowledgments in your code and you must be able to explain any code you copied or borrowed.
- If you have trouble connecting to your cloud MySQL, be sure to disable any firewall or anti-virus software that may be clocking port 3306 -- or add port 3306 to the list of open ports in your firewall software configuration.
- The function dbWriteTable() is disabled for bulk loading on the MySQL cloud installation on db4free and Aiven. It does work fine for MySQL on freemysqlhosting and AWS RDS.
- Be sure to click the activation link in the email from db4free.net after you create your database; if you get "Access denied..." error messages then you did not activate your account.
- Be sure to shut down your databases if you are not using them; otherwise you might exceed the monthly free time. And, be sure to delete the database after the course is done or you will be billed.
- Enable functions, procedures, and triggers on Amazon AWS RDS: [https://aws.amazon.com/premiumsupport/knowledge-center/rds-mysql-functions/](https://aws.amazon.com/premiumsupport/knowledge-center/rds-mysql-functions/)
- On AWS, if you get errors that the service is not reachable, then you need to edit the "inbound rules" of the security group that is attached to the RDS -- add the MySQL/Aurora type and port range 3306 with cidr 0.0.0.0/0
- If you use **sqldf** for manipulating or querying internal data frames, be mindful of conflicts between SQLite and MySQL; see [mysql - How to use sqldf in R to manipulate local dataframes? - Stack Overflow](https://stackoverflow.com/questions/60117431/how-to-use-sqldf-in-r-to-manipulate-local-dataframes). A potential issue with **sqldf** can occur when you connect to MySQL or a non-SQLite database as **sqldf** attempts to use your existing database connection as a backing store for its data; this will often not work due to security constraints. So, you need to add the R code \`options(sqldf.driver = 'SQLite')\` which forces **sqldf** to use SQLite as its backing store.
- **sqldf** is very slow for querying or extracting data from a data frame as it actually copies the data frame to an in-memory SQLite database and then runs a SQL query; so, only use sqldf is there's no simple way to do a native R "query" with logical operations and `which()` and `any()`, e.g., use sqldf to do grouping but not much else
- If you get errors connecting to MySQL, make sure you have the latest version of R and upgrade R and all packages as necessary.
- Using mixed upper and lower case for table names sometimes causes issues with *dbSendStatement()* and *dbWriteTable()* when using MySQL; make all table names and attributes names fully lower case; SQL is not case sensitive when it comes to keywords like INSERT vs insert BUT it is when it comes to table and attribute names it is case sensitive
- Put columns or tables that contain special character such as period (.) or have names that are keywords into backticks, e.g., ```SELECT `table.condition` FROM `incidents.raw`;```
- If you get a message "Can't initialize character set unknown", see [https://stackoverflow.com/questions/52613809/rmysql-error-cant-initialize-character-set-unknown](https://stackoverflow.com/questions/52613809/rmysql-error-cant-initialize-character-set-unknown) and [https://github.com/pBlueG/SA-MP-MySQL/issues/203](https://github.com/pBlueG/SA-MP-MySQL/issues/203)
- There appears to be a bug in MySQL stored procedures that contain a SELECT as the last statement in the procedure; if you get the message "Commands out of sync; you can't run this command now", you must use INTO with your SELECT; see [https://stackoverflow.com/questions/6583020/mysql-stored-procedure-caused-commands-out-of-sync](https://stackoverflow.com/questions/6583020/mysql-stored-procedure-caused-commands-out-of-sync)
- All your work must be within your programs; we will run your code against your MySQL servers with a blank database (or SQLite if that's what you used) and it has to run from beginning to end; so if you did work outside of your code then we cannot reproduce your work you'll get a grade of 0.
- Before submitting, test that you code runs and your any notebooks that may be required knit in a clean environment. So, remove all objects first by either including this code in the beginning of your R Notebook `rm(list = ls())` or by clearing your environment in R Studio with the menu item *Session/Clear Workspace*.
- Explain your approaches and any manipulations, omissions, deletions, or modifications of data.
- Be sure to install packages within your code (but only if not installed) to ensure they get installed when the graders run your code. Here's an elegant way to do this: [https://statsandr.com/blog/an-efficient-way-to-install-and-load-r-packages/](https://statsandr.com/blog/an-efficient-way-to-install-and-load-r-packages/)
- In R, if you want to change a global variable (one used first outside a function), then you need to use a special assignment operator: <<- instead of <-. 
- Unlike MySQL and other databases, SQLite does not have support for a separate "Boolean" data type; instead Boolean values are stored as integers, although SQLite recognizes the keyword TRUE (1) and FALSE (0) as of version 3.23.0 but those are just synonyms for the integers values 1 (TRUE) and 0 (FALSE).
- If your data frames are not written to the database when you use `dbWriteTable()` then check to see if your data frame contains columns of type *date* -- there may be issues in converting R dates to SQL dates; for more information on this, see Lesson [6.306 Dates in R and SQLite](http://artificium.us/lessons/06.r/l-6-306-dates-in-r-and-sql/l-6-306.html)
- To find version of your database, issue this SQL meta-query from an R code chunk or via MySQL Workbench: `SELECT version()`
- *freemysqlhosting* does not support triggers and has limits on constraints.
- If you are using Google Cloud or AWS MySQL (which are awesome), be sure to suspend when not using and shut down when you are done -- you will continue to be charged and eventually your free credits will run out.
- If you use *freemysqlhosting*, we recommend that you pay for a 100MB upgrade (really cheap, like cost of lunch or dinner out) as otherwise exceeding the 5MB limit may get your account suspended. Alternatively, you could split the data over multiple databases, or you could reduce the size of the CSV so that the database is below 5MB. You may share a single subscription among several students as it allows for up to five independent databases. You may not share the database, of course.
- Notice that for *Aiven* text fields (columns) must be enclosed in single quotes rather than double quotes. This is required for the version of MySQL hosted by *Aiven* (or BlueOcean to be precise).