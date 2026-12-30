CREATE TABLE Users (
    UserID INT PRIMARY KEY,
    FullName VARCHAR(100),
    Username VARCHAR(50),
    PasswordHash VARCHAR(255),
    CreatedAt DATETIME
);

CREATE TABLE Customers (
    CustomerID INT PRIMARY KEY,
    FullName VARCHAR(100),
    CustomerType VARCHAR(50),
    Phone VARCHAR(20),
    Email VARCHAR(100),
    Address VARCHAR(255),
    GSTIN VARCHAR(20),
    OpeningBalance DECIMAL(18,2),
    CurrentBalance DECIMAL(18,2),
    CreatedAt DATETIME
);

CREATE TABLE Suppliers (
    SupplierID INT PRIMARY KEY,
    SupplierName VARCHAR(100),
    ContactPerson VARCHAR(100),
    Phone VARCHAR(20),
    Email VARCHAR(100),
    Address VARCHAR(255),
    GSTIN VARCHAR(20),
    OpeningBalance DECIMAL(18,2),
    CurrentBalance DECIMAL(18,2),
    Status VARCHAR(20)
);

CREATE TABLE Products (
    ProductID INT PRIMARY KEY,
    ProductName VARCHAR(100),
    BrandName VARCHAR(100),
    Category VARCHAR(50),
    BarcodeSKU VARCHAR(50),
    PurchasePrice DECIMAL(18,2),
    SellingPrice DECIMAL(18,2),
    StockQuantity INT,
    GSTSlab DECIMAL(5,2),
    Description VARCHAR(MAX),
    ImageUrl VARCHAR(255)
);

CREATE TABLE Employees (
    EmployeeID INT PRIMARY KEY,
    FullName VARCHAR(100),
    Role VARCHAR(50),
    Phone VARCHAR(20),
    MonthlySalary DECIMAL(18,2),
    Status VARCHAR(20),
    JoinedDate DATE
);

CREATE TABLE Expenses (
    ExpenseID INT PRIMARY KEY,
    ReferenceNo VARCHAR(50),
    Category VARCHAR(50),
    Note VARCHAR(255),
    Amount DECIMAL(18,2),
    ExpenseDate DATE,
    PaymentMode VARCHAR(50)
);

CREATE TABLE PurchaseOrders (
    POID INT PRIMARY KEY,
    PONumber VARCHAR(50),
    SupplierID INT,
    SupplierInvoiceNo VARCHAR(50),
    PurchaseDate DATE,
    TotalAmount DECIMAL(18,2),
    Status VARCHAR(20),
    FOREIGN KEY (SupplierID) REFERENCES Suppliers(SupplierID)
);

CREATE TABLE PurchaseOrderItems (
    POIID INT PRIMARY KEY,
    POID INT,
    ProductID INT,
    Quantity INT,
    CostPrice DECIMAL(18,2),
    GSTSlab DECIMAL(5,2),
    FOREIGN KEY (POID) REFERENCES PurchaseOrders(POID),
    FOREIGN KEY (ProductID) REFERENCES Products(ProductID)
);

CREATE TABLE Invoices (
    InvoiceID INT PRIMARY KEY,
    InvoiceNumber VARCHAR(50),
    CustomerID INT,
    CashierID INT,
    InvoiceDate DATETIME,
    Subtotal DECIMAL(18,2),
    DiscountPercent DECIMAL(5,2),
    GSTAmount DECIMAL(18,2),
    TotalPayable DECIMAL(18,2),
    PaymentMethod VARCHAR(50),
    PaymentStatus VARCHAR(20),
    FOREIGN KEY (CustomerID) REFERENCES Customers(CustomerID),
    FOREIGN KEY (CashierID) REFERENCES Employees(EmployeeID)
);

CREATE TABLE InvoiceItems (
    InvoiceItemID INT PRIMARY KEY,
    InvoiceID INT,
    ProductID INT,
    Quantity INT,
    SellingPrice DECIMAL(18,2),
    GSTSlab DECIMAL(5,2),
    ItemTotal DECIMAL(18,2),
    FOREIGN KEY (InvoiceID) REFERENCES Invoices(InvoiceID),
    FOREIGN KEY (ProductID) REFERENCES Products(ProductID)
);

CREATE TABLE Settings (
    SettingID INT PRIMARY KEY,
    ShopName VARCHAR(100),
    Branch VARCHAR(100),
    Phone VARCHAR(20),
    BusinessEmail VARCHAR(100),
    Address VARCHAR(255),
    GSTIN VARCHAR(20),
    InvoicePrefix VARCHAR(20),
    BaseCurrency VARCHAR(10),
    FinancialYear VARCHAR(20),
    ThemeMode VARCHAR(20),
    AccentColor VARCHAR(20)
);

SELECT * FROM Customers;


SELECT * FROM dbo.Users;


/*
   1. Users 
      - PK: UserID

   2. Customers 
      - PK: CustomerID

   3. Suppliers 
      - PK: SupplierID

   4. Products 
      - PK: ProductID

   5. Employees 
      - PK: EmployeeID

   6. Expenses 
      - PK: ExpenseID

   7. PurchaseOrders 
      - PK: POID 
      - FK: SupplierID (Links to Suppliers table)

   8. PurchaseOrderItems 
      - PK: POIID 
      - FK: POID (Links to PurchaseOrders table)
      - FK: ProductID (Links to Products table)

   9. Invoices 
      - PK: InvoiceID 
      - FK: CustomerID (Links to Customers table)
      - FK: CashierID (Links to Employees table - Cashier)

   10. InvoiceItems 
       - PK: InvoiceItemID 
       - FK: InvoiceID (Links to Invoices table)
       - FK: ProductID (Links to Products table)

   11. Settings 
       - PK: SettingID
*/