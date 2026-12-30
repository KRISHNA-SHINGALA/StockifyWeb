using System;
using System.Data.SqlClient;
using System.Diagnostics;
using System.Security.Cryptography;
using System.Web.SessionState;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace StockifyWeb.DAL
{
    /// <summary>
    /// Security, password hashing, session authentication, and UI feedback helpers.
    /// </summary>
    public static class SecurityHelper
    {
        private const int SaltSize = 16;
        private const int HashSize = 32;
        private const int Iterations = 10000;

        public static string HashPassword(string password)
        {
            if (string.IsNullOrEmpty(password))
                throw new ArgumentException("Password cannot be empty.");

            byte[] salt = new byte[SaltSize];
            using (var rng = RandomNumberGenerator.Create())
            {
                rng.GetBytes(salt);
            }

            using (var pbkdf2 = new Rfc2898DeriveBytes(password, salt, Iterations))
            {
                byte[] hash = pbkdf2.GetBytes(HashSize);
                return Convert.ToBase64String(salt) + ":" + Convert.ToBase64String(hash);
            }
        }

        public static bool VerifyPassword(string password, string storedHash)
        {
            if (string.IsNullOrEmpty(password) || string.IsNullOrEmpty(storedHash))
                return false;

            string[] parts = storedHash.Split(':');
            if (parts.Length != 2)
                return false;

            try
            {
                byte[] salt = Convert.FromBase64String(parts[0]);
                byte[] expectedHash = Convert.FromBase64String(parts[1]);

                using (var pbkdf2 = new Rfc2898DeriveBytes(password, salt, Iterations))
                {
                    byte[] actualHash = pbkdf2.GetBytes(expectedHash.Length);
                    return SlowEquals(actualHash, expectedHash);
                }
            }
            catch
            {
                return false;
            }
        }

        private static bool SlowEquals(byte[] a, byte[] b)
        {
            uint diff = (uint)a.Length ^ (uint)b.Length;
            for (int i = 0; i < a.Length && i < b.Length; i++)
                diff |= (uint)(a[i] ^ b[i]);
            return diff == 0;
        }

        public static bool RequireLogin(Page page, params string[] allowedRoles)
        {
            if (page.Session["UserID"] == null)
            {
                page.Response.Redirect("~/Screens/Login.aspx?auth=required", false);
                System.Web.HttpContext.Current.ApplicationInstance.CompleteRequest();
                return false;
            }

            if (allowedRoles != null && allowedRoles.Length > 0)
            {
                string role = GetRole(page.Session);
                bool match = false;
                foreach (string r in allowedRoles)
                {
                    if (string.Equals(role, r, StringComparison.OrdinalIgnoreCase))
                    {
                        match = true;
                        break;
                    }
                }
                if (!match)
                {
                    page.Response.Redirect("~/Screens/Dashboard.aspx?denied=1", false);
                    System.Web.HttpContext.Current.ApplicationInstance.CompleteRequest();
                    return false;
                }
            }
            return true;
        }

        public static bool IsAdmin(HttpSessionState session)
        {
            return string.Equals(GetRole(session), "Admin", StringComparison.OrdinalIgnoreCase);
        }

        public static string GetRole(HttpSessionState session)
        {
            return session["Role"] != null ? session["Role"].ToString() : "Employee";
        }

        public static string GetFullName(HttpSessionState session)
        {
            return session["FullName"] != null ? session["FullName"].ToString() : "User";
        }

        public static int? GetEmployeeId(HttpSessionState session)
        {
            if (session["EmployeeID"] == null) return null;
            int id;
            return int.TryParse(session["EmployeeID"].ToString(), out id) ? id : (int?)null;
        }

        public static string FormatSafeError(Exception ex, string defaultMessage = "An unexpected error occurred while processing your request.")
        {
            Debug.WriteLine("Stockify Error: " + ex);
            SqlException sqlEx = ex as SqlException;
            if (sqlEx != null)
            {
                if (sqlEx.Number == 547)
                    return "This record cannot be deleted or modified because it is linked to existing transactions.";
                if (sqlEx.Number == 2627 || sqlEx.Number == 2601)
                    return "A duplicate record with the same unique code, phone, or name already exists.";
            }
            return defaultMessage;
        }

        public static void ShowMessage(Label lbl, string message, bool isSuccess)
        {
            if (lbl == null) return;
            lbl.Text = System.Web.HttpUtility.HtmlEncode(message);
            lbl.CssClass = isSuccess
                ? "alert alert-success d-block py-2 px-3 small fw-semibold mb-3"
                : "alert alert-danger d-block py-2 px-3 small fw-semibold mb-3";
            lbl.Visible = true;
        }
    }
}
