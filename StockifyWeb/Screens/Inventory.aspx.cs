using System;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI;
using System.Web.UI.WebControls;
using StockifyWeb.DAL;

namespace StockifyWeb
{
    public partial class Inventory : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!SecurityHelper.RequireLogin(this)) return;

            if (!IsPostBack)
            {
                BindCategoryFilter();
                if (!string.IsNullOrEmpty(Request.QueryString["q"]))
                {
                    txtSearch.Text = Request.QueryString["q"];
                }
                BindProducts();
            }
        }

        private void BindCategoryFilter()
        {
            DataTable dt = DBConnection.ExecuteDataTable("SELECT CategoryID, CategoryName FROM dbo.Categories ORDER BY CategoryName ASC");
            ddlCategoryFilter.DataSource = dt;
            ddlCategoryFilter.DataTextField = "CategoryName";
            ddlCategoryFilter.DataValueField = "CategoryID";
            ddlCategoryFilter.DataBind();
            ddlCategoryFilter.Items.Insert(0, new ListItem("All Category", ""));
        }

        private void BindProducts()
        {
            int totalProducts = DBConnection.ToInt(DBConnection.ExecuteScalar("SELECT COUNT(*) FROM dbo.Products"));
            int totalCats = DBConnection.ToInt(DBConnection.ExecuteScalar("SELECT COUNT(*) FROM dbo.Categories"));
            litSubtitle.Text = totalProducts + " products tracked across " + totalCats + " categories";

            string search = txtSearch.Text.Trim();
            int catId = DBConnection.ToInt(ddlCategoryFilter.SelectedValue);
            string stockFilter = ddlStockStatus.SelectedValue;

            string sql = @"
                SELECT p.ProductID, p.ProductName, p.BrandName, p.BarcodeSKU, p.PurchasePrice, p.SellingPrice,
                       p.StockQuantity, p.MinimumStock, p.Unit, c.CategoryName
                FROM dbo.Products p
                INNER JOIN dbo.Categories c ON p.CategoryID = c.CategoryID
                WHERE (@Search = '' OR p.ProductName LIKE '%' + @Search + '%' OR p.BrandName LIKE '%' + @Search + '%' OR p.BarcodeSKU LIKE '%' + @Search + '%')
                  AND (@CatId = 0 OR p.CategoryID = @CatId)";

            if (stockFilter == "InStock")
                sql += " AND p.StockQuantity > p.MinimumStock";
            else if (stockFilter == "LowStock")
                sql += " AND p.StockQuantity > 0 AND p.StockQuantity <= p.MinimumStock";
            else if (stockFilter == "OutOfStock")
                sql += " AND p.StockQuantity = 0";

            sql += " ORDER BY p.ProductID DESC";

            DataTable dt = DBConnection.ExecuteDataTable(sql,
                new SqlParameter("@Search", search),
                new SqlParameter("@CatId", catId));

            rptProducts.DataSource = dt;
            rptProducts.DataBind();
            phNoProducts.Visible = dt.Rows.Count == 0;
        }

        protected void FilterChanged(object sender, EventArgs e)
        {
            BindProducts();
        }

        protected void rptProducts_ItemCommand(object source, RepeaterCommandEventArgs e)
        {
            int productId = DBConnection.ToInt(e.CommandArgument);
            if (productId <= 0) return;

            if (e.CommandName == "ViewProduct")
            {
                DataTable dt = DBConnection.ExecuteDataTable(
                    @"SELECT p.*, c.CategoryName, ISNULL(s.SupplierName, 'Not Assigned') AS SupplierName
                      FROM dbo.Products p
                      INNER JOIN dbo.Categories c ON p.CategoryID = c.CategoryID
                      LEFT JOIN dbo.Suppliers s ON p.SupplierID = s.SupplierID
                      WHERE p.ProductID = @Id",
                    new SqlParameter("@Id", productId));

                if (dt.Rows.Count > 0)
                {
                    DataRow r = dt.Rows[0];
                    litDetailName.Text = Server.HtmlEncode(r["ProductName"].ToString());
                    litDetailMeta.Text = Server.HtmlEncode(r["BrandName"] + " · " + r["CategoryName"] + " · SKU: " + r["BarcodeSKU"] + " · Supplier: " + r["SupplierName"]);
                    litDetailDesc.Text = Server.HtmlEncode(r["Description"] == DBNull.Value || string.IsNullOrWhiteSpace(r["Description"].ToString()) ? "No description available." : r["Description"].ToString());
                    litDetailPurchase.Text = Convert.ToDecimal(r["PurchasePrice"]).ToString("N2");
                    litDetailSelling.Text = Convert.ToDecimal(r["SellingPrice"]).ToString("N2");
                    litDetailStock.Text = r["StockQuantity"] + " " + Server.HtmlEncode(r["Unit"].ToString());
                    litDetailMin.Text = r["MinimumStock"].ToString();
                    litDetailGst.Text = Convert.ToDecimal(r["GSTSlab"]).ToString("0.##");
                    pnlDetails.Visible = true;
                }
            }
            else if (e.CommandName == "DeleteProduct")
            {
                try
                {
                    int linkedSales = DBConnection.ToInt(DBConnection.ExecuteScalar(
                        "SELECT COUNT(*) FROM dbo.InvoiceItems WHERE ProductID = @Id",
                        new SqlParameter("@Id", productId)));
                    int linkedPurchases = DBConnection.ToInt(DBConnection.ExecuteScalar(
                        "SELECT COUNT(*) FROM dbo.PurchaseOrderItems WHERE ProductID = @Id",
                        new SqlParameter("@Id", productId)));

                    if (linkedSales > 0 || linkedPurchases > 0)
                    {
                        SecurityHelper.ShowMessage(lblMessage, "Cannot delete this product because it is referenced in existing bills or purchase orders.", false);
                        return;
                    }

                    using (SqlConnection con = DBConnection.GetConnection())
                    {
                        con.Open();
                        using (SqlTransaction tx = con.BeginTransaction())
                        {
                            try
                            {
                                using (SqlCommand c1 = new SqlCommand("DELETE FROM dbo.StockTransactions WHERE ProductID = @Id", con, tx))
                                {
                                    c1.Parameters.AddWithValue("@Id", productId);
                                    c1.ExecuteNonQuery();
                                }
                                using (SqlCommand c2 = new SqlCommand("DELETE FROM dbo.Products WHERE ProductID = @Id", con, tx))
                                {
                                    c2.Parameters.AddWithValue("@Id", productId);
                                    c2.ExecuteNonQuery();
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
                    pnlDetails.Visible = false;
                    SecurityHelper.ShowMessage(lblMessage, "Product deleted successfully.", true);
                    BindProducts();
                }
                catch (Exception ex)
                {
                    SecurityHelper.ShowMessage(lblMessage, SecurityHelper.FormatSafeError(ex, "Unable to delete product."), false);
                }
            }
        }

        protected void btnCloseDetails_Click(object sender, EventArgs e)
        {
            pnlDetails.Visible = false;
        }

        protected string GetStatusClass(int qty, int minStock)
        {
            if (qty <= 0) return "inv-badge inv-out-stock";
            if (qty <= minStock) return "inv-badge inv-low-stock";
            return "inv-badge inv-in-stock";
        }

        protected string GetStatusText(int qty, int minStock)
        {
            if (qty <= 0) return "Out of Stock";
            if (qty <= minStock) return "Low Stock";
            return "In Stock";
        }
    }
}
