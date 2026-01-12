
USE carsdb;
GO

SELECT 
    [Company], 
    COUNT(DISTINCT [Model]) AS [Number_of_Models]
FROM 
    [dbo].[Car2024]
GROUP BY 
    [Company]
ORDER BY 
    [Number_of_Models] DESC;


USE carsdb;
GO

SELECT 
    [Company], 
    [Model]
FROM 
    [dbo].[Car2024]
GROUP BY 
    [Company], 
    [Model]
ORDER BY 
    [Company] ASC, 
    [Model] ASC;

USE carsdb;
GO

SELECT 
    [Company], 
    [Model], 
    SUM([Price]) AS [Price]
FROM 
    [dbo].[Car2024]
GROUP BY 
    [Company], 
    [Model]
ORDER BY 
    [Company] ASC, 
    [Price] DESC;
GO

USE carsdb;
GO

SELECT 
    [Gender], 
    COUNT([Car_id]) AS [Purchase_Count]
FROM 
    [dbo].[Car2024]
GROUP BY 
    [Gender]
ORDER BY 
    [Purchase_Count] DESC;
GO

USE carsdb;
GO

SELECT 
    [Body_Style], 
    COUNT([Car_id]) AS [Count]
FROM 
    [dbo].[Car2024]
GROUP BY 
    [Body_Style]
ORDER BY 
    [Count] DESC;
GO

USE carsdb;
GO

SELECT 
    [Engine], 
    COUNT([Car_id]) AS [Count]
FROM 
    [dbo].[Car2024]
GROUP BY 
    [Engine]
ORDER BY 
    [Count] DESC;
GO

USE carsdb;
GO

SELECT 
    [Transmission], 
    COUNT([Car_id]) AS [Count]
FROM 
    [dbo].[Car2024]
GROUP BY 
    [Transmission]
ORDER BY 
    [Count] DESC;
GO

USE carsdb;
GO

USE carsdb;
GO

SELECT 
    [Company], 
    [Dealer_Region], 
    SUM([Price]) AS [Total_Income]
FROM 
    [dbo].[Car2024]
GROUP BY 
    [Company], 
    [Dealer_Region]
ORDER BY 
    [Company] ASC, 
    [Total_Income] DESC;
GO

USE carsdb;
GO

SELECT 
    [Dealer_Name], 
    [Company], 
    COUNT(*) AS [Cars_Sold]
FROM 
    [dbo].[Car2024]
GROUP BY 
    [Dealer_Name], 
    [Company]
ORDER BY 
    [Dealer_Name] ASC, 
    [Cars_Sold] DESC;

USE carsdb;
GO

SELECT 
    [Company],
    YEAR([Date]) AS [Sales_Year],
    SUM([Price]) AS [Total_Income]
FROM 
    [dbo].[Car2024]
GROUP BY 
    [Company], 
    YEAR([Date])
ORDER BY 
    [Total_Income] DESC;
GO

USE carsdb;
GO

WITH ModelCounts AS (
   
    SELECT 
        [Company],
        [Model],
        YEAR([Date]) AS [Year],
        COUNT([Car_id]) AS [SalesCount],
        SUM([Price]) AS [ModelIncome]
    FROM [dbo].[Car2024]
    GROUP BY [Company], [Model], YEAR([Date])
),
YearlyCompanyIncome AS (
 
    SELECT 
        [Company],
        YEAR([Date]) AS [Year],
        SUM([Price]) AS [TotalYearlyIncome]
    FROM [dbo].[Car2024]
    GROUP BY [Company], YEAR([Date])
),
RankedModels AS (
  
    SELECT 
        mc.[Company],
        mc.[Year],
        mc.[Model] AS [Best_Selling_Model],
        mc.[SalesCount] AS [Units_Sold],
        yci.[TotalYearlyIncome],
        ROW_NUMBER() OVER (PARTITION BY mc.[Company], mc.[Year] ORDER BY mc.[SalesCount] DESC) AS [Rank]
    FROM ModelCounts mc
    JOIN YearlyCompanyIncome yci ON mc.[Company] = yci.[Company] AND mc.[Year] = yci.[Year]
)

SELECT 
    [Company],
    [Year],
    [TotalYearlyIncome],
    [Best_Selling_Model],
    [Units_Sold]
FROM RankedModels
WHERE [Rank] = 1
ORDER BY [TotalYearlyIncome] DESC;
GO

USE carsdb;
GO

WITH CompanyStats AS (
    SELECT 
        [Company],
        YEAR([Date]) AS [SalesYear],
        SUM([Price]) AS [Total_Income],
        COUNT([Car_id]) AS [Total_Units_Sold]
    FROM [dbo].[Car2024]
    GROUP BY [Company], YEAR([Date])
),
ModelRanking AS (
    SELECT 
        [Company],
        [Model],
        COUNT([Car_id]) AS [Model_Units],
        ROW_NUMBER() OVER (PARTITION BY [Company] ORDER BY COUNT([Car_id]) DESC) AS [Rank]
    FROM [dbo].[Car2024]
    GROUP BY [Company], [Model]
)
SELECT 
    cs.[Company],
    cs.[SalesYear],
    cs.[Total_Income],
    cs.[Total_Units_Sold],
    mr.[Model] AS [Top_Model]
FROM CompanyStats cs
JOIN ModelRanking mr ON cs.[Company] = mr.[Company]
WHERE mr.[Rank] = 1
ORDER BY cs.[Total_Income] DESC; 
GO