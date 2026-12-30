-- ============================================================================
-- StockifyWeb SQL Server Database Schema (LocalDB / SQL Server)
-- Upgrades Database1.mdf with IDENTITY keys, constraints, foreign keys,
-- indexes, and missing modules (Categories, Payments, StockTransactions).
-- ============================================================================

SET NOCOUNT ON;
GO

-- Drop existing tables in reverse dependency order if re-initializing
IF OBJECT_ID('dbo.StockTransactions', 'U') IS NOT NULL DROP TABLE dbo.StockTransactions;
IF OBJECT_ID('dbo.Payments', 'U') IS NOT NULL DROP TABLE dbo.Payments;
IF OBJECT_ID('dbo.InvoiceItems', 'U') IS NOT NULL DROP TABLE dbo.InvoiceItems;
IF OBJECT_ID('dbo.Invoices', 'U') IS NOT NULL DROP TABLE dbo.Invoices;
IF OBJECT_ID('dbo.PurchaseOrderItems', 'U') IS NOT NULL DROP TABLE dbo.PurchaseOrderItems;
IF OBJECT_ID('dbo.PurchaseOrders', 'U') IS NOT NULL DROP TABLE dbo.PurchaseOrders;
IF OBJECT_ID('dbo.Products', 'U') IS NOT NULL DROP TABLE dbo.Products;
IF OBJECT_ID('dbo.Categories', 'U') IS NOT NULL DROP TABLE dbo.Categories;
IF OBJECT_ID('dbo.Users', 'U') IS NOT NULL DROP TABLE dbo.Users;
IF OBJECT_ID('dbo.Employees', 'U') IS NOT NULL DROP TABLE dbo.Employees;
IF OBJECT_ID('dbo.Suppliers', 'U') IS NOT NULL DROP TABLE dbo.Suppliers;
IF OBJECT_ID('dbo.Customers', 'U') IS NOT NULL DROP TABLE dbo.Customers;
IF OBJECT_ID('dbo.Expenses', 'U') IS NOT NULL DROP TABLE dbo.Expenses;
IF OBJECT_ID('dbo.Settings', 'U') IS NOT NULL DROP TABLE dbo.Settings;
GO

-- 1. Employees
CREATE TABLE dbo.Employees (
    EmployeeID INT IDENTITY(1,1) PRIMARY KEY,
    FullName VARCHAR(100) NOT NULL,
    Role VARCHAR(50) NOT NULL,
    Phone VARCHAR(20) NOT NULL UNIQUE,
    Email VARCHAR(100) NULL,
    Address VARCHAR(255) NULL,
    MonthlySalary DECIMAL(18,2) NOT NULL DEFAULT 0 CHECK (MonthlySalary >= 0),
    Status VARCHAR(20) NOT NULL DEFAULT 'Active',
    JoinedDate DATE NOT NULL DEFAULT CAST(GETDATE() AS DATE)
);
GO

-- 2. Users (Supports Role-Based Auth & Optional Employee Link)
CREATE TABLE dbo.Users (
    UserID INT IDENTITY(1,1) PRIMARY KEY,
    FullName VARCHAR(100) NOT NULL,
    Username VARCHAR(100) NOT NULL UNIQUE,
    PasswordHash VARCHAR(255) NOT NULL,
    Role VARCHAR(30) NOT NULL DEFAULT 'Admin',
    EmployeeID INT NULL,
    AccountStatus VARCHAR(20) NOT NULL DEFAULT 'Active',
    CreatedAt DATETIME NOT NULL DEFAULT GETDATE(),
    CONSTRAINT FK_Users_Employees FOREIGN KEY (EmployeeID) REFERENCES dbo.Employees(EmployeeID)
);
GO

-- 3. Categories
CREATE TABLE dbo.Categories (
    CategoryID INT IDENTITY(1,1) PRIMARY KEY,
    CategoryName VARCHAR(100) NOT NULL UNIQUE,
    Description VARCHAR(255) NULL,
    CreatedAt DATETIME NOT NULL DEFAULT GETDATE()
);
GO

