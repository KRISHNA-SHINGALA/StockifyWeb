-- ============================================================================
-- StockifyWeb Sample Testing Data
-- Login Credentials:
--   Admin:    admin@stockify.com  /  Admin@123
--   Employee: staff@stockify.com  /  Staff@123
-- ============================================================================
SET NOCOUNT ON;

-- 1. Settings
INSERT INTO dbo.Settings (ShopName, Branch, Phone, BusinessEmail, Address, GSTIN, InvoicePrefix, BaseCurrency, FinancialYear, ThemeMode, AccentColor)
VALUES ('Stockify Mart', 'Pune Main Branch', '9822010101', 'admin@stockify.com', 'MG Road, Camp, Pune - 411001', '27AABCS1429B1Z5', 'INV-', 'INR', '2026-27', 'Light', '#00A896');

-- 2. Employees
INSERT INTO dbo.Employees (FullName, Role, Phone, Email, Address, MonthlySalary, Status, JoinedDate) VALUES
('Rohan Sharma', 'Store Administrator', '9822010101', 'admin@stockify.com', 'Kothrud, Pune', 68000.00, 'Active', '2024-06-15'),
('Sneha Patil', 'Billing Executive', '9822020202', 'staff@stockify.com', 'Shivajinagar, Pune', 32000.00, 'Active', '2024-02-23'),
('Imran Shaikh', 'Inventory Manager', '9822030303', 'imran@stockify.com', 'Pimpri, Pune', 41000.00, 'Active', '2023-11-07'),
('Kavya Iyer', 'Cashier', '9822040404', 'kavya@stockify.com', 'Baner, Pune', 26500.00, 'On Leave', '2023-01-19'),
('Dinesh Rathod', 'Warehouse Staff', '9822050505', 'dinesh@stockify.com', 'Wakad, Pune', 22000.00, 'Active', '2022-08-04');

-- 3. Users
INSERT INTO dbo.Users (FullName, Username, PasswordHash, Role, EmployeeID, AccountStatus) VALUES
('Rohan Sharma', 'admin@stockify.com', 'HLr/vntYVKp2pus1poEsrA==:mZenebrzAq6BGxBclqiyY2ihUCaionCwpaVLt9Xqbr8=', 'Admin', 1, 'Active'),
('Sneha Patil', 'staff@stockify.com', 'r6uCf2yk8uXWeHpRHs2xwg==:S5pnU71MeeBgvrwjuXNUrwx0pPtfWXFo2HhincbENS4=', 'Employee', 2, 'Active');

-- 4. Categories
INSERT INTO dbo.Categories (CategoryName, Description) VALUES
('Grocery', 'Staples, grains, dairy and daily kitchen essentials'),
('Electronics', 'Audio accessories, gadgets and consumer electronics'),
('Mobile', 'Smartphones and mobile accessories'),
('Medical', 'Healthcare, antiseptics and OTC pharmacy items'),
('Hardware', 'Electrical, lighting and home hardware tools'),
('Stationery', 'Notebooks, pens and office supplies'),
('Clothing', 'Apparel and fashion essentials');

-- 5. Suppliers
INSERT INTO dbo.Suppliers (SupplierName, ContactPerson, Phone, Email, Address, GSTIN, OpeningBalance, CurrentBalance, Status) VALUES
('ITC Distributors', 'Anil Gokhale', '9822041122', 'anil@itcdist.in', 'Market Yard, Pune', '27AAACI1234F1Z1', 15000.00, 15000.00, 'Active'),
('Bright Mobile World', 'Faisal Khan', '9876533210', 'faisal@brightmobile.in', 'Lamington Road, Mumbai', '27AAACB5678G1Z2', 25000.00, 25000.00, 'Active'),
('MediLine Pharma', 'Dr. Sneha Rao', '9004577821', 'orders@mediline.in', 'College Road, Nashik', '27AAACM9012H1Z3', 0.00, 0.00, 'Active'),
('Shree Hardware Depot', 'Mahesh Patil', '9920155440', 'mahesh@shreehardware.in', 'Bhosari MIDC, Pune', '27AAACS3456J1Z4', 12000.00, 12000.00, 'On Hold'),
('Amul Dairy Agency', 'Kiran Shelke', '9765088123', 'kiran@amuldairy.in', 'Swargate, Pune', '27AAACA7890K1Z5', 5000.00, 5000.00, 'Active');

