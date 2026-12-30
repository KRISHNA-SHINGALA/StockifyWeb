using System;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI;
using System.Web.UI.WebControls;
using StockifyWeb.DAL;

namespace StockifyWeb
{
    public partial class Customers : Page
    {
        protected int SelectedCustomerId
        {
            get { return ViewState["SelCustId"] != null ? (int)ViewState["SelCustId"] : 0; }
            set { ViewState["SelCustId"] = value; }
        }

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!SecurityHelper.RequireLogin(this)) return;

            if (!IsPostBack)
            {
                if (Request.QueryString["saved"] == "1")
                    SecurityHelper.ShowMessage(lblMessage, "Customer added successfully.", true);
                else if (Request.QueryString["updated"] == "1")
                    SecurityHelper.ShowMessage(lblMessage, "Customer updated successfully.", true);

                BindCustomers();
            }
        }

        private void BindCustomers()
        {
            int count = DBConnection.ToInt(DBConnection.ExecuteScalar("SELECT COUNT(*) FROM dbo.Customers"));
            decimal totalDue = DBConnection.ToDecimal(DBConnection.ExecuteScalar("SELECT ISNULL(SUM(CurrentBalance), 0) FROM dbo.Customers"));
            litSubtitle.Text = count + " customers · ₹" + totalDue.ToString("N2") + " outstanding";

            string search = txtSearch.Text.Trim();
            DataTable dt = DBConnection.ExecuteDataTable(
                @"SELECT c.CustomerID, c.FullName, c.CustomerType, c.Phone, ISNULL(c.Address, '') AS Address, c.CurrentBalance,
                         (SELECT COUNT(*) FROM dbo.Invoices i WHERE i.CustomerID = c.CustomerID) AS OrderCount,
                         ISNULL((SELECT SUM(i.TotalPayable) FROM dbo.Invoices i WHERE i.CustomerID = c.CustomerID), 0) AS TotalSpent
                  FROM dbo.Customers c
                  WHERE (@Search = '' OR c.FullName LIKE '%' + @Search + '%' OR c.Phone LIKE '%' + @Search + '%' OR c.Address LIKE '%' + @Search + '%')
                  ORDER BY c.CustomerID DESC",
                new SqlParameter("@Search", search));

            if (SelectedCustomerId == 0 && dt.Rows.Count > 0)
            {
                SelectedCustomerId = Convert.ToInt32(dt.Rows[0]["CustomerID"]);
            }

            rptCustomers.DataSource = dt;
            rptCustomers.DataBind();
            phNoCustomers.Visible = dt.Rows.Count == 0;

            LoadCustomerProfile(SelectedCustomerId);
        }

        private void LoadCustomerProfile(int customerId)
        {
            if (customerId <= 0)
            {
                litProfileName.Text = "No customer selected";
                litProfileMeta.Text = "-";
                litProfileOrders.Text = "0";
                litProfileSpent.Text = "0.00";
                litProfileBalance.Text = "0.00";
                litProfilePhone.Text = "-";
                litProfileAddress.Text = "-";
                rptHistory.DataSource = null;
                rptHistory.DataBind();
                phNoHistory.Visible = true;
                return;
            }

            DataTable dt = DBConnection.ExecuteDataTable(
                @"SELECT c.CustomerID, c.FullName, c.CustomerType, c.Phone, ISNULL(c.Address, 'N/A') AS Address, c.CurrentBalance,
                         (SELECT COUNT(*) FROM dbo.Invoices i WHERE i.CustomerID = c.CustomerID) AS OrderCount,
                         ISNULL((SELECT SUM(i.TotalPayable) FROM dbo.Invoices i WHERE i.CustomerID = c.CustomerID), 0) AS TotalSpent
                  FROM dbo.Customers c WHERE c.CustomerID = @Id",
                new SqlParameter("@Id", customerId));

            if (dt.Rows.Count > 0)
            {
                DataRow r = dt.Rows[0];
                string name = r["FullName"].ToString();
                litAvatar.Text = name.Length >= 2 ? name.Substring(0, 2).ToUpper() : name.ToUpper();
                litProfileName.Text = Server.HtmlEncode(name);
                litProfileMeta.Text = Server.HtmlEncode(r["CustomerType"] + " account · CUS-" + customerId);
                litProfileOrders.Text = r["OrderCount"].ToString();
                litProfileSpent.Text = Convert.ToDecimal(r["TotalSpent"]).ToString("N2");
                litProfileBalance.Text = Convert.ToDecimal(r["CurrentBalance"]).ToString("N2");
                litProfilePhone.Text = Server.HtmlEncode(r["Phone"].ToString());
                litProfileAddress.Text = Server.HtmlEncode(r["Address"].ToString());
            }

            DataTable dtHist = DBConnection.ExecuteDataTable(
                @"SELECT TOP 10 i.InvoiceID, i.InvoiceNumber, i.InvoiceDate, i.PaymentMethod, i.TotalPayable, i.DueAmount,
                         ISNULL((SELECT SUM(ii.Quantity) FROM dbo.InvoiceItems ii WHERE ii.InvoiceID = i.InvoiceID), 0) AS ItemCount
                  FROM dbo.Invoices i
                  WHERE i.CustomerID = @Id
                  ORDER BY i.InvoiceDate DESC",
                new SqlParameter("@Id", customerId));
            rptHistory.DataSource = dtHist;
            rptHistory.DataBind();
            phNoHistory.Visible = dtHist.Rows.Count == 0;
        }

        protected void btnSearch_Click(object sender, EventArgs e)
        {
            SelectedCustomerId = 0;
            BindCustomers();
        }

        protected void rptCustomers_ItemCommand(object source, RepeaterCommandEventArgs e)
        {
            int custId = DBConnection.ToInt(e.CommandArgument);
            if (custId <= 0) return;

            if (e.CommandName == "SelectCustomer")
            {
                SelectedCustomerId = custId;
                BindCustomers();
            }
            else if (e.CommandName == "DeleteCustomer")
            {
                try
                {
                    int hasInvoices = DBConnection.ToInt(DBConnection.ExecuteScalar(
                        "SELECT COUNT(*) FROM dbo.Invoices WHERE CustomerID = @Id",
                        new SqlParameter("@Id", custId)));
                    if (hasInvoices > 0)
                    {
                        SecurityHelper.ShowMessage(lblMessage, "Cannot delete this customer because they have existing sales invoices.", false);
                        return;
                    }

                    DBConnection.ExecuteNonQuery("DELETE FROM dbo.Customers WHERE CustomerID = @Id", new SqlParameter("@Id", custId));
                    if (SelectedCustomerId == custId) SelectedCustomerId = 0;
                    SecurityHelper.ShowMessage(lblMessage, "Customer deleted successfully.", true);
                    BindCustomers();
                }
                catch (Exception ex)
                {
                    SecurityHelper.ShowMessage(lblMessage, SecurityHelper.FormatSafeError(ex, "Unable to delete customer."), false);
                }
            }
        }

        protected string GetTypeBadge(string type)
        {
            if (type == "Wholesale") return "cust-badge cust-wholesale";
            if (type == "Institute") return "cust-badge cust-institute";
            return "cust-badge cust-retail";
        }
    }
}
