with Revenue_Trend_By_Year as(
select TRUNCATE(SUM(ss.Sales_Amount),2) as Total_Revenue, TRUNCATE(SUM(ss.Profit ),2) as Total_Profit,
ss.Order_Year as  `Year`
from sales_staging2 ss
group by `Year` )
select `Year`,total_revenue ,total_profit , (total_profit/total_revenue) as Profit_Margin
from Revenue_Trend_By_Year 
group by `Year` ;

with Revenue_Trend_By_Month as (
select TRUNCATE(SUM(ss.Sales_Amount),2) as Total_Revenue, TRUNCATE(SUM(ss.Profit ),2) as Total_Profit,
LEFT(ss.Order_DATE, 7) as  `Month`
from sales_staging2 ss
group by `Month`  )
select `Month`,total_revenue ,total_profit , (total_profit/total_revenue) as Profit_Margin
from Revenue_Trend_By_Month 
group by `Month`
order by `Month` DESC;



select ss.Product_Name , TRUNCATE(SUM(Profit), 2) as Profit_By_Top_5_Product
from sales_staging2 ss 
group by product_name
order by profit_by_top_5_product DESC
limit 5;


select ss.Product_Name , TRUNCATE(SUM(Profit), 2) as Profit_By_Bottom_5_Product
from sales_staging2 ss 
group by product_name 
order by profit_by_bottom_5_product asc 
limit 5;


with Product_Losing_Most_Money as (
select Truncate(SUM(ss.Sales_Amount ),2) as Revenue, Truncate(Sum(ss.Unit_Price * ss.Quantity ),2)
as Revenue_Before_Discount,ss.Product_Name
from sales_staging2 ss 
group by product_name 
order by revenue_before_discount asc
)
select product_name, revenue, revenue_before_discount, 
Truncate(SUM(revenue_before_discount - revenue),2) as Lost_Revenue
from Product_Losing_Most_Money 
group by product_name 
order by lost_revenue desc;


select  ss.Sales_Channel, TRUNCATE(sum(ss.Sales_Amount),2) as Revenue, 
count(ss.Transaction_ID) as Total_Orders, TRUNCATE(AVG(ss.Delivery_Days ),4) as Average_Delivery_Days
from sales_staging2 ss 
group by sales_channel 
order by revenue desc;

select  ss.Country, TRUNCATE(sum(ss.Sales_Amount),2) as Revenue, 
count(ss.Transaction_ID) as Total_Orders, TRUNCATE(AVG(ss.Delivery_Days ),4) as Average_Delivery_Days
from sales_staging2 ss 
group by country 
order by revenue desc;

select  ss.Region , TRUNCATE(sum(ss.Sales_Amount),2) as Revenue, 
count(ss.Transaction_ID) as Total_Orders, TRUNCATE(AVG(ss.Delivery_Days ),4) as Average_Delivery_Days
from sales_staging2 ss 
group by region  
order by revenue desc;

select ss.Discount_Percentage, count(ss.Transaction_ID ) as Total_Sales,
TRUNCATE(AVG(ss.Profit ),2) as Average_Profit, TRUNCATE(AVG(ss.Sales_Amount ),2) as Average_Revenue
from sales_staging2 ss 
group by ss.Discount_Percentage 
order by discount_percentage asc;



