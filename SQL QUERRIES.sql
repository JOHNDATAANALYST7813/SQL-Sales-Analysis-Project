
--Find total Sales, Profit,  Quantity @ Country---

SELECT*FROM sales_analysis.superstore;


select SUM(Sales) AS TOTAL_SALES,
SUM(Profit) AS TOTAL_PROFIT
,Country  
FROM sales_analysis.superstore
GROUP BY Country
ORDER BY TOTAL_SALES DESC;

--- top 10 products generating highest total sales--
SELECT SUM(Sales) AS TOTAL_SALES,
`Product ID`
FROM sales_analysis.superstore
GROUP BY `Product ID` 
ORDER BY TOTAL_SALES DESC
LIMIT 10;


---TOP 3 CUSTOMERS WITH HIGHEST TOTAL PROFIT----
SELECT SUM(Profit) AS TOTAL_PROFIT,
`Customer Name`,
 SUM(Profit) / (SELECT SUM(Profit) 
 FROM sales_analysis.superstore) * 100 AS  Profit_Contribution
FROM sales_analysis.superstore
GROUP BY `Customer Name` 
ORDER BY TOTAL_PROFIT DESC
LIMIT 3;

--Average discount by Category--
SELECT 
AVG(Discount) AS AVERAGE_DISCOUNT,
Category
FROM sales_analysis.superstore
GROUP BY Category;

---Sub-category with negative average profit---
SELECT 
AVG(Profit) AS AVERAGE_PROFIT,
`Sub-Category`
FROM sales_analysis.superstore
GROUP BY `Sub-Category`
HAVING AVERAGE_PROFIT < 0
ORDER BY Average_Profit ASC;

---Rank customers by total sales within each region
SELECT 
 Region,
 `Customer Name`,
 SUM(Sales)AS TOTAL_SALES,
 RANK()OVER(PARTITION BY Region ORDER By SUM(sales)DESC )
 AS runk
 FROM sales_analysis.superstore
 GROUP BY Region,`Customer Name`
 ORDER BY Region,TOTAL_SALES DESC;
 
 Running total of sales over time
WITH daily_sales AS (
    SELECT
        STR_TO_DATE(`Order Date`, '%m/%d/%Y') AS Order_Date,
        SUM(Sales) AS Daily_Sales
    FROM sales_analysis.superstore
    GROUP BY STR_TO_DATE(`Order Date`, '%m/%d/%Y')
)

SELECT
    Order_Date,
    Daily_Sales,
    SUM(Daily_Sales) OVER (ORDER BY Order_Date) AS Running_Total
FROM daily_sales
ORDER BY Order_Date;

---Top-selling product in each category--
SELECT 
    Category,
    `Product ID`,
    SUM(Sales) AS Total_Sales,
    SUM(SUM(Sales)) OVER (PARTITION BY Category ORDER BY SUM(Sales) DESC) AS Category_Running_Total
FROM sales_analysis.superstore
GROUP BY Category, `Product ID`
ORDER BY Category, Total_Sales DESC;

---- 3 best selling products in each category---
WITH ProductSales AS (
    SELECT 
        Category,
        `Product ID`,
        SUM(Sales) AS Total_Sales,
        ROW_NUMBER() OVER (
            PARTITION BY Category 
            ORDER BY SUM(Sales) DESC
        ) AS rn
    FROM sales_analysis.superstore
    GROUP BY Category, `Product ID`
)
SELECT Category, `Product ID`, Total_Sales
FROM ProductSales
WHERE rn = 1
ORDER BY Category, Total_Sales DESC;

---Top 3 products in each category + percentage of total category sales----
WITH ProductSales AS (
    SELECT 
        Category,
        `Product ID`,
        SUM(Sales) AS Product_Total_Sales
    FROM sales_analysis.superstore
    GROUP BY Category, `Product ID`
),
CategorySales AS (
    SELECT 
        Category,
        SUM(Product_Total_Sales) AS Category_Total_Sales
    FROM ProductSales
    GROUP BY Category
),
RankedProducts AS (
    SELECT
        p.Category,
        p.`Product ID`,
        p.Product_Total_Sales,
        c.Category_Total_Sales,
        ROW_NUMBER() OVER (
            PARTITION BY p.Category
            ORDER BY p.Product_Total_Sales DESC
        ) AS rn
    FROM ProductSales p
    JOIN CategorySales c
        ON p.Category = c.Category
)
SELECT 
    Category,
    `Product ID`,
    Product_Total_Sales,
    Category_Total_Sales,
    ROUND((Product_Total_Sales / Category_Total_Sales) * 100, 2) AS Percent_Contribution
FROM RankedProducts
WHERE rn <= 3
ORDER BY Category, Product_Total_Sales DESC;

---Calculate the monthly total sales and profit per region, and show each region’s performance as a percentage of overall monthly sales.
   
WITH monthlyregionalsales AS (
  SELECT
          Region,
          DATE_FORMAT(STR_TO_DATE(`Order Date`, '%m/%d/%Y'), '%Y-%m') AS YearMonth,
          SUM(Sales) AS Totalsales,
          SUM(Profit) AS Totalprofit
	FROM sales_analysis.superstore
    GROUP BY Region,YearMonth),
    
Monthlytotalsales AS (
   SELECT
          YearMonth,SUM(Totalsales) AS  Monthly_Total_Sales
          FROM  monthlyregionalsales
          GROUP BY YearMonth)
	
SELECT 
     m.Region,
     m.YearMonth,
     m.Totalsales,
     m.Totalprofit,
     t. Monthly_Total_Sales,
  ROUND((m.Totalsales / t.Monthly_Total_Sales) * 100, 2) AS Percent_Contribution
FROM monthlyregionalsales m
  JOIN  Monthlytotalsales t
  ON m.YearMonth = t.YearMonth
  ORDER BY  m.Region,m.YearMonth;
   


BY JOHN ANALYST



