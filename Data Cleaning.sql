select *
from Sales s;

-- 1. Remove duplicates
-- 2. Standardize the data
-- 3. Null values
-- 4. Remove unnecessary columns


-- *Creating a staging table to avoid working on raw data
create table SALES_STAGING
like Sales;

select *
from SALES_STAGING;

insert sales_staging
select *
from sales;
            

-- *Checking for duplicates and using one row to validate that the results are duplicates 
with Sales_CTE as
(
select *,
ROW_NUMBER() OVER(partition by ss.Transaction_ID, ss.Order_ID,ss.Order_Date,ss.Store_ID) as ROW_NUM
from sales_staging ss)
select *
from Sales_CTE
where ROW_NUM > 1
order by 1;

select ss.Transaction_ID, ss.Order_ID, ss.Customer_ID, ss.Customer_Name, ss.Customer_Age, ss.Customer_Gender, ss.Customer_Segment, ss.Order_Date, ss.Order_Time, ss.Sales_Channel, ss.Store_ID, ss.Store_Name, ss.Country, ss.Region, ss.City, ss.Product_ID, ss.Product_Name, ss.Product_Category, ss.Product_Subcategory, ss.Quantity, ss.Unit_Price, ss.Discount_Percentage, ss.Sales_Amount, ss.Cost_Amount, ss.Profit, ss.Payment_Method, ss.Order_Status, ss.Shipping_Method, ss.Delivery_Days, ss.Return_Flag, ss.Return_Reason, ss.Sales_Representative, ss.Promotion_Code, ss.Customer_Rating, ss.Inventory_Level, ss.Order_Year  
from sales_staging ss 
where ss.Transaction_ID = 'T02015596';


-- Creating a second staging table to remove duplicates 
create table Sales_Staging2 
like sales_staging;
ALTER TABLE Sales_Transactions.sales_staging2 ADD ROW_NUM INT NULL;

insert into sales_staging2 
select *,
ROW_NUMBER() OVER(partition by ss.Transaction_ID, ss.Order_ID,ss.Order_Date,ss.Store_ID) as ROW_NUM
from sales_staging ss;




delete 
from sales_staging2 
where ROW_NUM > 1;

select *
from sales_staging2 ss 
where ss.ROW_NUM > 1;

-- Fixing the format
select distinct ss.Customer_Gender 
from sales_staging2 ss 

update sales_staging2 ss 
set Customer_Gender = 'Non Binary'
where ss.Customer_Gender  = 'NON-binary';


-- Updating The date and time formats
ALTER TABLE Sales_Transactions.sales_staging2 
MODIFY COLUMN Order_Date DATE NULL;
alter table Sales_Transactions.sales_staging2 
modify column Order_Time TIME null;
ALTER TABLE Sales_Transactions.sales_staging2 
MODIFY COLUMN Order_Year YEAR NULL;

-- Fixing blanks
select *
from sales_staging2 ss 
where ss.Customer_Name = '';

update sales_staging2 ss 
set Customer_Name = 'Unknown'
where customer_Name = '';



select distinct ss.Product_Name 
from sales_staging2 ss;

select *
from sales_staging2 ss 
join sales_staging2 ss2 
  on ss.Product_ID = ss2.Product_ID
where ss.Product_Name = ''
and ss2.Product_Name != '';

update sales_staging2 ss 
join sales_staging2 ss2
  on ss.Product_ID = ss2.Product_ID 
set ss.Product_Name = ss2.Product_Name 
where ss.Product_Name = ''
and ss2.Product_Name != '';





select distinct Customer_Gender
from sales_staging2 ss;

update sales_staging2 ss 
set Customer_Gender = 'Not Disclosed'
where Customer_Gender = '';



select distinct ss.Payment_Method 
from sales_staging2 ss;

update sales_staging2 
set Payment_Method = 'Unknown'
where Payment_Method = '';



select distinct Return_Reason
from sales_staging2 ss;

select count(Return_Reason), Return_Flag
from sales_staging2 ss 
where ss.Return_Reason = ''
group by return_flag; 

update sales_staging2 ss 
set Return_Reason = 'Not Applicable'
where ss.Return_Flag = 'No'
and ss.Return_Reason = '';

select distinct Return_Flag
from sales_staging2 ss 

-- Populating the integer type columns with the median 
-- The CTE calculates the median of the customer age
  
with Customer_AGE_CTE as 
(
 select ss.Customer_Age,
 ROW_NUMBER() OVER(order by ss.Customer_Age ) as Customer_Age_Ordered,
 count(*) over() as Customer_Age_Count
 from sales_staging2 ss
 where ss.Customer_Age != ''
 AND ss.Customer_Age is not NULL
 )
select AVG(Customer_Age)
from Customer_AGE_CTE 
where customer_age_ordered  in (FLOOR((customer_age_Count + 1)/2), CEIL((Customer_Age_Count + 1)/2));

update sales_staging2 ss 
set Customer_Age = 39
where ss.Customer_Age is null;



with Delivery_Days_CTE as 
(
 select ss.Delivery_Days ,
 ROW_NUMBER() OVER(order by ss.Delivery_Days) as Delivery_Days_Ordered,
 count(*) over() as Delivery_Days_Count
 from sales_staging2 ss
 where ss.Delivery_Days  is not NULL
 )
select AVG(delivery_days)
from Delivery_Days_CTE
where delivery_days_ordered  in (FLOOR((delivery_Days_Count + 1)/2), CEIL((Delivery_Days_Count + 1)/2));

update sales_staging2 ss 
set Delivery_Days = 1
where ss.Delivery_Days is null;



with Inventory_Level_CTE as 
(
 select ss.Inventory_Level ,
 ROW_NUMBER() OVER(order by ss.Inventory_Level  ) as Inventory_Level_Ordered,
 count(*) over() as Inventory_Level_Count
 from sales_staging2 ss
 where ss.Inventory_Level  != ''
 AND ss.Inventory_Level  is not NULL
 )
select AVG(Inventory_Level)
from Inventory_Level_CTE  
where Inventory_Level_ordered  in (FLOOR((Inventory_Level_Count + 1)/2), CEIL((Inventory_Level_Count + 1)/2));

update sales_staging2 ss 
set Inventory_Level = 70
where ss.Inventory_Level is null;



with Customer_Rating_CTE as 
(
 select ss.Customer_Rating,
 ROW_NUMBER() OVER(order by ss.Customer_Rating ) as Customer_Rating_Ordered,
 count(*) over() as Customer_Rating_Count
 from sales_staging2 ss
 where ss.Customer_Rating  != ''
 AND ss.Customer_Rating  is not NULL
 )
select AVG(Customer_Rating)
from Customer_Rating_CTE 
where customer_Rating_ordered  in (FLOOR((Customer_Rating_Count + 1)/2), CEIL((Customer_Rating_Count + 1)/2));

update sales_staging2 ss 
set Customer_Rating = 4
where ss.Customer_Rating is null;

select distinct ss.Customer_Rating  
from sales_staging2 ss 

alter table sales_staging2 drop column ROW_NUM;

 









	



