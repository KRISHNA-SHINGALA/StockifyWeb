using System;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI;
using StockifyWeb.DAL;

namespace StockifyWeb
{
    public partial class Login : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                if (Request.QueryString["logout"] == "1")
                {
                    Session.Clear();
                    Session.Abandon();
                    SecurityHelper.ShowMessage(lblMessage, "You have been logged out successfully.", true);
                }
                else if (Request.QueryString["registered"] == "1")
                {
                    SecurityHelper.ShowMessage(lblMessage, "Registration successful! Please login with your credentials.", true);
                }
                else if (Request.QueryString["auth"] == "required")
                {
                    SecurityHelper.ShowMessage(lblMessage, "Please sign in to continue.", false);
                }
                else if (Session["UserID"] != null)
                {
                    Response.Redirect("~/Screens/Dashboard.aspx", false);
                    Context.ApplicationInstance.CompleteRequest();
                }
            }
        }

        protected void btnLogin_Click(object sender, EventArgs e)
        {
            if (!Page.IsValid) return;

            string username = txtUsername.Text.Trim();
            string password = txtPassword.Text;

            try
            {
                DataTable dt = DBConnection.ExecuteDataTable(
                    @"SELECT UserID, FullName, Username, PasswordHash, Role, EmployeeID, AccountStatus
                      FROM dbo.Users
                      WHERE LOWER(Username) = LOWER(@Username)",
                    new SqlParameter("@Username", username));

                if (dt.Rows.Count == 0)
                {
                    SecurityHelper.ShowMessage(lblMessage, "Invalid email or password.", false);
                    return;
                }

                DataRow row = dt.Rows[0];
                string status = row["AccountStatus"].ToString();
                if (!string.Equals(status, "Active", StringComparison.OrdinalIgnoreCase))
                {
                    SecurityHelper.ShowMessage(lblMessage, "Your account is currently inactive. Contact the administrator.", false);
                    return;
                }

                string storedHash = row["PasswordHash"].ToString();
                if (!SecurityHelper.VerifyPassword(password, storedHash))
                {
                    SecurityHelper.ShowMessage(lblMessage, "Invalid email or password.", false);
                    return;
                }

                Session["UserID"] = Convert.ToInt32(row["UserID"]);
                Session["Username"] = row["Username"].ToString();
                Session["FullName"] = row["FullName"].ToString();
                Session["Role"] = row["Role"].ToString();
                Session["EmployeeID"] = row["EmployeeID"] == DBNull.Value ? null : (int?)Convert.ToInt32(row["EmployeeID"]);

                Response.Redirect("~/Screens/Dashboard.aspx", false);
                Context.ApplicationInstance.CompleteRequest();
            }
            catch (Exception ex)
            {
                SecurityHelper.ShowMessage(lblMessage, SecurityHelper.FormatSafeError(ex, "Unable to sign in right now. Please try again."), false);
            }
        }
    }
}
