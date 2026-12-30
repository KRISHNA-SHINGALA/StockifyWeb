using System;
using System.Data.SqlClient;
using System.Web.UI;
using StockifyWeb.DAL;

namespace StockifyWeb
{
    public partial class Register : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack && Session["UserID"] != null)
            {
                Response.Redirect("~/Screens/Dashboard.aspx", false);
                Context.ApplicationInstance.CompleteRequest();
            }
        }

        protected void btnRegister_Click(object sender, EventArgs e)
        {
            lblTermsError.Visible = false;

            if (!chkTerms.Checked)
            {
                lblTermsError.Visible = true;
                return;
            }

            if (!Page.IsValid) return;

            string username = txtUsername.Text.Trim();
            string fullName = txtFullName.Text.Trim();
            string password = txtPassword.Text;

            if (password.Length < 6)
            {
                SecurityHelper.ShowMessage(lblMessage, "Password must be at least 6 characters long.", false);
                return;
            }

            try
            {
                int existing = DBConnection.ToInt(DBConnection.ExecuteScalar(
                    "SELECT COUNT(*) FROM dbo.Users WHERE LOWER(Username) = LOWER(@Username)",
                    new SqlParameter("@Username", username)));

                if (existing > 0)
                {
                    SecurityHelper.ShowMessage(lblMessage, "An account with this email already exists.", false);
                    return;
                }

                string hash = SecurityHelper.HashPassword(password);
                DBConnection.ExecuteNonQuery(
                    @"INSERT INTO dbo.Users (FullName, Username, PasswordHash, Role, AccountStatus)
                      VALUES (@FullName, @Username, @PasswordHash, @Role, 'Active')",
                    new SqlParameter("@FullName", fullName),
                    new SqlParameter("@Username", username),
                    new SqlParameter("@PasswordHash", hash),
                    new SqlParameter("@Role", "Admin"));

                Response.Redirect("~/Screens/Login.aspx?registered=1", false);
                Context.ApplicationInstance.CompleteRequest();
            }
            catch (Exception ex)
            {
                SecurityHelper.ShowMessage(lblMessage, SecurityHelper.FormatSafeError(ex, "Registration failed. Please try again."), false);
            }
        }
    }
}
