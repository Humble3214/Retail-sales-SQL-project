# Retail Sales Data Cleaning pipeline (2022 - 2025)

# Overview
 This project documents end to end SQL data cleaning process
  applied to retail transaction logs(`Sales_transactions_2022_2025.csv`).
  The objective was to transform messy raw data into reliable , analysis 
  ready and table suitable for business intelligence reporting and exploratory data analysis(EDA)

 ## Tech Stack
  * **Python:** Pandas(Brief use for checking the amount of null values before data cleaning)
  *  **Database:** MySQL
	* **Techniques used:**
	    - Staging tables
		- Common table expressions
		- Window functions
		- Self join 
		- Schema Alteration
		- Median Imputation

## Cleaning Methodology

### 1. Mapping missing values or null values
To ensure that the data cleaning process didn't change values than required `Python` was used to get the exact amount of missing values in each column 

![Null Values](Null-Values.png)


### 2. Staging and data protection
To preserve data integrity and ensure reproducibility, all  changes were done on staging copies (`sales_staging` and `sales_staging2`) instead of sales which is the source table

### 3. Deduplication
* **Identifications:** Partioned records by `(Transaction_ID, Order_ID,Order_Date,Store_ID)` using `ROW_NUMBER()` inside a CTE to flag duplicate entries
* **Validation:** Manually inspected one of the returned duplicate records to confirm actual duplication before removal
* **Resolution:** Deleted all rows where `ROW_NUM > 1`

### 4. Data type and categorical standardization
* **Schema enforcement:** Changed `Order_Date` to `DATE` , `Order_Time` to `TIME` and `Order_Year` to `YEAR`
*  **Categorical consistency:** Standardised inconsitent entries in `Customer_Gender` unifying `Non-Binary` to `Non Binary`
	
### 5. Handling missing values
 Different strategies were used depending on the data type


 |Column			| Issue Found										| Cleaning strategy					| Reason for the strategy
 |
 |`Customer_Name`	| Blank column										| Replaced with `Unknown`			| Avoiding to create a super customer by using `John Doe` or `Jane Doe`
 |`Product_Name`	| Missing names										| Self join on `Product_ID`			| Recovered valid matching names rather than losing information
 |`Customer_Age`	| Null values										| Median imputation(`39`)			| Used median instead of mean as the mean can be distorted by outliers and skew the median stays true to the data
 |`Delivery_Days`	| Null values										| Median imputation(`1`)		    | Used median instead of mean as the mean can be distorted by outliers and skew the median stays true to the data
 |`Inventory_Level` | Null values										| Median imputation(`70`)			| Used median instead of mean as the mean can be distorted by outliers and skew the median stays true to the data
 |`Return_Reason`	| No return reason for rows with `Return_Flag`  No  | Replaced with `Not Applicable`	| To avoid false reasoning `Not Applicable` seemed like the better choice
 |`Customer_Rating` | Null values										| Median imputation(`4`)			| Used median instead of mean as the mean can be distorted by outliers and skew the median stays true to the data
 |`Payment_Method`	| Blank column										| Replaced with `Unknown`			| Avoiding to make one payment method seem more likely than it actually is
 |`Customer_Gender`	| Missing gender identification on some rows		| Replaced with `Not Disclosed`		| Avoiding to assume customer gender 

 ### 6. Feature Reduction
 * **Dropped `ROW_NUM`**: Removed from the staging table as they are not required for core sales and operational reporting



## Exploratory Data Analysis(EDA)
Using `sales_staging2` five core business questions were answered :

### 1. Revenue and profit trend(Yearly vs montlhy)
* **Query focus:**  Total revenue, total profit and profit margin(Total profit/Total sales amount) grouped by year and month
* **Key Finding:** Profit margin stayed steady at **19.78%** and **20.24%**  across all 4 years. Revenue dipped in slightly in **2024 to $1.91M** before rebounding to its all time high in **2025 $2.30M**

### 2. Top and bottom products by profit
* **Query focus:** Ranked products by the total profit(Top and bottom)
* **Key findings:** The highest profitable item is the **Probook 16 laptops at $252.2k** and **Aerobook 14 laptop at $235.7k** while the lowest 2 items by profit include the **Copy paper box at $11.2k** and **Premium pens at $16.5k**

### 3. Revenue lost to discounts
* **Query focus:** Compare before discount revenue(`Unit Price * QUantity`) against actual `sales_amount` per product
* **Key findings:** The top sellings products took the largest discount totals. The **Probook 16 laptop lost $96.9k in discounts** followed by **Aerobook 14 laptop losing $88.3k** followed by **Edgetab 11 tablet at  $42.6k lost in discounts**

  ![Revenue loss](Revenue-loss-by-discount.png)

### 4. Sales channel and geographical performance 
* **Query focus:** Revenue, order volume by `Sales_channel` , `country` and `region`
* **Key findings:** **Online** led in total revenue  **$3.11M** across 8195 orders but **B2B portal** generated the highest value per order generating **$2.12M** in revenue across 2124 orders bringing the average per order to roughly **$999 per order**. By country the **United states** led by **$3.50M** across **7544 orders**  followed by the **United Kingdom** at **$1,33M** across **2981 orders** and **Canada** at **$1.20M**. By region **England** led in revenue at **$1.33M** followed by the **Northeast** at **$1.00M** then the **West** at **$992.442K**

### 5. Discount impact and data anamoly
* **Query focus:** Order count, average `profit` and average revenue grouped by discount tiers
* **Key findings:** average profit drops sharply as dicounts rises from **$120.69** at 0% discount to **$1.80** at 25% before heading into negatives at 30% discount(**-$22.47**). Order counts also drops with the increase in discount amounts from **7651 orders** at 0% discount to **10 orders** at 30%
* 
![Discount Impact](Discount-Impact.png)

* **Data anamoly:** Single order outliers dicounts appeared at 45%, 60% and 110% a reminder to check numerical ranges before running aggregation

## Limitations and next project improvements
* **Impossible value check:** In future projects I'll check the `MIN` and `MAX` of each numeric columns to catch impossible values such as age of `120` and discount percentage of `110` earlier
* **Imputation trade off:** Filling missing `Customer_Rating` values with the median(4) can skew the average. Next time instead of filling everything i'll try to keep the rating column as `NULL` for EDA
