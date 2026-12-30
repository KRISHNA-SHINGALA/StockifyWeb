using System;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI;
using StockifyWeb.DAL;

namespace StockifyWeb
{
    public partial class InvoiceDetails : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!SecurityHelper.RequireLogin(this)) return;

            if (!IsPostBack)
            {
                if (Request.QueryString["created"] == "1")
                {
                    SecurityHelper.ShowMessage(lblMessage, "Invoice generated and stock updated successfully!", true);
                }

                int invoiceId = DBConnection.ToInt(Request.QueryString["id"]);
                if (invoiceId <= 0)
                {
                    pnlInvoice.Visible = false;
                    SecurityHelper.ShowMessage(lblMessage, "Invalid invoice ID.", false);
                    return;
                }
                LoadInvoice(invoiceId);
            }
        }

        private void LoadInvoice(int invoiceId)
        {
            DataTable dtShop = DBConnection.ExecuteDataTable("SELECT TOP 1 ShopName, Address, Phone, GSTIN FROM dbo.Settings");
            if (dtShop.Rows.Count > 0)
            {
                DataRow s = dtShop.Rows[0];
                litShopName.Text = Server.HtmlEncode(s["ShopName"].ToString());
                litShopAddress.Text = Server.HtmlEncode(s["Address"].ToString());
                litShopPhone.Text = Server.HtmlEncode(s["Phone"].ToString());
                litShopGst.Text = Server.HtmlEncode(s["GSTIN"].ToString());
            }

            DataTable dtInv = DBConnection.ExecuteDataTable(
                @"SELECT i.*, c.FullName AS CustomerName, c.Phone AS CustomerPhone, ISNULL(c.Address, '') AS CustomerAddress,
                         ISNULL(e.FullName, 'Counter Staff') AS CashierName
                  FROM dbo.Invoices i
                  INNER JOIN dbo.Customers c ON i.CustomerID = c.CustomerID
                  LEFT JOIN dbo.Employees e ON i.CashierID = e.EmployeeID
                  WHERE i.InvoiceID = @Id",
                new SqlParameter("@Id", invoiceId));

            if (dtInv.Rows.Count == 0)
            {
                pnlInvoice.Visible = false;
                SecurityHelper.ShowMessage(lblMessage, "Invoice not found.", false);
                return;
            }

            DataRow r = dtInv.Rows[0];
            litInvoiceNumber.Text = Server.HtmlEncode(r["InvoiceNumber"].ToString());
            litInvoiceDate.Text = Convert.ToDateTime(r["InvoiceDate"]).ToString("dd MMM yyyy, hh:mm tt");
            litStatus.Text = Server.HtmlEncode(r["PaymentStatus"].ToString());
            litCustomerName.Text = Server.HtmlEncode(r["CustomerName"].ToString());
            litCustomerPhone.Text = Server.HtmlEncode(r["CustomerPhone"].ToString());
            litCustomerAddress.Text = Server.HtmlEncode(r["CustomerAddress"].ToString());
            litCashier.Text = Server.HtmlEncode(r["CashierName"].ToString());
            litMethod.Text = Server.HtmlEncode(r["PaymentMethod"].ToString());

            litSubtotal.Text = Convert.ToDecimal(r["Subtotal"]).ToString("N2");
            litDiscPct.Text = Convert.ToDecimal(r["DiscountPercent"]).ToString("0.##");
            litDiscAmt.Text = Convert.ToDecimal(r["DiscountAmount"]).ToString("N2");
            litGstAmt.Text = Convert.ToDecimal(r["GSTAmount"]).ToString("N2");
            litGrandTotal.Text = Convert.ToDecimal(r["TotalPayable"]).ToString("N2");
            litPaid.Text = Convert.ToDecimal(r["PaidAmount"]).ToString("N2");

            decimal due = Convert.ToDecimal(r["DueAmount"]);
            litDue.Text = due.ToString("N2");
            if (due > 0)
            {
                hlPayNow.Visible = true;
                hlPayNow.NavigateUrl = "Payments.aspx?invoiceId=" + invoiceId;
            }

            DataTable dtItems = DBConnection.ExecuteDataTable(
                @"SELECT ii.*, p.ProductName
                  FROM dbo.InvoiceItems ii
                  INNER JOIN dbo.Products p ON ii.ProductID = p.ProductID
                  WHERE ii.InvoiceID = @Id",
                new SqlParameter("@Id", invoiceId));
            rptItems.DataSource = dtItems;
            rptItems.DataBind();

            DataTable dtPay = DBConnection.ExecuteDataTable(
                @"SELECT PaymentDate, PaymentMethod, ISNULL(TransactionReference, '') AS TransactionReference,
                         ISNULL(Notes, '') AS Notes, Amount
                  FROM dbo.Payments
                  WHERE InvoiceID = @Id
                  ORDER BY PaymentDate DESC",
                new SqlParameter("@Id", invoiceId));
            rptPayments.DataSource = dtPay;
            rptPayments.DataBind();
            phNoPay.Visible = dtPay.Rows.Count == 0;
        }
    }
}
