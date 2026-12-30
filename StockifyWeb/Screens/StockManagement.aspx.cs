using System;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI;
using System.Web.UI.WebControls;
using StockifyWeb.DAL;

namespace StockifyWeb
{
    public partial class StockManagement : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!SecurityHelper.RequireLogin(this)) return;

            if (!IsPostBack)
            {
                BindProductsDropdown();
                BindLowStock();
                BindHistory();

                int pid = DBConnection.ToInt(Request.QueryString["productId"]);
                if (pid > 0 && ddlProduct.Items.FindByValue(pid.ToString()) != null)
                {
                    ddlProduct.SelectedValue = pid.ToString();
                    ShowCurrentStock(pid);
                }
            }
        }

        private void BindProductsDropdown()
        {
            DataTable dt = DBConnection.ExecuteDataTable("SELECT ProductID, ProductName + ' (' + BarcodeSKU + ')' AS DisplayName FROM dbo.Products ORDER BY ProductName ASC");
            ddlProduct.DataSource = dt;
            ddlProduct.DataTextField = "DisplayName";
            ddlProduct.DataValueField = "ProductID";
            ddlProduct.DataBind();
            ddlProduct.Items.Insert(0, new ListItem("Select Product...", ""));
        }

        private void BindLowStock()
        {
            DataTable dt = DBConnection.ExecuteDataTable(
                @"SELECT ProductID, ProductName, Category, StockQuantity, MinimumStock
                  FROM dbo.Products
                  WHERE StockQuantity <= MinimumStock AND Status = 'Active'
                  ORDER BY StockQuantity ASC");
            rptLowStock.DataSource = dt;
            rptLowStock.DataBind();
            phNoLow.Visible = dt.Rows.Count == 0;
        }

        private void BindHistory()
        {
            string txType = ddlFilterType.SelectedValue;
            DataTable dt = DBConnection.ExecuteDataTable(
                @"SELECT TOP 40 st.TransactionDate, st.TransactionType, st.Quantity, ISNULL(st.Remarks, '') AS Remarks, p.ProductName
                  FROM dbo.StockTransactions st
                  INNER JOIN dbo.Products p ON st.ProductID = p.ProductID
                  WHERE (@Type = '' OR st.TransactionType = @Type)
                  ORDER BY st.TransactionDate DESC, st.TransactionID DESC",
                new SqlParameter("@Type", txType));
            rptHistory.DataSource = dt;
            rptHistory.DataBind();
            phNoHistory.Visible = dt.Rows.Count == 0;
        }

        private void ShowCurrentStock(int productId)
        {
            if (productId <= 0)
            {
                litCurrentStock.Text = "-";
                return;
            }
            DataTable dt = DBConnection.ExecuteDataTable("SELECT StockQuantity, Unit FROM dbo.Products WHERE ProductID = @Id", new SqlParameter("@Id", productId));
            if (dt.Rows.Count > 0)
            {
                litCurrentStock.Text = dt.Rows[0]["StockQuantity"] + " " + dt.Rows[0]["Unit"];
            }
        }

        protected void ddlProduct_SelectedIndexChanged(object sender, EventArgs e)
        {
            ShowCurrentStock(DBConnection.ToInt(ddlProduct.SelectedValue));
        }

        protected void rptLowStock_ItemCommand(object source, RepeaterCommandEventArgs e)
        {
            if (e.CommandName == "SelectProd")
            {
                int pid = DBConnection.ToInt(e.CommandArgument);
                if (ddlProduct.Items.FindByValue(pid.ToString()) != null)
                {
                    ddlProduct.SelectedValue = pid.ToString();
                    ddlTxType.SelectedValue = "StockIn";
                    ShowCurrentStock(pid);
                }
            }
        }

        protected void FilterChanged(object sender, EventArgs e)
        {
            BindHistory();
        }

        protected void btnUpdateStock_Click(object sender, EventArgs e)
        {
            if (!Page.IsValid) return;

            int productId = DBConnection.ToInt(ddlProduct.SelectedValue);
            string txType = ddlTxType.SelectedValue;
            int qty = DBConnection.ToInt(txtQty.Text, -1);
            string remarks = txtRemarks.Text.Trim();

            if (productId <= 0 || qty < 0)
            {
                SecurityHelper.ShowMessage(lblMessage, "Select a valid product and non-negative quantity.", false);
                return;
            }
            if ((txType == "StockIn" || txType == "StockOut") && qty == 0)
            {
                SecurityHelper.ShowMessage(lblMessage, "Quantity must be greater than 0 for Stock In or Stock Out.", false);
                return;
            }

            try
            {
                using (SqlConnection con = DBConnection.GetConnection())
                {
                    con.Open();
                    using (SqlTransaction tx = con.BeginTransaction())
                    {
                        try
                        {
                            int currentStock = 0;
                            using (SqlCommand cmdChk = new SqlCommand("SELECT StockQuantity FROM dbo.Products WITH (UPDLOCK) WHERE ProductID = @Pid", con, tx))
                            {
                                cmdChk.Parameters.AddWithValue("@Pid", productId);
                                object res = cmdChk.ExecuteScalar();
                                if (res == null) throw new InvalidOperationException("Product not found.");
                                currentStock = Convert.ToInt32(res);
                            }

                            int newStock = currentStock;
                            int delta = 0;

                            if (txType == "StockIn")
                            {
                                newStock = currentStock + qty;
                                delta = qty;
                            }
                            else if (txType == "StockOut")
                            {
                                if (qty > currentStock)
                                    throw new InvalidOperationException("Cannot remove " + qty + " units; only " + currentStock + " units are available.");
                                newStock = currentStock - qty;
                                delta = -qty;
                            }
                            else // Adjustment sets exact quantity
                            {
                                newStock = qty;
                                delta = qty - currentStock;
                            }

                            using (SqlCommand cmdUpd = new SqlCommand("UPDATE dbo.Products SET StockQuantity = @NewStock, UpdatedDate = GETDATE() WHERE ProductID = @Pid", con, tx))
                            {
                                cmdUpd.Parameters.AddWithValue("@NewStock", newStock);
                                cmdUpd.Parameters.AddWithValue("@Pid", productId);
                                cmdUpd.ExecuteNonQuery();
                            }

                            using (SqlCommand cmdLog = new SqlCommand(
                                @"INSERT INTO dbo.StockTransactions (ProductID, TransactionType, Quantity, ReferenceID, ReferenceType, Remarks)
                                  VALUES (@Pid, @Type, @Delta, @Pid, 'ManualStock', @Remarks)", con, tx))
                            {
                                cmdLog.Parameters.AddWithValue("@Pid", productId);
                                cmdLog.Parameters.AddWithValue("@Type", txType);
                                cmdLog.Parameters.AddWithValue("@Delta", delta);
                                cmdLog.Parameters.AddWithValue("@Remarks", remarks);
                                cmdLog.ExecuteNonQuery();
                            }

                            tx.Commit();
                        }
                        catch
                        {
                            tx.Rollback();
                            throw;
                        }
                    }
                }

                txtQty.Text = "";
                txtRemarks.Text = "";
                ShowCurrentStock(productId);
                BindLowStock();
                BindHistory();
                SecurityHelper.ShowMessage(lblMessage, "Stock updated and logged successfully.", true);
            }
            catch (InvalidOperationException ex)
            {
                SecurityHelper.ShowMessage(lblMessage, ex.Message, false);
            }
            catch (Exception ex)
            {
                SecurityHelper.ShowMessage(lblMessage, SecurityHelper.FormatSafeError(ex, "Unable to update stock."), false);
            }
        }
    }
}
