# Project 1 onlineretailDB
CREATE DATABASE OnlineRetailDB;

# use the database
USE OnlineRetailDB;

# Creating customer table
CREATE TABLE Customers (
    CustomerID INT PRIMARY KEY AUTO_INCREMENT,
    FirstName VARCHAR(50),
    LastName VARCHAR(50),
    Email VARCHAR(100),
    Phone VARCHAR(50),
    Address VARCHAR(255),
    City VARCHAR(50),
    State VARCHAR(50),
    ZipCode VARCHAR(50),
    Country VARCHAR(50),
    CreatedAt DATETIME DEFAULT CURRENT_TIMESTAMP
);

# Create the Products table
CREATE TABLE Products(
	ProductID INT PRIMARY KEY AUTO_INCREMENT,
    ProductName VARCHAR(100),
    CategoryID INT,
    Price DECIMAL(10,2),
    Stock INT,
    CreatedAt DATETIME DEFAULT CURRENT_TIMESTAMP
);

# Create the categories table
Create TABLE Categories(
	CategoryID INT PRIMARY KEY AUTO_INCREMENT,
    CategoryName VARCHAR(100),
    Description VARCHAR(255)
);

# Create the orders table
CREATE TABLE Orders(
	OrderID INT PRIMARY KEY AUTO_INCREMENT,
    CustomerID INT,
    OrderDate DATETIME DEFAULT CURRENT_TIMESTAMP,
    TotalAmount DECIMAL(10,2),
    FOREIGN KEY (CustomerID) REFERENCES Customers(CustomerID)
);

# Create OrderItems table (Corrected)
CREATE TABLE OrderItems(
    OrderItemID INT PRIMARY KEY AUTO_INCREMENT,
    OrderID INT,
    ProductID INT,
    Quantity INT,
    Price DECIMAL(10,2),
    FOREIGN KEY (ProductID) REFERENCES Products(ProductID),
    FOREIGN KEY (OrderID) REFERENCES Orders(OrderID)
);

# Insert sample data into categories table
INSERT INTO Categories (CategoryName, Description)
VALUES
('Electronics','Devices and Gadgets'),
('Clothing','Apparel and accessories'),
('Books','Printed and Electronic Books');

# Insert sample data into Products table
INSERT INTO Products (ProductName, CategoryID, Price, Stock)
VALUES
('Smartphone',1,699.99,50),
('Laptop',1,999.99,30),
('T-Shirt',2,19.99,100),
('Jeans',2,49.99,60),
('Fiction Novel',3,14.99,200),
('Science Journal',3,29.99,150);

# Insert sample data into Customers table
INSERT INTO Customers
(FirstName, LastName, Email, Phone, Address, City, State, ZipCode, Country)
VALUES
('Rahul','Sharma','rahul.sharma@gmail.com','9876543210','MG Road','Pune','Maharashtra','411001','India'),
('Priya','Patil','priya.patil@gmail.com','9876543211','Shivaji Nagar','Mumbai','Maharashtra','400001','India'),
('Amit','Verma','amit.verma@gmail.com','9876543212','Sector 15','Delhi','Delhi','110001','India'),
('Sneha','Joshi','sneha.joshi@gmail.com','9876543213','FC Road','Pune','Maharashtra','411004','India'),
('Rohit','Kulkarni','rohit.kulkarni@gmail.com','9876543214','Baner','Pune','Maharashtra','411045','India'),
('Neha','Singh','neha.singh@gmail.com','9876543215','Gomti Nagar','Lucknow','Uttar Pradesh','226010','India'),
('Karan','Mehta','karan.mehta@gmail.com','9876543216','Satellite Road','Ahmedabad','Gujarat','380015','India'),
('Pooja','Desai','pooja.desai@gmail.com','9876543217','Andheri West','Mumbai','Maharashtra','400053','India'),
('Vikas','Reddy','vikas.reddy@gmail.com','9876543218','Banjara Hills','Hyderabad','Telangana','500034','India'),
('Anjali','Nair','anjali.nair@gmail.com','9876543219','Kakkanad','Kochi','Kerala','682030','India');

# Insert sample data into Orders table
INSERT INTO Orders (CustomerID, OrderDate, TotalAmount)
VALUES
(1, '2024-01-10', 719.99),
(2, '2024-01-12', 49.99),
(3, '2024-01-15', 999.99),
(4, '2024-01-18', 34.99),
(5, '2024-01-20', 149.99),
(6, '2024-01-22', 29.99),
(7, '2024-01-25', 699.99),
(8, '2024-01-28', 89.99),
(9, '2024-02-01', 199.99),
(10,'2024-02-05', 59.99);