-- 4. Customers
CREATE TABLE dbo.Customers (
    CustomerID INT IDENTITY(1,1) PRIMARY KEY,
    FullName VARCHAR(100) NOT NULL,
    CustomerType VARCHAR(50) NOT NULL DEFAULT 'Retail',
    Phone VARCHAR(20) NOT NULL UNIQUE,
    Email VARCHAR(100) NULL,
    Address VARCHAR(255) NULL,
    GSTIN VARCHAR(20) NULL,
    OpeningBalance DECIMAL(18,2) NOT NULL DEFAULT 0,
    CurrentBalance DECIMAL(18,2) NOT NULL DEFAULT 0,
    CreatedAt DATETIME NOT NULL DEFAULT GETDATE()
);
GO

-- 5. Suppliers
CREATE TABLE dbo.Suppliers (
    SupplierID INT IDENTITY(1,1) PRIMARY KEY,
    SupplierName VARCHAR(100) NOT NULL,
    ContactPerson VARCHAR(100) NOT NULL,
    Phone VARCHAR(20) NOT NULL UNIQUE,
    Email VARCHAR(100) NULL,
    Address VARCHAR(255) NULL,
    GSTIN VARCHAR(20) NULL,
    OpeningBalance DECIMAL(18,2) NOT NULL DEFAULT 0,
    CurrentBalance DECIMAL(18,2) NOT NULL DEFAULT 0,
    Status VARCHAR(20) NOT NULL DEFAULT 'Active',
    CreatedAt DATETIME NOT NULL DEFAULT GETDATE()
);
GO

-- 6. Products
CREATE TABLE dbo.Products (
    ProductID INT IDENTITY(1,1) PRIMARY KEY,
    ProductName VARCHAR(100) NOT NULL,
    BrandName VARCHAR(100) NOT NULL,
    CategoryID INT NOT NULL,
    Category VARCHAR(50) NOT NULL,
    BarcodeSKU VARCHAR(50) NOT NULL UNIQUE,
    SupplierID INT NULL,
    PurchasePrice DECIMAL(18,2) NOT NULL DEFAULT 0 CHECK (PurchasePrice >= 0),
    SellingPrice DECIMAL(18,2) NOT NULL DEFAULT 0 CHECK (SellingPrice >= 0),
    StockQuantity INT NOT NULL DEFAULT 0 CHECK (StockQuantity >= 0),
    MinimumStock INT NOT NULL DEFAULT 10 CHECK (MinimumStock >= 0),
    Unit VARCHAR(20) NOT NULL DEFAULT 'pcs',
    GSTSlab DECIMAL(5,2) NOT NULL DEFAULT 0 CHECK (GSTSlab >= 0),
    Description VARCHAR(MAX) NULL,
    ImageUrl VARCHAR(255) NULL,
    Status VARCHAR(20) NOT NULL DEFAULT 'Active',
    CreatedDate DATETIME NOT NULL DEFAULT GETDATE(),
    UpdatedDate DATETIME NOT NULL DEFAULT GETDATE(),
    CONSTRAINT FK_Products_Categories FOREIGN KEY (CategoryID) REFERENCES dbo.Categories(CategoryID),
    CONSTRAINT FK_Products_Suppliers FOREIGN KEY (SupplierID) REFERENCES dbo.Suppliers(SupplierID)
);
GO

-- 7. PurchaseOrders
CREATE TABLE dbo.PurchaseOrders (
    POID INT IDENTITY(1,1) PRIMARY KEY,
    PONumber VARCHAR(50) NOT NULL UNIQUE,
    SupplierID INT NOT NULL,
    SupplierInvoiceNo VARCHAR(50) NULL,
    PurchaseDate DATE NOT NULL DEFAULT CAST(GETDATE() AS DATE),
    TotalAmount DECIMAL(18,2) NOT NULL DEFAULT 0 CHECK (TotalAmount >= 0),
    PaidAmount DECIMAL(18,2) NOT NULL DEFAULT 0 CHECK (PaidAmount >= 0),
    PaymentStatus VARCHAR(20) NOT NULL DEFAULT 'Pending',
    Status VARCHAR(20) NOT NULL DEFAULT 'Received',
    CreatedDate DATETIME NOT NULL DEFAULT GETDATE(),
    CONSTRAINT FK_PurchaseOrders_Suppliers FOREIGN KEY (SupplierID) REFERENCES dbo.Suppliers(SupplierID)
);
GO