-- 6. Customers
INSERT INTO dbo.Customers (FullName, CustomerType, Phone, Email, Address, GSTIN, OpeningBalance, CurrentBalance) VALUES
('Walk-in Customer', 'Retail', '9000000000', 'walkin@stockify.com', 'Counter Sale, Pune', NULL, 0.00, 0.00),
('Ananya Deshpande', 'Retail', '9890812345', 'ananya.d@gmail.com', 'FC Road, Pune', NULL, 0.00, 0.00),
('Shree Kirana Store', 'Wholesale', '9987044112', 'billing@shreekirana.in', 'Pimpri Main Market, Pimpri', '27AABCS8899D1Z9', 0.00, 4500.00),
('Vikram Nair', 'Retail', '9011277653', 'vikram.nair@gmail.com', 'Aundh, Pune', NULL, 0.00, 0.00),
('Sunrise Clinic', 'Institute', '9822091104', 'accounts@sunriseclinic.in', 'Paud Road, Kothrud, Pune', '27AAACS4411B1Z2', 0.00, 2100.00);

-- 7. Products
INSERT INTO dbo.Products (ProductName, BrandName, CategoryID, Category, BarcodeSKU, SupplierID, PurchasePrice, SellingPrice, StockQuantity, MinimumStock, Unit, GSTSlab, Description, Status) VALUES
('Aashirvaad Atta 10 kg', 'Aashirvaad', 1, 'Grocery', 'GRC-ATT-10', 1, 390.00, 465.00, 148, 20, 'bag', 5.00, 'Whole wheat atta 10 kg pack', 'Active'),
('Tata Salt 1 kg', 'Tata', 1, 'Grocery', 'GRC-SLT-01', 1, 20.00, 28.00, 12, 25, 'kg', 5.00, 'Iodized vacuum evaporated salt', 'Active'),
('Samsung Galaxy M15 5G', 'Samsung', 3, 'Mobile', 'MOB-SGM-15', 2, 11800.00, 13499.00, 14, 5, 'pcs', 18.00, '6GB RAM, 128GB Storage, 5G Smartphone', 'Active'),
('boAt Airdopes 141', 'boAt', 2, 'Electronics', 'ELC-BAD-141', 2, 920.00, 1299.00, 6, 15, 'pcs', 18.00, 'True wireless earbuds 42H playback', 'Active'),
('Dettol Antiseptic 550 ml', 'Dettol', 4, 'Medical', 'MED-DTL-550', 3, 210.00, 265.00, 84, 15, 'btl', 12.00, 'Antiseptic liquid disinfectant 550 ml', 'Active'),
('Philips LED Bulb 9W', 'Philips', 5, 'Hardware', 'HDW-PLB-09', 4, 82.00, 119.00, 0, 15, 'pcs', 12.00, 'Cool daylight 9W B22 LED bulb', 'Active'),
('Classmate Notebook 200 pg', 'Classmate', 6, 'Stationery', 'STN-CNB-200', 1, 45.00, 65.00, 340, 30, 'pcs', 12.00, 'Single line ruled long notebook', 'Active'),
('Amul Butter 500 g', 'Amul', 1, 'Grocery', 'GRC-AMB-500', 5, 245.00, 285.00, 40, 15, 'pcs', 12.00, 'Pasteurised salted butter 500g', 'Active');

-- 8. Purchase Orders
INSERT INTO dbo.PurchaseOrders (PONumber, SupplierID, SupplierInvoiceNo, PurchaseDate, TotalAmount, PaidAmount, PaymentStatus, Status) VALUES
('PO-4471', 1, 'ITC-8841', DATEADD(DAY, -5, CAST(GETDATE() AS DATE)), 19500.00, 19500.00, 'Paid', 'Received'),
('PO-4472', 2, 'BMW-3310', DATEADD(DAY, -2, CAST(GETDATE() AS DATE)), 23600.00, 10000.00, 'Partial', 'Received');

