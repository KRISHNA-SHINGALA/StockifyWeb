
using System;
using System.Configuration;
using System.Data.SqlClient;

namespace StockifyWeb
{
    public partial class TestDB : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                try
                {
                    string connectionString =
                        ConfigurationManager.ConnectionStrings["StockifyDB"].ConnectionString;

                    using (SqlConnection con = new SqlConnection(connectionString))
                    {
                        con.Open();
                        lblStatus.Text = "Database Connection Successful!";
                    }
                }
                catch (Exception ex)
                {
                    lblStatus.Text = "Database Connection Failed: " + ex.Message;
                }
            }
        }
    }
}
