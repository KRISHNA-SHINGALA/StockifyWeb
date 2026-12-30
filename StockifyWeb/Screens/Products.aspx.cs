using System;
using System.Data;
using System.Data.SqlClient;
using System.IO;
using System.Web.UI;
using System.Web.UI.WebControls;
using StockifyWeb.DAL;

namespace StockifyWeb
{
    public partial class Products : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!SecurityHelper.RequireLogin(this)) return;

            if (!IsPostBack)
            {
                BindDropdowns();
                BindRecentProducts();

                int productId = DBConnection.ToInt(Request.QueryString["id"]);
                if (productId > 0)
                {
                    LoadProductForEdit(productId);
                }
            }
        }

        private void BindDropdowns()
        {
            DataTable dtCats = DBConnection.ExecuteDataTable("SELECT CategoryID, CategoryName FROM dbo.Categories ORDER BY CategoryName ASC");
            ddlCategory.DataSource = dtCats;
            ddlCategory.DataTextField = "CategoryName";
            ddlCategory.DataValueField = "CategoryID";
            ddlCategory.DataBind();
            ddlCategory.Items.Insert(0, new ListItem("Select Category...", ""));

            DataTable dtSup = DBConnection.ExecuteDataTable("SELECT SupplierID, SupplierName FROM dbo.Suppliers WHERE Status = 'Active' ORDER BY SupplierName ASC");
            ddlSupplier.DataSource = dtSup;
            ddlSupplier.DataTextField = "SupplierName";
            ddlSupplier.DataValueField = "SupplierID";
            ddlSupplier.DataBind();
            ddlSupplier.Items.Insert(0, new ListItem("-- Optional Supplier --", ""));
        }

        private void BindRecentProducts()
        {
            DataTable dt = DBConnection.ExecuteDataTable(
                @"SELECT TOP 6 ProductID, ProductName, BrandName, GSTSlab, SellingPrice, StockQuantity
                  FROM dbo.Products
                  ORDER BY ProductID DESC");
            rptRecentProducts.DataSource = dt;
            rptRecentProducts.DataBind();
            phNoRecent.Visible = dt.Rows.Count == 0;
        }

        private void LoadProductForEdit(int productId)
        {
            DataTable dt = DBConnection.ExecuteDataTable(
                "SELECT * FROM dbo.Products WHERE ProductID = @Id",
                new SqlParameter("@Id", productId));

            if (dt.Rows.Count == 0)
            {
                SecurityHelper.ShowMessage(lblMessage, "Requested product was not found.", false);
                return;
            }

            DataRow r = dt.Rows[0];
            hfProductId.Value = productId.ToString();
            litFormTitle.Text = "Edit Product #" + productId;
            txtProductName.Text = r["ProductName"].ToString();
            txtBrandName.Text = r["BrandName"].ToString();

            ListItem catItem = ddlCategory.Items.FindByValue(r["CategoryID"].ToString());
            if (catItem != null) ddlCategory.SelectedValue = catItem.Value;

            if (r["SupplierID"] != DBNull.Value)
            {
                ListItem supItem = ddlSupplier.Items.FindByValue(r["SupplierID"].ToString());
                if (supItem != null) ddlSupplier.SelectedValue = supItem.Value;
            }

            txtBarcode.Text = r["BarcodeSKU"].ToString();
            txtPurchasePrice.Text = Convert.ToDecimal(r["PurchasePrice"]).ToString("0.##");
            txtSellingPrice.Text = Convert.ToDecimal(r["SellingPrice"]).ToString("0.##");
            txtOpeningQuantity.Text = r["StockQuantity"].ToString();
            txtMinStock.Text = r["MinimumStock"].ToString();
            txtUnit.Text = r["Unit"].ToString();

            string gstVal = Convert.ToDecimal(r["GSTSlab"]).ToString("0");
            if (ddlGstSlab.Items.FindByValue(gstVal) != null)
                ddlGstSlab.SelectedValue = gstVal;

            txtDescription.Text = r["Description"] == DBNull.Value ? "" : r["Description"].ToString();
        }

        protected void btnSaveProduct_Click(object sender, EventArgs e)
        {
            if (!Page.IsValid) return;

            int productId = DBConnection.ToInt(hfProductId.Value);
            string name = txtProductName.Text.Trim();
            string brand = txtBrandName.Text.Trim();
            int categoryId = DBConnection.ToInt(ddlCategory.SelectedValue);
            string categoryName = ddlCategory.SelectedItem != null ? ddlCategory.SelectedItem.Text : "";
            string barcode = txtBarcode.Text.Trim();
            int? supplierId = string.IsNullOrEmpty(ddlSupplier.SelectedValue) ? (int?)null : DBConnection.ToInt(ddlSupplier.SelectedValue);
            string unit = string.IsNullOrWhiteSpace(txtUnit.Text) ? "pcs" : txtUnit.Text.Trim();
            int minStock = DBConnection.ToInt(txtMinStock.Text, 10);
            decimal purchasePrice = DBConnection.ToDecimal(txtPurchasePrice.Text);
            decimal sellingPrice = DBConnection.ToDecimal(txtSellingPrice.Text);
            int quantity = DBConnection.ToInt(txtOpeningQuantity.Text);
            decimal gstSlab = DBConnection.ToDecimal(ddlGstSlab.SelectedValue);
            string desc = txtDescription.Text.Trim();

            if (categoryId <= 0 || purchasePrice <= 0 || sellingPrice <= 0 || quantity < 0 || minStock < 0)
            {
                SecurityHelper.ShowMessage(lblMessage, "Please provide valid category, positive prices, and non-negative stock.", false);
                return;
            }

            try
            {
                int dupCode = DBConnection.ToInt(DBConnection.ExecuteScalar(
                    "SELECT COUNT(*) FROM dbo.Products WHERE LOWER(BarcodeSKU) = LOWER(@Code) AND ProductID <> @Id",
                    new SqlParameter("@Code", barcode),
                    new SqlParameter("@Id", productId)));

                if (dupCode > 0)
                {
                    SecurityHelper.ShowMessage(lblMessage, "A product with this Barcode / Product Code already exists.", false);
                    return;
                }

                string imageUrl = null;
                if (fuProductImage.HasFile)
                {
                    string ext = Path.GetExtension(fuProductImage.FileName).ToLowerInvariant();
                    if (ext != ".jpg" && ext != ".jpeg" && ext != ".png")
                    {
                        SecurityHelper.ShowMessage(lblMessage, "Only PNG and JPG images are supported.", false);
                        return;
                    }
                    if (fuProductImage.PostedFile.ContentLength > 5 * 1024 * 1024)
                    {
                        SecurityHelper.ShowMessage(lblMessage, "Product image must be under 5 MB.", false);
                        return;
                    }
                    string uploadDir = Server.MapPath("~/Images/Products/");
                    if (!Directory.Exists(uploadDir)) Directory.CreateDirectory(uploadDir);
                    string fileName = Guid.NewGuid().ToString("N") + ext;
                    fuProductImage.SaveAs(Path.Combine(uploadDir, fileName));
                    imageUrl = "~/Images/Products/" + fileName;
                }

                using (SqlConnection con = DBConnection.GetConnection())
                {
                    con.Open();
                    using (SqlTransaction tx = con.BeginTransaction())
                    {
                        try
                        {
                            if (productId == 0)
                            {
                                string sqlInsert = @"
                                    INSERT INTO dbo.Products
                                    (ProductName, BrandName, CategoryID, Category, BarcodeSKU, SupplierID, PurchasePrice, SellingPrice,
                                     StockQuantity, MinimumStock, Unit, GSTSlab, Description, ImageUrl, Status)
                                    VALUES
                                    (@Name, @Brand, @CatId, @CatName, @Barcode, @SupId, @PurPrice, @SellPrice,
                                     @Qty, @MinStock, @Unit, @Gst, @Desc, @Img, 'Active');
                                    SELECT SCOPE_IDENTITY();";

                                int newId;
                                using (SqlCommand cmd = new SqlCommand(sqlInsert, con, tx))
                                {
                                    cmd.Parameters.AddWithValue("@Name", name);
                                    cmd.Parameters.AddWithValue("@Brand", brand);
                                    cmd.Parameters.AddWithValue("@CatId", categoryId);
                                    cmd.Parameters.AddWithValue("@CatName", categoryName);
                                    cmd.Parameters.AddWithValue("@Barcode", barcode);
                                    cmd.Parameters.AddWithValue("@SupId", supplierId.HasValue ? (object)supplierId.Value : DBNull.Value);
                                    cmd.Parameters.AddWithValue("@PurPrice", purchasePrice);
                                    cmd.Parameters.AddWithValue("@SellPrice", sellingPrice);
                                    cmd.Parameters.AddWithValue("@Qty", quantity);
                                    cmd.Parameters.AddWithValue("@MinStock", minStock);
                                    cmd.Parameters.AddWithValue("@Unit", unit);
                                    cmd.Parameters.AddWithValue("@Gst", gstSlab);
                                    cmd.Parameters.AddWithValue("@Desc", string.IsNullOrEmpty(desc) ? (object)DBNull.Value : desc);
                                    cmd.Parameters.AddWithValue("@Img", string.IsNullOrEmpty(imageUrl) ? (object)DBNull.Value : imageUrl);
                                    newId = Convert.ToInt32(cmd.ExecuteScalar());
                                }

                                if (quantity > 0)
                                {
                                    using (SqlCommand cmdTx = new SqlCommand(
                                        @"INSERT INTO dbo.StockTransactions (ProductID, TransactionType, Quantity, ReferenceID, ReferenceType, Remarks)
                                          VALUES (@Pid, 'StockIn', @Qty, @Pid, 'OpeningStock', 'Initial opening stock on product creation')", con, tx))
                                    {
                                        cmdTx.Parameters.AddWithValue("@Pid", newId);
                                        cmdTx.Parameters.AddWithValue("@Qty", quantity);
                                        cmdTx.ExecuteNonQuery();
                                    }
                                }

                                tx.Commit();
                                SecurityHelper.ShowMessage(lblMessage, "Product '" + name + "' saved successfully.", true);
                            }
                            else
                            {
                                int oldQty = 0;
                                using (SqlCommand cmdOld = new SqlCommand("SELECT StockQuantity FROM dbo.Products WHERE ProductID = @Id", con, tx))
                                {
                                    cmdOld.Parameters.AddWithValue("@Id", productId);
                                    oldQty = DBConnection.ToInt(cmdOld.ExecuteScalar());
                                }

                                string sqlUpdate = @"
                                    UPDATE dbo.Products
                                    SET ProductName = @Name, BrandName = @Brand, CategoryID = @CatId, Category = @CatName,
                                        BarcodeSKU = @Barcode, SupplierID = @SupId, PurchasePrice = @PurPrice, SellingPrice = @SellPrice,
                                        StockQuantity = @Qty, MinimumStock = @MinStock, Unit = @Unit, GSTSlab = @Gst,
                                        Description = @Desc, ImageUrl = COALESCE(@Img, ImageUrl), UpdatedDate = GETDATE()
                                    WHERE ProductID = @Id";

                                using (SqlCommand cmd = new SqlCommand(sqlUpdate, con, tx))
                                {
                                    cmd.Parameters.AddWithValue("@Name", name);
                                    cmd.Parameters.AddWithValue("@Brand", brand);
                                    cmd.Parameters.AddWithValue("@CatId", categoryId);
                                    cmd.Parameters.AddWithValue("@CatName", categoryName);
                                    cmd.Parameters.AddWithValue("@Barcode", barcode);
                                    cmd.Parameters.AddWithValue("@SupId", supplierId.HasValue ? (object)supplierId.Value : DBNull.Value);
                                    cmd.Parameters.AddWithValue("@PurPrice", purchasePrice);
                                    cmd.Parameters.AddWithValue("@SellPrice", sellingPrice);
                                    cmd.Parameters.AddWithValue("@Qty", quantity);
                                    cmd.Parameters.AddWithValue("@MinStock", minStock);
                                    cmd.Parameters.AddWithValue("@Unit", unit);
                                    cmd.Parameters.AddWithValue("@Gst", gstSlab);
                                    cmd.Parameters.AddWithValue("@Desc", string.IsNullOrEmpty(desc) ? (object)DBNull.Value : desc);
                                    cmd.Parameters.AddWithValue("@Img", string.IsNullOrEmpty(imageUrl) ? (object)DBNull.Value : imageUrl);
                                    cmd.Parameters.AddWithValue("@Id", productId);
                                    cmd.ExecuteNonQuery();
                                }

                                int diff = quantity - oldQty;
                                if (diff != 0)
                                {
                                    using (SqlCommand cmdTx = new SqlCommand(
                                        @"INSERT INTO dbo.StockTransactions (ProductID, TransactionType, Quantity, ReferenceID, ReferenceType, Remarks)
                                          VALUES (@Pid, 'Adjustment', @Diff, @Pid, 'ProductEdit', 'Stock updated from Product Management')", con, tx))
                                    {
                                        cmdTx.Parameters.AddWithValue("@Pid", productId);
                                        cmdTx.Parameters.AddWithValue("@Diff", diff);
                                        cmdTx.ExecuteNonQuery();
                                    }
                                }

                                tx.Commit();
                                SecurityHelper.ShowMessage(lblMessage, "Product '" + name + "' updated successfully.", true);
                            }
                        }
                        catch
                        {
                            tx.Rollback();
                            throw;
                        }
                    }
                }

                ClearForm();
                BindRecentProducts();
            }
            catch (Exception ex)
            {
                SecurityHelper.ShowMessage(lblMessage, SecurityHelper.FormatSafeError(ex, "Unable to save product."), false);
            }
        }

        protected void btnNewProduct_Click(object sender, EventArgs e)
        {
            ClearForm();
        }

        private void ClearForm()
        {
            hfProductId.Value = "0";
            litFormTitle.Text = "Product details";
            txtProductName.Text = "";
            txtBrandName.Text = "";
            ddlCategory.SelectedIndex = 0;
            ddlSupplier.SelectedIndex = 0;
            txtBarcode.Text = "";
            txtPurchasePrice.Text = "";
            txtSellingPrice.Text = "";
            txtOpeningQuantity.Text = "0";
            txtMinStock.Text = "10";
            txtUnit.Text = "pcs";
            ddlGstSlab.SelectedIndex = 0;
            txtDescription.Text = "";
        }
    }
}
