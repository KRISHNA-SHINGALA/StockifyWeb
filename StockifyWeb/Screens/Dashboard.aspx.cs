using System;
using System.Data;
using System.Web.UI;
using StockifyWeb.DAL;

namespace StockifyWeb
{
    public partial class Dashboard : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!SecurityHelper.RequireLogin(this)) return;

            if (!IsPostBack)
            {
                if (Request.QueryString["denied"] == "1")
                {
                    SecurityHelper.ShowMessage(lblMessage, "Access denied: that section is restricted to Administrators.", false);
                }
                LoadDashboardData();
            }
        }

        private void LoadDashboardData()
        {
            try
            {
                litTotalProducts.Text = DBConnection.ToInt(DBConnection.ExecuteScalar(
                    "SELECT COUNT(*) FROM dbo.Products WHERE Status = 'Active'")).ToString("N0");

                litTotalUnits.Text = DBConnection.ToInt(DBConnection.ExecuteScalar(
                    "SELECT ISNULL(SUM(StockQuantity), 0) FROM dbo.Products WHERE Status = 'Active'")).ToString("N0");

                litLowStockBadge.Text = DBConnection.ToInt(DBConnection.ExecuteScalar(
                    "SELECT COUNT(*) FROM dbo.Products WHERE StockQuantity <= MinimumStock AND Status = 'Active'")).ToString();

                litTotalCustomers.Text = DBConnection.ToInt(DBConnection.ExecuteScalar(
                    "SELECT COUNT(*) FROM dbo.Customers")).ToString("N0");

                litTotalSuppliers.Text = DBConnection.ToInt(DBConnection.ExecuteScalar(
                    "SELECT COUNT(*) FROM dbo.Suppliers WHERE Status = 'Active'")).ToString("N0");

                litTotalEmployees.Text = DBConnection.ToInt(DBConnection.ExecuteScalar(
                    "SELECT COUNT(*) FROM dbo.Employees WHERE Status = 'Active'")).ToString("N0");

                litTotalSalesCount.Text = DBConnection.ToInt(DBConnection.ExecuteScalar(
                    "SELECT COUNT(*) FROM dbo.Invoices")).ToString("N0");

                litTotalRevenue.Text = DBConnection.ToDecimal(DBConnection.ExecuteScalar(
                    "SELECT ISNULL(SUM(TotalPayable), 0) FROM dbo.Invoices")).ToString("N2");

                litTodayRevenue.Text = DBConnection.ToDecimal(DBConnection.ExecuteScalar(
                    "SELECT ISNULL(SUM(TotalPayable), 0) FROM dbo.Invoices WHERE CAST(InvoiceDate AS DATE) = CAST(GETDATE() AS DATE)")).ToString("N2");

                litTotalPurchases.Text = DBConnection.ToDecimal(DBConnection.ExecuteScalar(
                    "SELECT ISNULL(SUM(TotalAmount), 0) FROM dbo.PurchaseOrders WHERE Status <> 'Cancelled'")).ToString("N2");

                litPendingPayments.Text = DBConnection.ToDecimal(DBConnection.ExecuteScalar(
                    "SELECT ISNULL(SUM(DueAmount), 0) FROM dbo.Invoices WHERE DueAmount > 0")).ToString("N2");

                litPendingCount.Text = DBConnection.ToInt(DBConnection.ExecuteScalar(
                    "SELECT COUNT(*) FROM dbo.Invoices WHERE DueAmount > 0")).ToString();

                DataTable dtSales = DBConnection.ExecuteDataTable(
                    @"SELECT TOP 6 i.InvoiceID, i.InvoiceNumber, c.FullName AS CustomerName,
                             i.InvoiceDate, i.PaymentMethod, i.TotalPayable, i.DueAmount, i.PaymentStatus,
                             ISNULL((SELECT SUM(ii.Quantity) FROM dbo.InvoiceItems ii WHERE ii.InvoiceID = i.InvoiceID), 0) AS ItemCount
                      FROM dbo.Invoices i
                      INNER JOIN dbo.Customers c ON i.CustomerID = c.CustomerID
                      ORDER BY i.InvoiceDate DESC, i.InvoiceID DESC");

                rptRecentSales.DataSource = dtSales;
                rptRecentSales.DataBind();
                phNoSales.Visible = dtSales.Rows.Count == 0;

                DataTable dtLow = DBConnection.ExecuteDataTable(
                    @"SELECT TOP 6 ProductName, Category, StockQuantity, MinimumStock
                      FROM dbo.Products
                      WHERE StockQuantity <= MinimumStock AND Status = 'Active'
                      ORDER BY StockQuantity ASC, ProductName ASC");

                rptLowStock.DataSource = dtLow;
                rptLowStock.DataBind();
                phNoLowStock.Visible = dtLow.Rows.Count == 0;

                DataTable dtTx = DBConnection.ExecuteDataTable(
                    @"SELECT TOP 6 st.TransactionType, st.Quantity, st.TransactionDate, p.ProductName
                      FROM dbo.StockTransactions st
                      INNER JOIN dbo.Products p ON st.ProductID = p.ProductID
                      ORDER BY st.TransactionDate DESC, st.TransactionID DESC");

                rptRecentTx.DataSource = dtTx;
                rptRecentTx.DataBind();
                phNoTx.Visible = dtTx.Rows.Count == 0;
            }
            catch (Exception ex)
            {
                SecurityHelper.ShowMessage(lblMessage, SecurityHelper.FormatSafeError(ex, "Unable to load dashboard metrics."), false);
            }
        }
    }
}
