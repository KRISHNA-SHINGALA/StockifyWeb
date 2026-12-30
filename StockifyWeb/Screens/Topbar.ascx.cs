using System;
using System.Web;
using System.Web.UI;
using StockifyWeb.DAL;

namespace StockifyWeb
{
    public partial class Topbar : UserControl
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            string fullName = SecurityHelper.GetFullName(Session);
            string role = SecurityHelper.GetRole(Session);

            litUserName.Text = HttpUtility.HtmlEncode(fullName);
            litUserRole.Text = HttpUtility.HtmlEncode(role == "Admin" ? "Store Administrator" : role);
            litInitials.Text = GetInitials(fullName);

            try
            {
                int lowCount = DBConnection.ToInt(DBConnection.ExecuteScalar(
                    "SELECT COUNT(*) FROM dbo.Products WHERE StockQuantity <= MinimumStock AND Status = 'Active'"));
                if (lowCount > 0)
                {
                    lblLowStockCount.Text = lowCount.ToString();
                    lblLowStockCount.Visible = true;
                }
                else
                {
                    lblLowStockCount.Visible = false;
                }
            }
            catch
            {
                lblLowStockCount.Visible = false;
            }
        }

        protected void btnTopSearch_Click(object sender, EventArgs e)
        {
            string q = txtGlobalSearch.Text.Trim();
            Response.Redirect("~/Screens/Inventory.aspx?q=" + HttpUtility.UrlEncode(q), false);
            Context.ApplicationInstance.CompleteRequest();
        }

        private string GetInitials(string name)
        {
            if (string.IsNullOrWhiteSpace(name)) return "U";
            string[] parts = name.Trim().Split(new[] { ' ' }, StringSplitOptions.RemoveEmptyEntries);
            if (parts.Length == 1) return parts[0].Substring(0, 1).ToUpper();
            return (parts[0].Substring(0, 1) + parts[parts.Length - 1].Substring(0, 1)).ToUpper();
        }
    }
}
