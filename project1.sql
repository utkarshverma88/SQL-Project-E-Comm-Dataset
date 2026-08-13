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

select * from e_comm_dataset;

/* Customers at edge of churning in the top 10% of highest spender. */
WITH riskycustomer as (
SELECT CustomerID, Gender, CashbackAmount, DaySinceLastOrder, Complain, SatisfactionScore, 
NTILE(10) OVER(ORDER BY CashbackAmount DESC) as decline FROM e_comm_dataset where OrderCount >= 1
)
SELECT CustomerID, Gender, CashbackAmount, DaySinceLastOrder, Complain, SatisfactionScore
FROM riskycustomer where decline = 1 and (DaySinceLastOrder >= 10 and Complain >= 1) and SatisfactionScore <= 2
order by DaySinceLastOrder desc,CashbackAmount desc;

/* Analyze long tenure customer activity drop over time and hikes. */ 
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

/* Matrix showing login device and categories yield the highest but suffer worst user friction. */
select PreferredLoginDevice, PreferedOrderCat,
count(CustomerID) as customer_count,
round(avg(HourSpendOnApp),2) as avg_time_on_app,
round(sum(Complain) * 100.00 / count(CustomerID), 2) as complaint_percentage,
round(avg(CashbackAmount), 2) as avg_cashback
from e_comm_dataset group by PreferredLoginDevice, PreferedOrderCat having count(CustomerID) > 10
order by complaint_percentage desc;



