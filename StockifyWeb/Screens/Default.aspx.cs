using System;
using System.Web.UI;

using StockifyWeb.DAL;
using System.Data.SqlClient;

namespace StockifyWeb
{
    public partial class Default : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            using (SqlConnection con = DBConnection.GetConnection())
            {
                con.Open();

                // Yahan database ka kaam hoga
            }
        }
    }
}