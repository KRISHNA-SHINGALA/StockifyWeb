using System;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI;
using System.Web.UI.WebControls;
using StockifyWeb.DAL;

namespace StockifyWeb
{
    public partial class AddCustomer : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!SecurityHelper.RequireLogin(this)) return;

            if (!IsPostBack)
            {
                int custId = DBConnection.ToInt(Request.QueryString["id"]);
                if (custId > 0)
                {
                    LoadCustomer(custId);
                }
            }
        }

        private void LoadCustomer(int custId)
        {
            DataTable dt = DBConnection.ExecuteDataTable("SELECT * FROM dbo.Customers WHERE CustomerID = @Id", new SqlParameter("@Id", custId));
            if (dt.Rows.Count == 0)
            {
                SecurityHelper.ShowMessage(lblMessage, "Customer not found.", false);
                return;
            }

            DataRow r = dt.Rows[0];
            hfCustomerId.Value = custId.ToString();
            litPageTitle.Text = "Edit Customer #" + custId;
            txtFullName.Text = r["FullName"].ToString();
            ListItem typeItem = ddlCustomerType.Items.FindByValue(r["CustomerType"].ToString());
            if (typeItem != null) ddlCustomerType.SelectedValue = typeItem.Value;
            txtPhone.Text = r["Phone"].ToString();
            txtEmail.Text = r["Email"] == DBNull.Value ? "" : r["Email"].ToString();
            txtAddress.Text = r["Address"] == DBNull.Value ? "" : r["Address"].ToString();
            txtGSTIN.Text = r["GSTIN"] == DBNull.Value ? "" : r["GSTIN"].ToString();
            txtOpeningBalance.Text = Convert.ToDecimal(r["OpeningBalance"]).ToString("0.00");
        }

        protected void btnAddCustomer_Click(object sender, EventArgs e)
        {
            if (!Page.IsValid) return;

            int custId = DBConnection.ToInt(hfCustomerId.Value);
            string fullName = txtFullName.Text.Trim();
            string custType = ddlCustomerType.SelectedValue;
            string phone = txtPhone.Text.Trim();
            string email = txtEmail.Text.Trim();
            string address = txtAddress.Text.Trim();
            string gstin = txtGSTIN.Text.Trim();
            decimal openingBal = DBConnection.ToDecimal(txtOpeningBalance.Text);

            if (openingBal < 0)
            {
                SecurityHelper.ShowMessage(lblMessage, "Opening balance cannot be negative.", false);
                return;
            }

            try
            {
                int dupPhone = DBConnection.ToInt(DBConnection.ExecuteScalar(
                    "SELECT COUNT(*) FROM dbo.Customers WHERE Phone = @Phone AND CustomerID <> @Id",
                    new SqlParameter("@Phone", phone),
                    new SqlParameter("@Id", custId)));

                if (dupPhone > 0)
                {
                    SecurityHelper.ShowMessage(lblMessage, "A customer with this phone number already exists.", false);
                    return;
                }

                if (custId == 0)
                {
                    DBConnection.ExecuteNonQuery(
                        @"INSERT INTO dbo.Customers (FullName, CustomerType, Phone, Email, Address, GSTIN, OpeningBalance, CurrentBalance)
                          VALUES (@Name, @Type, @Phone, @Email, @Addr, @Gstin, @OpenBal, @OpenBal)",
                        new SqlParameter("@Name", fullName),
                        new SqlParameter("@Type", custType),
                        new SqlParameter("@Phone", phone),
                        new SqlParameter("@Email", string.IsNullOrEmpty(email) ? (object)DBNull.Value : email),
                        new SqlParameter("@Addr", address),
                        new SqlParameter("@Gstin", string.IsNullOrEmpty(gstin) ? (object)DBNull.Value : gstin),
                        new SqlParameter("@OpenBal", openingBal));

                    Response.Redirect("~/Screens/Customers.aspx?saved=1", false);
                    Context.ApplicationInstance.CompleteRequest();
                }
                else
                {
                    DBConnection.ExecuteNonQuery(
                        @"UPDATE dbo.Customers
                          SET FullName = @Name, CustomerType = @Type, Phone = @Phone, Email = @Email,
                              Address = @Addr, GSTIN = @Gstin, OpeningBalance = @OpenBal
                          WHERE CustomerID = @Id",
                        new SqlParameter("@Name", fullName),
                        new SqlParameter("@Type", custType),
                        new SqlParameter("@Phone", phone),
                        new SqlParameter("@Email", string.IsNullOrEmpty(email) ? (object)DBNull.Value : email),
                        new SqlParameter("@Addr", address),
                        new SqlParameter("@Gstin", string.IsNullOrEmpty(gstin) ? (object)DBNull.Value : gstin),
                        new SqlParameter("@OpenBal", openingBal),
                        new SqlParameter("@Id", custId));

                    Response.Redirect("~/Screens/Customers.aspx?updated=1", false);
                    Context.ApplicationInstance.CompleteRequest();
                }
            }
            catch (Exception ex)
            {
                SecurityHelper.ShowMessage(lblMessage, SecurityHelper.FormatSafeError(ex, "Unable to save customer."), false);
            }
        }
    }
}