INSERT INTO dbo.PurchaseOrderItems (POID, ProductID, Quantity, CostPrice, GSTSlab, SubTotal) VALUES
(1, 1, 50, 390.00, 5.00, 19500.00),
(2, 3, 2, 11800.00, 18.00, 23600.00);

-- 9. Invoices (Sales / Bills)
INSERT INTO dbo.Invoices (InvoiceNumber, CustomerID, CashierID, InvoiceDate, Subtotal, DiscountPercent, DiscountAmount, GSTAmount, TotalPayable, PaidAmount, DueAmount, PaymentMethod, PaymentStatus) VALUES
('INV-20841', 2, 2, DATEADD(HOUR, -3, GETDATE()), 1395.00, 0.00, 0.00, 158.10, 1553.10, 1553.10, 0.00, 'UPI', 'Paid'),
('INV-20842', 3, 2, DATEADD(DAY, -1, GETDATE()), 9300.00, 5.00, 465.00, 441.75, 9276.75, 4776.75, 4500.00, 'Cash', 'Partial'),
('INV-20843', 5, 1, DATEADD(DAY, -2, GETDATE()), 2650.00, 0.00, 0.00, 318.00, 2968.00, 868.00, 2100.00, 'Card', 'Partial');

INSERT INTO dbo.InvoiceItems (InvoiceID, ProductID, Quantity, SellingPrice, GSTSlab, ItemTotal) VALUES
(1, 8, 3, 285.00, 12.00, 855.00),
(1, 5, 2, 265.00, 12.00, 530.00),
(2, 1, 20, 465.00, 5.00, 9300.00),
(3, 5, 10, 265.00, 12.00, 2650.00);

-- 10. Payments
INSERT INTO dbo.Payments (InvoiceID, Amount, PaymentMethod, PaymentDate, TransactionReference, Notes) VALUES
(1, 1553.10, 'UPI', DATEADD(HOUR, -3, GETDATE()), 'UPI-99482101', 'Full invoice payment at counter'),
(2, 4776.75, 'Cash', DATEADD(DAY, -1, GETDATE()), 'CASH-102', 'Initial partial payment'),
(3, 868.00, 'Card', DATEADD(DAY, -2, GETDATE()), 'CARD-7741', 'Advance clinic payment');

-- 11. Stock Transactions
INSERT INTO dbo.StockTransactions (ProductID, TransactionType, Quantity, ReferenceID, ReferenceType, TransactionDate, Remarks) VALUES
(1, 'Purchase', 50, 1, 'PurchaseOrder', DATEADD(DAY, -5, GETDATE()), 'PO-4471 Stock Received'),
(3, 'Purchase', 2, 2, 'PurchaseOrder', DATEADD(DAY, -2, GETDATE()), 'PO-4472 Stock Received'),
(8, 'Sale', -3, 1, 'Invoice', DATEADD(HOUR, -3, GETDATE()), 'Sold on INV-20841'),
(5, 'Sale', -2, 1, 'Invoice', DATEADD(HOUR, -3, GETDATE()), 'Sold on INV-20841'),
(1, 'Sale', -20, 2, 'Invoice', DATEADD(DAY, -1, GETDATE()), 'Sold on INV-20842'),
(5, 'Sale', -10, 3, 'Invoice', DATEADD(DAY, -2, GETDATE()), 'Sold on INV-20843');

-- 12. Expenses
INSERT INTO dbo.Expenses (ReferenceNo, Category, Note, Amount, ExpenseDate, PaymentMode) VALUES
('EXP-908', 'Rent', 'Shop rent - current month', 65000.00, DATEADD(DAY, -10, CAST(GETDATE() AS DATE)), 'Bank Transfer'),
('EXP-907', 'Salaries', 'Staff monthly payroll', 189500.00, DATEADD(DAY, -8, CAST(GETDATE() AS DATE)), 'Bank Transfer'),
('EXP-906', 'Electricity', 'Shop utility electricity bill', 18400.00, DATEADD(DAY, -4, CAST(GETDATE() AS DATE)), 'UPI'),
('EXP-905', 'Supplies', 'Packaging & thermal paper rolls', 4850.00, DATEADD(DAY, -2, CAST(GETDATE() AS DATE)), 'Card');
