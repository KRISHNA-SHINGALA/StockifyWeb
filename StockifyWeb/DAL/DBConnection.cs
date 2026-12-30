using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;

namespace StockifyWeb.DAL
{
    /// <summary>
    /// Centralized ADO.NET database connection and parameterized query helper.
    /// </summary>
    public class DBConnection
    {
        public static string ConnectionString
        {
            get
            {
                return ConfigurationManager.ConnectionStrings["StockifyDB"].ConnectionString;
            }
        }

        public static SqlConnection GetConnection()
        {
            return new SqlConnection(ConnectionString);
        }

        public static DataTable ExecuteDataTable(string sql, params SqlParameter[] parameters)
        {
            DataTable dt = new DataTable();
            using (SqlConnection con = GetConnection())
            using (SqlCommand cmd = new SqlCommand(sql, con))
            {
                if (parameters != null && parameters.Length > 0)
                    cmd.Parameters.AddRange(parameters);

                using (SqlDataAdapter da = new SqlDataAdapter(cmd))
                {
                    da.Fill(dt);
                }
            }
            return dt;
        }

        public static object ExecuteScalar(string sql, params SqlParameter[] parameters)
        {
            using (SqlConnection con = GetConnection())
            using (SqlCommand cmd = new SqlCommand(sql, con))
            {
                if (parameters != null && parameters.Length > 0)
                    cmd.Parameters.AddRange(parameters);

                con.Open();
                return cmd.ExecuteScalar();
            }
        }

        public static int ExecuteNonQuery(string sql, params SqlParameter[] parameters)
        {
            using (SqlConnection con = GetConnection())
            using (SqlCommand cmd = new SqlCommand(sql, con))
            {
                if (parameters != null && parameters.Length > 0)
                    cmd.Parameters.AddRange(parameters);

                con.Open();
                return cmd.ExecuteNonQuery();
            }
        }

        public static int ToInt(object val, int fallback = 0)
        {
            if (val == null || val == DBNull.Value) return fallback;
            int result;
            return int.TryParse(val.ToString(), out result) ? result : fallback;
        }

        public static decimal ToDecimal(object val, decimal fallback = 0m)
        {
            if (val == null || val == DBNull.Value) return fallback;
            decimal result;
            return decimal.TryParse(val.ToString(), out result) ? result : fallback;
        }
    }
}