-- 8. PurchaseOrderItems
CREATE TABLE dbo.PurchaseOrderItems (
    POIID INT IDENTITY(1,1) PRIMARY KEY,
    POID INT NOT NULL,
    ProductID INT NOT NULL,
    Quantity INT NOT NULL CHECK (Quantity > 0),
    CostPrice DECIMAL(18,2) NOT NULL DEFAULT 0 CHECK (CostPrice >= 0),
    GSTSlab DECIMAL(5,2) NOT NULL DEFAULT 0 CHECK (GSTSlab >= 0),
    SubTotal DECIMAL(18,2) NOT NULL DEFAULT 0 CHECK (SubTotal >= 0),
    CONSTRAINT FK_PurchaseOrderItems_PurchaseOrders FOREIGN KEY (POID) REFERENCES dbo.PurchaseOrders(POID),
    CONSTRAINT FK_PurchaseOrderItems_Products FOREIGN KEY (ProductID) REFERENCES dbo.Products(ProductID)
);
GO

-- 9. Invoices (Sales / Bills)
CREATE TABLE dbo.Invoices (
    InvoiceID INT IDENTITY(1,1) PRIMARY KEY,
    InvoiceNumber VARCHAR(50) NOT NULL UNIQUE,
    CustomerID INT NOT NULL,
    CashierID INT NULL,
    InvoiceDate DATETIME NOT NULL DEFAULT GETDATE(),
    Subtotal DECIMAL(18,2) NOT NULL DEFAULT 0 CHECK (Subtotal >= 0),
    DiscountPercent DECIMAL(5,2) NOT NULL DEFAULT 0 CHECK (DiscountPercent >= 0 AND DiscountPercent <= 100),
    DiscountAmount DECIMAL(18,2) NOT NULL DEFAULT 0 CHECK (DiscountAmount >= 0),
    GSTAmount DECIMAL(18,2) NOT NULL DEFAULT 0 CHECK (GSTAmount >= 0),
    TotalPayable DECIMAL(18,2) NOT NULL DEFAULT 0 CHECK (TotalPayable >= 0),
    PaidAmount DECIMAL(18,2) NOT NULL DEFAULT 0 CHECK (PaidAmount >= 0),
    DueAmount DECIMAL(18,2) NOT NULL DEFAULT 0 CHECK (DueAmount >= 0),
    PaymentMethod VARCHAR(50) NOT NULL DEFAULT 'Cash',
    PaymentStatus VARCHAR(20) NOT NULL DEFAULT 'Paid',
    CONSTRAINT FK_Invoices_Customers FOREIGN KEY (CustomerID) REFERENCES dbo.Customers(CustomerID),
    CONSTRAINT FK_Invoices_Employees FOREIGN KEY (CashierID) REFERENCES dbo.Employees(EmployeeID)
);
GO

-- 10. InvoiceItems (SaleDetails)
CREATE TABLE dbo.InvoiceItems (
    InvoiceItemID INT IDENTITY(1,1) PRIMARY KEY,
    InvoiceID INT NOT NULL,
    ProductID INT NOT NULL,
    Quantity INT NOT NULL CHECK (Quantity > 0),
    SellingPrice DECIMAL(18,2) NOT NULL DEFAULT 0 CHECK (SellingPrice >= 0),
    GSTSlab DECIMAL(5,2) NOT NULL DEFAULT 0 CHECK (GSTSlab >= 0),
    ItemTotal DECIMAL(18,2) NOT NULL DEFAULT 0 CHECK (ItemTotal >= 0),
    CONSTRAINT FK_InvoiceItems_Invoices FOREIGN KEY (InvoiceID) REFERENCES dbo.Invoices(InvoiceID),
    CONSTRAINT FK_InvoiceItems_Products FOREIGN KEY (ProductID) REFERENCES dbo.Products(ProductID)
);
GO

