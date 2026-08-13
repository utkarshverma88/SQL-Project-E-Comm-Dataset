
# SQL-Project-E-Comm-Dataset



## Project Overview
 
 This project dives deep into a raw, messy e-commerce dataset to transform it into a clean, normalized relational database capable of driving strategic business decisions. Using advanced SQL, the project covers the complete data lifecycle—from chaotic raw data ingestion and rigorous cleaning to schema normalization, exploratory data analysis (EDA), and solving high-impact business queries.

## Objectives
1. **Set up an E comm database:** Create and Populate a E Comm database with provided dataset.  
2. **Data Cleaning:** identify null values and duplicate records.Normalization of the the dataset.  
3. **Exploratory Data Analysis (EDA):** Perform basic exploratory data analysis to understand the dataset.
4. **Business Analysis:** Use SQL to answer specific business questions and derive insights from the sales data.
## Project Structure

### 1. Database Setup
- **Database Creation:** The project starts by creating a database named `project1`.
- **Table Creation**: A table named `e_comm_dataset` is created to store the E comm data. The table structure includes columns for CustomerID, Churn, Tenure, PreferredLoginDevice, CityTier, WarehouseToHome, PreferredPaymentMode, Gender, HourSpendOnApp,NumberOfDeviceRegistered, PreferedOrderCat, SatisfactionScore, MaritalStatus, NumberOfAddress, Complain, OrderAmountHikeFromlastYear, CouponUsed, OrderCount	DaySinceLastOrder and CashbackAmount.

```sql
create database project1;
use project1;
create table e_comm_dataset(
CustomerID int,
Churn int,
Tenure int,
PreferredLoginDevice varchar(100),
CityTier int,
WarehouseToHome int,
PreferredPaymentMode varchar(100),
Gender varchar(7),
HourSpendOnApp int,
NumberOfDeviceRegistered int,
PreferedOrderCat varchar(50),
SatisfactionScore int,
MaritalStatus varchar(25),
NumberOfAddress int,
Complain int,
OrderAmountHikeFromlastYear int,
CouponUsed int,
OrderCount int,	
DaySinceLastOrder int,
CashbackAmount int
);
load data local infile 'C:\\Users\\Acer\\OneDrive\\Desktop\\E Commerce Dataset.csv'
into table e_comm_dataset
fields terminated by ','
optionally enclosed by '"'
lines terminated by '\n'
ignore 1 lines;
/* remove above line id csv data has no header*/
/* loading data can be done GUI but i did i just to try i can do it or not */
```

### 2. Data Exploration & Cleaning
- **Whole Table**: To ytake overall look at the table and plan cleaning procedure.
- **e_comm_dataset1**: A CTE query to look for duplicate records.
- **Disinct Values**: Identify all unique values in the dataset.
- **Replace values**: Replace any values in the dataset which are actually same with one common value.

```sql
select *  from e_comm_dataset;

with e_comm_dataset1 as (
select * , row_number() over (
partition by CustomerID) as row_num from e_comm_dataset
)
select * FROM e_comm_dataset1 where row_num > 1;
/*no duplicate columns found */

set sql_safe_updates = 0;
/*did it to enable updates in table, it has nothing t do with data cleaning. */

select distinct(PreferredLoginDevice) from e_comm_dataset;
update e_comm_dataset set PreferredLoginDevice = 'Mobile Phone' where PreferredLoginDevice = 'Phone';

select distinct(PreferredPaymentMode) from e_comm_dataset;
update e_comm_dataset set PreferredPaymentMode = 'Credit Card' where PreferredPaymentMode = 'CC';
update e_comm_dataset set PreferredPaymentMode = 'Cash on Delivery' where PreferredPaymentMode = 'COD';

update e_comm_dataset set Gender = 'F' where Gender = 'Female';
update e_comm_dataset set Gender = 'M' where Gender = 'Male';

select distinct(PreferedOrderCat) from e_comm_dataset;
update e_comm_dataset set PreferedOrderCat = 'Mobile Phone' where PreferedOrderCat = 'Mobile';
```

### Data Analysis and Findings

1. **Customers at edge of churning in the top 10% of highest spender.**:
```sql
WITH riskycustomer as (
SELECT CustomerID, Gender, CashbackAmount, DaySinceLastOrder, Complain, SatisfactionScore, 
NTILE(10) OVER(ORDER BY CashbackAmount DESC) as decline FROM e_comm_dataset where OrderCount >= 1
)
SELECT CustomerID, Gender, CashbackAmount, DaySinceLastOrder, Complain, SatisfactionScore
FROM riskycustomer where decline = 1 and (DaySinceLastOrder >= 10 and Complain >= 1) and SatisfactionScore <= 2
order by DaySinceLastOrder desc,CashbackAmount desc;
```

2. **Analyze long tenure customer activity drop over time and hikes.**:
```sql
select case
when Tenure <= 6 then "New Customers - upto 6 months"
when Tenure > 6 and Tenure <= 12 then "New Customers - 6 to 12 months"
when Tenure > 12 and Tenure <= 24 then "Customers - 1 to 2 years"
else "Loyal Customers - 2+ Years"
end as customer_categorization,
count(CustomerID) as total_customer,
round(avg(Churn),2) as churn_rate,
round(avg(OrderCount),2) as avg_of_orders,
round(avg(OrderAmountHikeFromlastYear),2) as average_hike_anually
from e_comm_dataset group by 1 order by min(Tenure);
```

3. **Matrix showing login device and categories yield the highest but suffer worst user friction.**:
```sql
Sselect PreferredLoginDevice, PreferedOrderCat,
count(CustomerID) as customer_count,
round(avg(HourSpendOnApp),2) as avg_time_on_app,
round(sum(Complain) * 100.00 / count(CustomerID), 2) as complaint_percentage,
round(avg(CashbackAmount), 2) as avg_cashback
from e_comm_dataset group by PreferredLoginDevice, PreferedOrderCat having count(CustomerID) > 10
order by complaint_percentage desc;
```
## Findings
- **customers Retention**: The dataset includes customers from both gender, while majority customers at the verge of churning are Female but customerswith highest churning rate are Male.
- **Possible inverse relation**: Records indicate churn rate of customer with 2+  years of usage have 0 churn rate and there is decline in average order corresponding to increase in hike aftera year of usage.
- **Friction in Computer users**: Analysis show Computer users are filing most complains regarding services.
## Reports
- **Analysis Summary**: A detailed report summarizing of Findings point towards space for improvement in desktop version of the service.
- **Trend Analysis**: Trend indicate decrease in loss in customers and increase in orders over the time.
## Conclusion

This project serves as a comprehensive introduction to SQL for data analysts, covering database setup, data cleaning, exploratory data analysis, and business-driven SQL queries. The findings from this project can help drive business decisions by understanding sales patterns and customer behavior.

## How to Use

1. **Clone the Repository**: Clone this project repository from GitHub.
3. **Run the Queries**: Use the SQL queries provided in the `project1.sql` file to perform your analysis.
4. **Explore and Modify**: Feel free to modify the queries to explore different aspects of the dataset or answer additional business questions.

## Author - utkarshutkarshverma88

This project is part of my portfolio, showcasing the SQL skills essential for data analyst roles. If you have any questions, feedback, or would like to collaborate, feel free to get in touch!
