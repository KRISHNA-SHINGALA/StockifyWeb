using System;
using System.Web.UI;
using StockifyWeb.DAL;

namespace StockifyWeb
{
    public partial class Sidebar : UserControl
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (phAdminLinks != null)
            {
                phAdminLinks.Visible = SecurityHelper.IsAdmin(Session);
            }
        }

        protected void btnLogout_Click(object sender, EventArgs e)
        {
            Session.Clear();
            Session.Abandon();
            Response.Redirect("~/Screens/Login.aspx?logout=1", false);
            Context.ApplicationInstance.CompleteRequest();
        }
    }
}