# Insert sample data into OrderItems table
INSERT INTO OrderItems (OrderID, ProductID, Quantity, Price)
VALUES
(1, 1, 1, 699.99),
(1, 3, 2, 19.99),
(2, 4, 1, 49.99),
(3, 2, 1, 999.99),
(4, 5, 2, 14.99),
(5, 1, 1, 699.99),
(5, 6, 1, 29.99),
(6, 6, 1, 29.99),
(7, 1, 1, 699.99),
(8, 3, 3, 19.99),
(9, 2, 1, 999.99),
(9, 4, 2, 49.99),
(10, 5, 4, 14.99),
(10, 3, 2, 19.99),
(3, 6, 1, 29.99);

-- Query 1: Retrive all orders for a specific customer
SELECT o.OrderID, o.OrderDate, o.TotalAmount, oi.ProductID, ProductName, oi.Quantity, oi.Price
FROM Orders o
JOIN OrderItems oi ON o.OrderID = oi.OrderID
JOIN Products p ON oi.ProductID= p.ProductID
WHERE o.CustomerID = 1;

-- Query2 : Find the total sales for each product
SELECT p.ProductID, p.ProductName, SUM(oi.Quantity * oi.Price) AS TotalSales
FROM OrderItems oi
JOIN Products p 
ON oi.ProductID = p.ProductID
GROUP BY p.ProductID, p.ProductName
ORDER BY TotalSales DESC;

-- Query3= Calculate the average order VALUES
SELECT AVG(TotalAmount) AS AverageOrderValue FROM Orders;

-- Query 4= List The top 5 customers by total sepnding
SELECT CustomerID, FirstName, LastName, TotalSpent
FROM
(
    SELECT 
        c.CustomerID, 
        c.FirstName, 
        c.LastName, 
        SUM(o.TotalAmount) AS TotalSpent,
        ROW_NUMBER() OVER (ORDER BY SUM(o.TotalAmount) DESC) AS rn
    FROM Customers c
    JOIN Orders o
        ON c.CustomerID = o.CustomerID
    GROUP BY 
        c.CustomerID, 
        c.FirstName, 
        c.LastName
) sub 
WHERE rn <= 5;

-- Query 5 = Retrive the most popularproduct category
SELECT CategoryID, CategoryName, TotalQuantitySold, rn
FROM (
    SELECT 
        c.CategoryID, 
        c.CategoryName,
        SUM(oi.Quantity) AS TotalQuantitySold,
        ROW_NUMBER() OVER (
            ORDER BY SUM(oi.Quantity) DESC
        ) AS rn
    FROM OrderItems oi
    JOIN Products p
        ON oi.ProductID = p.ProductID
    JOIN Categories c
        ON p.CategoryID = c.CategoryID
    GROUP BY 
        c.CategoryID, 
        c.CategoryName
) sub
WHERE rn = 1;

--  to insert a product witth zero stock
INSERT INTO Products(ProductName, CategoryID, Price, Stock)
VALUES ('Keyboard' , 1,39.99,0);
-- Query 6 = List all products that are out of stock
SELECT * FROM Products WHERE Stock = 0;
SELECT ProductID,ProductName,Stock FROM Products WHERE Stock = 0;
-- with category name
SELECT p.ProductID, p.ProductName, c.CategoryName, p.Stock
FROM Products p JOIN Categories c
ON p.CategoryID = c.CategoryID
WHERE Stock = 0;

-- Query 7 = Find customers who placed orders in the last 30 days
SELECT DISTINCT
    c.CustomerID,
    c.FirstName,
    c.LastName
FROM Customers c
JOIN Orders o
    ON c.CustomerID = o.CustomerID
WHERE o.OrderDate >= '2024-01-01';

-- Query 8 = calculate the total numbers of orders placed each month
SELECT  YEAR(OrderDate) as OrderYear,
MONTH(OrderDate) as OrderMonth,
COUNT(OrderID) as TotalOrders
FROM Orders
GROUP BY YEAR(OrderDate), MONTH(OrderDate)
ORDER BY OrderYear,OrderMonth;

