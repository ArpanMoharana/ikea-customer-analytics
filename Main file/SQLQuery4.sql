
--confirming the conversion of combinedtable worked

SELECT COUNT(*) AS Total_rows FROM dbo.RetailCombined;
SELECT COUNT(*) AS Failed_dates FROM dbo.RetailCombined WHERE InvoiceDate is null;
select cOunt(*) as failed_price from dbo.RetailCombined where Price is null;


--check 1 - Missing customer ID
select count(*) as Missing_customerID
from dbo.RetailCombined where Customer_ID is null;

--check 2 - Negative or zero quantity
select count(*) as Negative_qty
from dbo.RetailCombined where Quantity<= 0;

--check 3 - missing description
select count(*) as missing_Description
from dbo.RetailCombined
where Description is null;

-- CHECK 4 - EXACT DUPLICATE ROWS
SELECT
    Invoice, StockCode, Description, Quantity, InvoiceDate, Price, Customer_ID, Country,
    COUNT(*) AS ExactDupeCount
FROM dbo.RetailCombined
GROUP BY
    Invoice, StockCode, Description, Quantity, InvoiceDate, Price, Customer_ID, Country
HAVING COUNT(*) > 1
ORDER BY ExactDupeCount DESC;