-- 11. Payments
CREATE TABLE dbo.Payments (
    PaymentID INT IDENTITY(1,1) PRIMARY KEY,
    InvoiceID INT NOT NULL,
    Amount DECIMAL(18,2) NOT NULL CHECK (Amount > 0),
    PaymentMethod VARCHAR(50) NOT NULL,
    PaymentDate DATETIME NOT NULL DEFAULT GETDATE(),
    TransactionReference VARCHAR(100) NULL,
    Notes VARCHAR(255) NULL,
    CONSTRAINT FK_Payments_Invoices FOREIGN KEY (InvoiceID) REFERENCES dbo.Invoices(InvoiceID)
);
GO

-- 12. StockTransactions
CREATE TABLE dbo.StockTransactions (
    TransactionID INT IDENTITY(1,1) PRIMARY KEY,
    ProductID INT NOT NULL,
    TransactionType VARCHAR(30) NOT NULL, -- Purchase, Sale, StockIn, StockOut, Adjustment
    Quantity INT NOT NULL,
    ReferenceID INT NULL,
    ReferenceType VARCHAR(30) NULL,
    TransactionDate DATETIME NOT NULL DEFAULT GETDATE(),
    Remarks VARCHAR(255) NULL,
    CONSTRAINT FK_StockTransactions_Products FOREIGN KEY (ProductID) REFERENCES dbo.Products(ProductID)
);
GO

-- 13. Expenses
CREATE TABLE dbo.Expenses (
    ExpenseID INT IDENTITY(1,1) PRIMARY KEY,
    ReferenceNo VARCHAR(50) NOT NULL UNIQUE,
    Category VARCHAR(50) NOT NULL,
    Note VARCHAR(255) NOT NULL,
    Amount DECIMAL(18,2) NOT NULL CHECK (Amount > 0),
    ExpenseDate DATE NOT NULL DEFAULT CAST(GETDATE() AS DATE),
    PaymentMode VARCHAR(50) NOT NULL
);
GO

-- 14. Settings
CREATE TABLE dbo.Settings (
    SettingID INT IDENTITY(1,1) PRIMARY KEY,
    ShopName VARCHAR(100) NOT NULL,
    Branch VARCHAR(100) NULL,
    Phone VARCHAR(20) NULL,
    BusinessEmail VARCHAR(100) NULL,
    Address VARCHAR(255) NULL,
    GSTIN VARCHAR(20) NULL,
    InvoicePrefix VARCHAR(20) NOT NULL DEFAULT 'INV-',
    BaseCurrency VARCHAR(10) NOT NULL DEFAULT 'INR',
    FinancialYear VARCHAR(20) NULL,
    ThemeMode VARCHAR(20) NOT NULL DEFAULT 'Light',
    AccentColor VARCHAR(20) NOT NULL DEFAULT '#00A896'
);
GO

-- Performance Indexes on Frequently Searched Columns
CREATE INDEX IX_Products_Name ON dbo.Products(ProductName);
CREATE INDEX IX_Products_CategoryID ON dbo.Products(CategoryID);
CREATE INDEX IX_Customers_FullName ON dbo.Customers(FullName);
CREATE INDEX IX_Suppliers_Name ON dbo.Suppliers(SupplierName);
CREATE INDEX IX_Invoices_CustomerID ON dbo.Invoices(CustomerID);
CREATE INDEX IX_Invoices_Date ON dbo.Invoices(InvoiceDate);
CREATE INDEX IX_Invoices_PaymentStatus ON dbo.Invoices(PaymentStatus);
CREATE INDEX IX_PurchaseOrders_SupplierID ON dbo.PurchaseOrders(SupplierID);
CREATE INDEX IX_Payments_InvoiceID ON dbo.Payments(InvoiceID);
CREATE INDEX IX_StockTransactions_ProductID ON dbo.StockTransactions(ProductID);
GO
