using System;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI;
using StockifyWeb.DAL;

namespace StockifyWeb
{
    public partial class Reports : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!SecurityHelper.RequireLogin(this)) return;

            if (!IsPostBack)
            {
                txtFromDate.Text = DateTime.Today.AddDays(-30).ToString("yyyy-MM-dd");
                txtToDate.Text = DateTime.Today.ToString("yyyy-MM-dd");
                LoadTopKpis();
                GenerateSelectedReport();
            }
        }

        private void LoadTopKpis()
        {
            decimal revenue = DBConnection.ToDecimal(DBConnection.ExecuteScalar("SELECT ISNULL(SUM(TotalPayable), 0) FROM dbo.Invoices"));
            decimal expenses = DBConnection.ToDecimal(DBConnection.ExecuteScalar("SELECT ISNULL(SUM(Amount), 0) FROM dbo.Expenses"));
            int bills = DBConnection.ToInt(DBConnection.ExecuteScalar("SELECT COUNT(*) FROM dbo.Invoices"));
            decimal avgBill = bills > 0 ? revenue / bills : 0m;

            decimal grossProfit = DBConnection.ToDecimal(DBConnection.ExecuteScalar(
                @"SELECT ISNULL(SUM((ii.SellingPrice - p.PurchasePrice) * ii.Quantity), 0) - ISNULL((SELECT SUM(DiscountAmount) FROM dbo.Invoices), 0)
                  FROM dbo.InvoiceItems ii
                  INNER JOIN dbo.Products p ON ii.ProductID = p.ProductID"));

            litTotalRevenue.Text = revenue.ToString("N2");
            litGrossProfit.Text = grossProfit.ToString("N2");
            litTotalExpenses.Text = expenses.ToString("N2");
            litTotalBills.Text = bills.ToString("N0");
            litAvgBill.Text = avgBill.ToString("N2");
        }

        protected void btnRunReport_Click(object sender, EventArgs e)
        {
            GenerateSelectedReport();
        }

        private void GenerateSelectedReport()
        {
            DateTime fromDate, toDate;
            if (!DateTime.TryParse(txtFromDate.Text, out fromDate)) fromDate = DateTime.Today.AddDays(-30);
            if (!DateTime.TryParse(txtToDate.Text, out toDate)) toDate = DateTime.Today;
            DateTime toInclusive = toDate.Date.AddDays(1).AddSeconds(-1);

            string type = ddlReportType.SelectedValue;
            DataTable dt = new DataTable();

            try
            {
                switch (type)
                {
                    case "DailySales":
                        litReportTitle.Text = "Daily Sales Report";
                        dt = DBConnection.ExecuteDataTable(
                            @"SELECT CONVERT(VARCHAR(10), InvoiceDate, 120) AS [Sale Date],
                                     COUNT(*) AS [Bills Count],
                                     SUM(Subtotal) AS [Subtotal (Rs)],
                                     SUM(DiscountAmount) AS [Discount (Rs)],
                                     SUM(GSTAmount) AS [GST (Rs)],
                                     SUM(TotalPayable) AS [Grand Total (Rs)],
                                     SUM(PaidAmount) AS [Collected (Rs)],
                                     SUM(DueAmount) AS [Due (Rs)]
                              FROM dbo.Invoices
                              WHERE InvoiceDate BETWEEN @From AND @To
                              GROUP BY CONVERT(VARCHAR(10), InvoiceDate, 120)
                              ORDER BY [Sale Date] DESC",
                            new SqlParameter("@From", fromDate.Date),
                            new SqlParameter("@To", toInclusive));
                        litReportSummary.Text = SummarizeColumn(dt, "Grand Total (Rs)", "Total Sales");
                        break;

                    case "MonthlySales":
                        litReportTitle.Text = "Monthly Sales Report";
                        dt = DBConnection.ExecuteDataTable(
                            @"SELECT FORMAT(InvoiceDate, 'yyyy-MM') AS [Month],
                                     COUNT(*) AS [Bills Count],
                                     SUM(Subtotal) AS [Subtotal (Rs)],
                                     SUM(GSTAmount) AS [GST (Rs)],
                                     SUM(TotalPayable) AS [Grand Total (Rs)],
                                     SUM(PaidAmount) AS [Collected (Rs)],
                                     SUM(DueAmount) AS [Due (Rs)]
                              FROM dbo.Invoices
                              GROUP BY FORMAT(InvoiceDate, 'yyyy-MM')
                              ORDER BY [Month] DESC");
                        litReportSummary.Text = SummarizeColumn(dt, "Grand Total (Rs)", "Total Monthly Sales");
                        break;

                    case "Purchases":
                        litReportTitle.Text = "Purchase Report";
                        dt = DBConnection.ExecuteDataTable(
                            @"SELECT po.PONumber AS [PO #], s.SupplierName AS [Supplier],
                                     CONVERT(VARCHAR(10), po.PurchaseDate, 120) AS [Date],
                                     po.TotalAmount AS [Total (Rs)], po.PaidAmount AS [Paid (Rs)],
                                     po.PaymentStatus AS [Payment], po.Status AS [Order Status]
                              FROM dbo.PurchaseOrders po
                              INNER JOIN dbo.Suppliers s ON po.SupplierID = s.SupplierID
                              WHERE po.PurchaseDate BETWEEN @From AND @To
                              ORDER BY po.PurchaseDate DESC",
                            new SqlParameter("@From", fromDate.Date),
                            new SqlParameter("@To", toDate.Date));
                        litReportSummary.Text = SummarizeColumn(dt, "Total (Rs)", "Total Purchases");
                        break;

                    case "Customers":
                        litReportTitle.Text = "Customer Report";
                        dt = DBConnection.ExecuteDataTable(
                            @"SELECT c.FullName AS [Customer], c.CustomerType AS [Type], c.Phone,
                                     COUNT(i.InvoiceID) AS [Total Bills],
                                     ISNULL(SUM(i.TotalPayable), 0) AS [Total Billed (Rs)],
                                     ISNULL(SUM(i.PaidAmount), 0) AS [Total Paid (Rs)],
                                     c.CurrentBalance AS [Pending Balance (Rs)]
                              FROM dbo.Customers c
                              LEFT JOIN dbo.Invoices i ON c.CustomerID = i.CustomerID
                              GROUP BY c.CustomerID, c.FullName, c.CustomerType, c.Phone, c.CurrentBalance
                              ORDER BY [Total Billed (Rs)] DESC");
                        litReportSummary.Text = SummarizeColumn(dt, "Total Billed (Rs)", "Total Customer Billing");
                        break;

                    case "Suppliers":
                        litReportTitle.Text = "Supplier Report";
                        dt = DBConnection.ExecuteDataTable(
                            @"SELECT s.SupplierName AS [Supplier], s.ContactPerson AS [Contact], s.Phone, s.Status,
                                     COUNT(po.POID) AS [PO Count],
                                     ISNULL(SUM(po.TotalAmount), 0) AS [Total Purchased (Rs)],
                                     s.CurrentBalance AS [Outstanding (Rs)]
                              FROM dbo.Suppliers s
                              LEFT JOIN dbo.PurchaseOrders po ON s.SupplierID = po.SupplierID
                              GROUP BY s.SupplierID, s.SupplierName, s.ContactPerson, s.Phone, s.Status, s.CurrentBalance
                              ORDER BY [Total Purchased (Rs)] DESC");
                        litReportSummary.Text = SummarizeColumn(dt, "Total Purchased (Rs)", "Total Supplier Purchases");
                        break;

                    case "Stock":
                        litReportTitle.Text = "Stock Valuation Report";
                        dt = DBConnection.ExecuteDataTable(
                            @"SELECT p.BarcodeSKU AS [Code], p.ProductName AS [Product], c.CategoryName AS [Category],
                                     p.StockQuantity AS [Qty], p.MinimumStock AS [Min Stock],
                                     p.PurchasePrice AS [Cost (Rs)], p.SellingPrice AS [Sell (Rs)],
                                     (p.StockQuantity * p.PurchasePrice) AS [Stock Value (Rs)]
                              FROM dbo.Products p
                              INNER JOIN dbo.Categories c ON p.CategoryID = c.CategoryID
                              ORDER BY p.ProductName ASC");
                        litReportSummary.Text = SummarizeColumn(dt, "Stock Value (Rs)", "Total Inventory Cost Value");
                        break;

                    case "LowStock":
                        litReportTitle.Text = "Low Stock Report";
                        dt = DBConnection.ExecuteDataTable(
                            @"SELECT p.BarcodeSKU AS [Code], p.ProductName AS [Product], c.CategoryName AS [Category],
                                     p.StockQuantity AS [Current Stock], p.MinimumStock AS [Min Level],
                                     CASE WHEN p.StockQuantity = 0 THEN 'Out of Stock' ELSE 'Low Stock' END AS [Alert]
                              FROM dbo.Products p
                              INNER JOIN dbo.Categories c ON p.CategoryID = c.CategoryID
                              WHERE p.StockQuantity <= p.MinimumStock
                              ORDER BY p.StockQuantity ASC");
                        litReportSummary.Text = dt.Rows.Count + " product(s) require restocking";
                        break;

                    case "Payments":
                        litReportTitle.Text = "Payment Collection Report";
                        dt = DBConnection.ExecuteDataTable(
                            @"SELECT CONVERT(VARCHAR(16), py.PaymentDate, 120) AS [Date],
                                     i.InvoiceNumber AS [Bill #], c.FullName AS [Customer],
                                     py.PaymentMethod AS [Method],
                                     ISNULL(py.TransactionReference, '-') AS [Reference],
                                     py.Amount AS [Amount (Rs)]
                              FROM dbo.Payments py
                              INNER JOIN dbo.Invoices i ON py.InvoiceID = i.InvoiceID
                              INNER JOIN dbo.Customers c ON i.CustomerID = c.CustomerID
                              WHERE py.PaymentDate BETWEEN @From AND @To
                              ORDER BY py.PaymentDate DESC",
                            new SqlParameter("@From", fromDate.Date),
                            new SqlParameter("@To", toInclusive));
                        litReportSummary.Text = SummarizeColumn(dt, "Amount (Rs)", "Total Payments Collected");
                        break;

                    case "PendingPayments":
                        litReportTitle.Text = "Pending Payment Report";
                        dt = DBConnection.ExecuteDataTable(
                            @"SELECT i.InvoiceNumber AS [Bill #], c.FullName AS [Customer], c.Phone,
                                     CONVERT(VARCHAR(10), i.InvoiceDate, 120) AS [Bill Date],
                                     i.TotalPayable AS [Grand Total (Rs)],
                                     i.PaidAmount AS [Paid (Rs)],
                                     i.DueAmount AS [Pending Due (Rs)],
                                     i.PaymentStatus AS [Status]
                              FROM dbo.Invoices i
                              INNER JOIN dbo.Customers c ON i.CustomerID = c.CustomerID
                              WHERE i.DueAmount > 0
                              ORDER BY i.DueAmount DESC");
                        litReportSummary.Text = SummarizeColumn(dt, "Pending Due (Rs)", "Total Pending Dues");
                        break;
                }

                gvReport.DataSource = dt;
                gvReport.DataBind();
            }
            catch (Exception ex)
            {
                SecurityHelper.ShowMessage(lblMessage, SecurityHelper.FormatSafeError(ex, "Unable to generate report."), false);
            }
        }

        private string SummarizeColumn(DataTable dt, string colName, string label)
        {
            decimal sum = 0m;
            if (dt.Columns.Contains(colName))
            {
                foreach (DataRow r in dt.Rows)
                {
                    if (r[colName] != DBNull.Value)
                        sum += Convert.ToDecimal(r[colName]);
                }
            }
            return dt.Rows.Count + " row(s) · " + label + ": ₹" + sum.ToString("N2");
        }
    }
}
