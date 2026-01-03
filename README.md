# Practicum I - Restaurant Revenue Data Process
An end-to-end data engineering project simulating a production data platform for restaurant revenue. Includes cloud MySQL database setup, normalized schema design, data ingestion pipelines, reconciliation tests, and reporting dashboards. A pipeline process of extracting, transforming, and loading a data from a denormalized CSV along with a SQLite database of restaurants' visits, revenue, and sales transactions data (synthetically generated) into a normalized database which is designed and built with a logical data model, relational schema, and realization of the relational schema in a MySQL relational database that is hosted with Aiven cloud-server. This program is a simulation of a data pipline that uses ETL to extract data from the denormalized CSV file combined with the SQLite database as a data dump to construct a normalized data schema and database.

### Prerequisites
To be able to run the pipeline, make sure that the following prerequisites are complete:
1. R and R Studio: [Setup](https://www.statology.org/how-to-install-set-up-r/)
2. **Aiven** Database needs to be turned on
  - contact kim.lor@northeastern.edu

## Instructions
1. Clone the repository:  
`git clone https://github.com/lkim016/CS5200-PracticumI.git`
2. Open R Studio project in R Studio
  - Run "deleteDB.PractI.KimL.R"
  - Run "createDB.PractI.KimL.R"
  - Run "loadDB.PractI.KimL.R"
  - Run "configBusinessLogic.PractI.KimL.R"
  - Run "RevenueReport.PractI.KimL.Rmd"

### References
[^1] [^2] [^3] [^4] [^5] [^6] [^7] [^8] [^9] [^10] [^11] [^12]

[^1]: "Working with Vectors and Data Frames in R." Martin Schedlbauer, 14 Feb 2024. http://artificium.us/lessons/06.r/l-6-103-vecs-and-dfs/l-6-103.html. Accessed: 2025-10-20.  
[^2]: "Import Data into R from CSV, TSV, and Excel Files." Martin Schedlbauer, 14 Feb 2024. http://artificium.us/lessons/06.r/l-6-106-load-csv-tsv-excel-files/l-6-106.html. Accessed: 2025-10-20.  
[^3]: "Loops and Iteration in R." Martin Schedlbauer, 14 May 2025. http://artificium.us/lessons/06.r/l-6-108-loops-iteration-in-r/l-6-108.html. Accessed: 2025-10-21.  
[^4]: "Basics of Text & String Processing in R." Martin Schedlbauer, 14 Feb 2024. http://artificium.us/lessons/06.r/l-6-112-text-proc/l-6-112.html. Accessed: 2025-10-21.  
[^5]: "Writing Functions in R." Martin Schedlbauer, 14 Feb 2024. http://artificium.us/lessons/06.r/l-6-121-funcs-in-r/l-6-121.html. Accessed: 2025-10-21.  
[^6]: "Literate Programming with R Notebooks." Martin Schedlbauer, 02 Jul 2025. http://artificium.us/lessons/06.r/l-6-204-r-notebooks/l-6-204.html. Accessed: 2025-10-22.  
[^7]: "Debugging R Code." Martin Schedlbauer, 14 Feb 2024. http://artificium.us/lessons/06.r/l-6-191-debugging/l-6-191.html. Accessed: 2025-10-22.  
[^8]: "Working with Databases in R." Martin Schedlbauer, 14 Feb 2024. http://artificium.us/lessons/06.r/l-6-681-key-value-db-redis-from-r/l-6-301.html. Accessed: 2025-10-22.  
[^9]: "Configure Aiven Cloud MySQL Service and Connect from R." Martin Schedlbauer, 24 Nov 2025. http://artificium.us/lessons/06.r/l-6-941-Aiven-cloudMySQL-from-r/l-6-941.html. Accessed: 2025-10-23.  
[^10]: "Bulk Load Data from CSV into Database in R." Martin Schedlbauer, 14 Feb 2024. http://artificium.us/lessons/06.r/l-6-302-bulkload-data-into-db/l-6-302.html. Accessed: 2025-10-23.  
[^11]: "Dates in R and SQLite." Martin Schedlbauer, 14 Feb 2024. http://artificium.us/lessons/06.r/l-6-306-dates-in-r-and-sql/l-6-306.html. Accessed: 2025-10-23.  
[^12]: "Stored Procedures in MySQL." Martin Schedlbauer, 20 Oct 2025. http://artificium.us/lessons/70.sql/l-70-907-stored-procs-mysql/l-70-907.html. Accessed: 2025-10-23.  