-- Query 9 = Retrives the details of the most recent order
SELECT  o.OrderID, o.OrderDate, o.TotalAmount, c.FirstName, c.LastName
FROM Orders o 
JOIN Customers c
ON o.CustomerID = c.CustomerID
ORDER BY o.OrderDate DESC
LIMIT 5;

-- Query 10 = Find the average price of products in each category

SELECT 
    c.CategoryID, 
    c.CategoryName, 
    AVG(p.Price) AS AveragePrice
FROM Categories c
JOIN Products p
    ON c.CategoryID = p.CategoryID
GROUP BY 
    c.CategoryID, 
    c.CategoryName;

-- Query 11= List customers who have never placed an order
SELECT c.CustomerID, c.FirstName, c.LastName, c.Email
FROM Customers c
LEFT OUTER JOIN Orders o
ON c.CustomerID = o.CustomerID
WHERE o.OrderID IS NULL;

-- Query 12=  REtrive the total quantity ssold for each product
SELECT p.ProductID, p.ProductName, SUM(oi.Quantity) AS TotalQuantitySold
FROM OrderItems oi 
JOIN Products p
ON oi.ProductID = p.ProductID
GROUP BY p.ProductID, p.ProductName
ORDER BY p.ProductName;

-- Query 13 = Calculate the total revenue generated in each category
SELECT c.CategoryID, c.CategoryName, SUM(oi.Quantity * oi.Price) AS TotalRevenue
FROM OrderItems oi 
JOIN Products p 
ON oi.ProductID = p.ProductID
JOIN Categories c
ON c.CategoryID = p.CategoryID
GROUP BY c.CategoryID, c.CategoryName
ORDER BY TotalRevenue DESC;

-- Query 14 = Find the highest priced product in each category
SELECT c.CategoryID, c.CategoryName, p1.ProductID, p1.ProductName, p1.Price
FROM Categories c
JOIN Products p1
ON c.CategoryID = p1.CategoryID
WHERE p1.Price = (SELECT MAX(Price) FROM Products p2 WHERE p2.CategoryID = p1.CategoryID)
ORDER BY p1.Price DESC;

-- Query 15 = Retrieve orders with amount >= 49.99

SELECT 
    o.OrderID, 
    c.CustomerID, 
    c.FirstName, 
    c.LastName, 
    o.TotalAmount
FROM Orders o 
JOIN Customers c
    ON o.CustomerID = c.CustomerID
WHERE o.TotalAmount >= 49.99
ORDER BY o.TotalAmount DESC
LIMIT 10;

-- Query 16 = List Product along with the numbers of orders they appear in
SELECT p.ProductID, p.ProductName, COUNT(oi.OrderID) as OrderCount
FROM Products P
join OrderItems oi
ON p.ProductID = oi.ProductID
GROUP BY p.ProductID, p.ProductName
ORDER BY OrderCount DESC;

-- Query 17 = Find the top 3 most frequently ordered products

SELECT 
    p.ProductID, 
    p.ProductName, 
    COUNT(oi.OrderID) AS OrderCount
FROM OrderItems oi
JOIN Products p
    ON oi.ProductID = p.ProductID
GROUP BY 
    p.ProductID, 
    p.ProductName
ORDER BY OrderCount DESC
LIMIT 3;

-- Query 18 = Calculate the total number of customers from each country
SELECT Country, COUNT(CustomerID) AS TotalCustomers
FROM Customers 
GROUP BY Country 
ORDER BY TotalCustomers DESC;

-- Query 19 = Retrive the list of customers along with their total spending
SELECT c.CustomerID, c.FirstName, c.LastName, SUM(o.TotalAmount) AS TotalSpending
FROM Customers c
JOIN Orders o
ON c.CustomerID = o.CustomerID
GROUP BY c.CustomerID, c.FirstName, c.LastName;

-- Query 20 = List orders with more than a specified number of items(eg, 5 times)
SELECT o.OrderID, c.CustomerID, c.FirstName, c.LastName, COUNT(oi.OrderItemID) AS NumberOfItems
FROM Orders o
JOIN Orderitems oi
ON o.OrderID = oi.OrderID
JOIN Customers c
ON o.CustomerID =c.CustomerID
GROUP BY o.OrderID, c.CustomerID, c.FirstName, c.LastName
HAVING COUNT(oi.OrderItemID) >= 2 -- You can change here values like 1 2,3 etc
ORDER BY NumberOfItems;







