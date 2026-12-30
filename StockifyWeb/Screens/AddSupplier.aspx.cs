using System;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI;
using System.Web.UI.WebControls;
using StockifyWeb.DAL;

namespace StockifyWeb
{
    public partial class AddSupplier : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!SecurityHelper.RequireLogin(this)) return;

            if (!IsPostBack)
            {
                int supId = DBConnection.ToInt(Request.QueryString["id"]);
                if (supId > 0)
                {
                    LoadSupplier(supId);
                }
            }
        }

        private void LoadSupplier(int supId)
        {
            DataTable dt = DBConnection.ExecuteDataTable("SELECT * FROM dbo.Suppliers WHERE SupplierID = @Id", new SqlParameter("@Id", supId));
            if (dt.Rows.Count == 0)
            {
                SecurityHelper.ShowMessage(lblMessage, "Supplier not found.", false);
                return;
            }

            DataRow r = dt.Rows[0];
            hfSupplierId.Value = supId.ToString();
            litPageTitle.Text = "Edit Supplier #" + supId;
            txtSupplierName.Text = r["SupplierName"].ToString();
            txtContactPerson.Text = r["ContactPerson"].ToString();
            txtPhone.Text = r["Phone"].ToString();
            txtEmail.Text = r["Email"] == DBNull.Value ? "" : r["Email"].ToString();
            txtAddress.Text = r["Address"] == DBNull.Value ? "" : r["Address"].ToString();
            txtGSTIN.Text = r["GSTIN"] == DBNull.Value ? "" : r["GSTIN"].ToString();
            txtOpeningBalance.Text = Convert.ToDecimal(r["OpeningBalance"]).ToString("0.00");

            ListItem stItem = ddlStatus.Items.FindByValue(r["Status"].ToString());
            if (stItem != null) ddlStatus.SelectedValue = stItem.Value;
        }

        protected void btnSaveSupplier_Click(object sender, EventArgs e)
        {
            if (!Page.IsValid) return;

            int supId = DBConnection.ToInt(hfSupplierId.Value);
            string supName = txtSupplierName.Text.Trim();
            string contact = txtContactPerson.Text.Trim();
            string phone = txtPhone.Text.Trim();
            string email = txtEmail.Text.Trim();
            string address = txtAddress.Text.Trim();
            string gstin = txtGSTIN.Text.Trim();
            decimal openBal = DBConnection.ToDecimal(txtOpeningBalance.Text);
            string status = ddlStatus.SelectedValue;

            if (openBal < 0)
            {
                SecurityHelper.ShowMessage(lblMessage, "Opening balance cannot be negative.", false);
                return;
            }

            try
            {
                int dupPhone = DBConnection.ToInt(DBConnection.ExecuteScalar(
                    "SELECT COUNT(*) FROM dbo.Suppliers WHERE Phone = @Phone AND SupplierID <> @Id",
                    new SqlParameter("@Phone", phone),
                    new SqlParameter("@Id", supId)));

                if (dupPhone > 0)
                {
                    SecurityHelper.ShowMessage(lblMessage, "A supplier with this phone number already exists.", false);
                    return;
                }

                if (supId == 0)
                {
                    DBConnection.ExecuteNonQuery(
                        @"INSERT INTO dbo.Suppliers (SupplierName, ContactPerson, Phone, Email, Address, GSTIN, OpeningBalance, CurrentBalance, Status)
                          VALUES (@Name, @Contact, @Phone, @Email, @Addr, @Gstin, @OpenBal, @OpenBal, @Status)",
                        new SqlParameter("@Name", supName),
                        new SqlParameter("@Contact", contact),
                        new SqlParameter("@Phone", phone),
                        new SqlParameter("@Email", string.IsNullOrEmpty(email) ? (object)DBNull.Value : email),
                        new SqlParameter("@Addr", string.IsNullOrEmpty(address) ? (object)DBNull.Value : address),
                        new SqlParameter("@Gstin", string.IsNullOrEmpty(gstin) ? (object)DBNull.Value : gstin),
                        new SqlParameter("@OpenBal", openBal),
                        new SqlParameter("@Status", status));

                    Response.Redirect("~/Screens/Suppliers.aspx?saved=1", false);
                    Context.ApplicationInstance.CompleteRequest();
                }
                else
                {
                    DBConnection.ExecuteNonQuery(
                        @"UPDATE dbo.Suppliers
                          SET SupplierName = @Name, ContactPerson = @Contact, Phone = @Phone, Email = @Email,
                              Address = @Addr, GSTIN = @Gstin, OpeningBalance = @OpenBal, Status = @Status
                          WHERE SupplierID = @Id",
                        new SqlParameter("@Name", supName),
                        new SqlParameter("@Contact", contact),
                        new SqlParameter("@Phone", phone),
                        new SqlParameter("@Email", string.IsNullOrEmpty(email) ? (object)DBNull.Value : email),
                        new SqlParameter("@Addr", string.IsNullOrEmpty(address) ? (object)DBNull.Value : address),
                        new SqlParameter("@Gstin", string.IsNullOrEmpty(gstin) ? (object)DBNull.Value : gstin),
                        new SqlParameter("@OpenBal", openBal),
                        new SqlParameter("@Status", status),
                        new SqlParameter("@Id", supId));

                    Response.Redirect("~/Screens/Suppliers.aspx?updated=1", false);
                    Context.ApplicationInstance.CompleteRequest();
                }
            }
            catch (Exception ex)
            {
                SecurityHelper.ShowMessage(lblMessage, SecurityHelper.FormatSafeError(ex, "Unable to save supplier."), false);
            }
        }
    }
}
