using System;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI;
using System.Web.UI.WebControls;
using StockifyWeb.DAL;

namespace StockifyWeb
{
    public partial class Categories : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!SecurityHelper.RequireLogin(this)) return;

            if (!IsPostBack)
            {
                BindCategories();
            }
        }

        private void BindCategories()
        {
            string search = txtSearch.Text.Trim();
            DataTable dt = DBConnection.ExecuteDataTable(
                @"SELECT c.CategoryID, c.CategoryName, ISNULL(c.Description, '') AS Description,
                         (SELECT COUNT(*) FROM dbo.Products p WHERE p.CategoryID = c.CategoryID) AS ProductCount
                  FROM dbo.Categories c
                  WHERE (@Search = '' OR c.CategoryName LIKE '%' + @Search + '%' OR c.Description LIKE '%' + @Search + '%')
                  ORDER BY c.CategoryName ASC",
                new SqlParameter("@Search", search));

            rptCategories.DataSource = dt;
            rptCategories.DataBind();
            phNoCategories.Visible = dt.Rows.Count == 0;
        }

        protected void btnSearch_Click(object sender, EventArgs e)
        {
            BindCategories();
        }

        protected void btnSave_Click(object sender, EventArgs e)
        {
            if (!Page.IsValid) return;

            int catId = DBConnection.ToInt(hfCategoryId.Value);
            string name = txtCategoryName.Text.Trim();
            string desc = txtDescription.Text.Trim();

            try
            {
                int dup = DBConnection.ToInt(DBConnection.ExecuteScalar(
                    "SELECT COUNT(*) FROM dbo.Categories WHERE LOWER(CategoryName) = LOWER(@Name) AND CategoryID <> @Id",
                    new SqlParameter("@Name", name),
                    new SqlParameter("@Id", catId)));

                if (dup > 0)
                {
                    SecurityHelper.ShowMessage(lblMessage, "A category with this name already exists.", false);
                    return;
                }

                if (catId == 0)
                {
                    DBConnection.ExecuteNonQuery(
                        "INSERT INTO dbo.Categories (CategoryName, Description) VALUES (@Name, @Desc)",
                        new SqlParameter("@Name", name),
                        new SqlParameter("@Desc", string.IsNullOrEmpty(desc) ? (object)DBNull.Value : desc));
                    SecurityHelper.ShowMessage(lblMessage, "Category added successfully.", true);
                }
                else
                {
                    using (SqlConnection con = DBConnection.GetConnection())
                    {
                        con.Open();
                        using (SqlTransaction tx = con.BeginTransaction())
                        {
                            try
                            {
                                using (SqlCommand cmd = new SqlCommand(
                                    "UPDATE dbo.Categories SET CategoryName = @Name, Description = @Desc WHERE CategoryID = @Id", con, tx))
                                {
                                    cmd.Parameters.AddWithValue("@Name", name);
                                    cmd.Parameters.AddWithValue("@Desc", string.IsNullOrEmpty(desc) ? (object)DBNull.Value : desc);
                                    cmd.Parameters.AddWithValue("@Id", catId);
                                    cmd.ExecuteNonQuery();
                                }
                                using (SqlCommand cmdP = new SqlCommand(
                                    "UPDATE dbo.Products SET Category = @Name WHERE CategoryID = @Id", con, tx))
                                {
                                    cmdP.Parameters.AddWithValue("@Name", name);
                                    cmdP.Parameters.AddWithValue("@Id", catId);
                                    cmdP.ExecuteNonQuery();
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
                    SecurityHelper.ShowMessage(lblMessage, "Category updated successfully.", true);
                }

                ResetForm();
                BindCategories();
            }
            catch (Exception ex)
            {
                SecurityHelper.ShowMessage(lblMessage, SecurityHelper.FormatSafeError(ex, "Unable to save category."), false);
            }
        }

        protected void rptCategories_ItemCommand(object source, RepeaterCommandEventArgs e)
        {
            int catId = DBConnection.ToInt(e.CommandArgument);
            if (catId <= 0) return;

            if (e.CommandName == "EditCat")
            {
                DataTable dt = DBConnection.ExecuteDataTable(
                    "SELECT CategoryID, CategoryName, ISNULL(Description, '') AS Description FROM dbo.Categories WHERE CategoryID = @Id",
                    new SqlParameter("@Id", catId));
                if (dt.Rows.Count > 0)
                {
                    hfCategoryId.Value = catId.ToString();
                    txtCategoryName.Text = dt.Rows[0]["CategoryName"].ToString();
                    txtDescription.Text = dt.Rows[0]["Description"].ToString();
                    litFormTitle.Text = "Edit Category";
                }
            }
            else if (e.CommandName == "DeleteCat")
            {
                try
                {
                    int inUse = DBConnection.ToInt(DBConnection.ExecuteScalar(
                        "SELECT COUNT(*) FROM dbo.Products WHERE CategoryID = @Id",
                        new SqlParameter("@Id", catId)));

                    if (inUse > 0)
                    {
                        SecurityHelper.ShowMessage(lblMessage, "Cannot delete this category because " + inUse + " product(s) are using it.", false);
                        return;
                    }

                    DBConnection.ExecuteNonQuery("DELETE FROM dbo.Categories WHERE CategoryID = @Id", new SqlParameter("@Id", catId));
                    SecurityHelper.ShowMessage(lblMessage, "Category deleted successfully.", true);
                    if (DBConnection.ToInt(hfCategoryId.Value) == catId) ResetForm();
                    BindCategories();
                }
                catch (Exception ex)
                {
                    SecurityHelper.ShowMessage(lblMessage, SecurityHelper.FormatSafeError(ex, "Unable to delete category."), false);
                }
            }
        }

        protected void btnCancelEdit_Click(object sender, EventArgs e)
        {
            ResetForm();
        }

        private void ResetForm()
        {
            hfCategoryId.Value = "0";
            txtCategoryName.Text = "";
            txtDescription.Text = "";
            litFormTitle.Text = "Add Category";
        }
    }
}
