using System;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI;
using System.Web.UI.WebControls;
using StockifyWeb.DAL;

namespace StockifyWeb
{
    public partial class Suppliers : Page
    {
        protected int SelectedSupplierId
        {
            get { return ViewState["SelSupId"] != null ? (int)ViewState["SelSupId"] : 0; }
            set { ViewState["SelSupId"] = value; }
        }

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!SecurityHelper.RequireLogin(this)) return;

            if (!IsPostBack)
            {
                if (Request.QueryString["saved"] == "1")
                    SecurityHelper.ShowMessage(lblMessage, "Supplier added successfully.", true);
                else if (Request.QueryString["updated"] == "1")
                    SecurityHelper.ShowMessage(lblMessage, "Supplier updated successfully.", true);

                BindSuppliers();
            }
        }

        private void BindSuppliers()
        {
            int activeCount = DBConnection.ToInt(DBConnection.ExecuteScalar("SELECT COUNT(*) FROM dbo.Suppliers WHERE Status = 'Active'"));
            decimal totalOut = DBConnection.ToDecimal(DBConnection.ExecuteScalar("SELECT ISNULL(SUM(CurrentBalance), 0) FROM dbo.Suppliers"));
            litSubtitle.Text = activeCount + " active vendors · ₹" + totalOut.ToString("N2") + " outstanding";

            string search = txtSearch.Text.Trim();
            DataTable dt = DBConnection.ExecuteDataTable(
                @"SELECT s.SupplierID, s.SupplierName, s.ContactPerson, s.Phone, ISNULL(s.Address, '') AS Address,
                         s.CurrentBalance, s.Status,
                         ISNULL((SELECT SUM(po.TotalAmount) FROM dbo.PurchaseOrders po WHERE po.SupplierID = s.SupplierID AND po.Status <> 'Cancelled'), 0) AS TotalPurchased
                  FROM dbo.Suppliers s
                  WHERE (@Search = '' OR s.SupplierName LIKE '%' + @Search + '%' OR s.ContactPerson LIKE '%' + @Search + '%' OR s.Phone LIKE '%' + @Search + '%')
                  ORDER BY s.SupplierID DESC",
                new SqlParameter("@Search", search));

            rptSuppliers.DataSource = dt;
            rptSuppliers.DataBind();
            phNoSuppliers.Visible = dt.Rows.Count == 0;

            BindPurchaseHistory();
            BindOutstanding();
        }

        private void BindPurchaseHistory()
        {
            int supId = SelectedSupplierId;
            litHistoryTitle.Text = supId > 0 ? "Purchase history for selected supplier" : "Recent purchase orders";

            DataTable dtHist = DBConnection.ExecuteDataTable(
                @"SELECT TOP 6 po.PONumber, po.PurchaseDate, po.TotalAmount, po.Status, s.SupplierName,
                         ISNULL((SELECT SUM(poi.Quantity) FROM dbo.PurchaseOrderItems poi WHERE poi.POID = po.POID), 0) AS ItemQty
                  FROM dbo.PurchaseOrders po
                  INNER JOIN dbo.Suppliers s ON po.SupplierID = s.SupplierID
                  WHERE (@SupId = 0 OR po.SupplierID = @SupId)
                  ORDER BY po.POID DESC",
                new SqlParameter("@SupId", supId));

            rptPurchaseHistory.DataSource = dtHist;
            rptPurchaseHistory.DataBind();
            phNoHistory.Visible = dtHist.Rows.Count == 0;
        }

        private void BindOutstanding()
        {
            DataTable dtOut = DBConnection.ExecuteDataTable(
                "SELECT SupplierID, SupplierName, CurrentBalance FROM dbo.Suppliers WHERE CurrentBalance > 0 ORDER BY CurrentBalance DESC");
            rptOutstanding.DataSource = dtOut;
            rptOutstanding.DataBind();
            phNoOut.Visible = dtOut.Rows.Count == 0;

            ddlSettleSupplier.DataSource = dtOut;
            ddlSettleSupplier.DataTextField = "SupplierName";
            ddlSettleSupplier.DataValueField = "SupplierID";
            ddlSettleSupplier.DataBind();
            ddlSettleSupplier.Items.Insert(0, new ListItem("Select Supplier to Settle...", ""));
        }

        protected void btnSearch_Click(object sender, EventArgs e)
        {
            SelectedSupplierId = 0;
            BindSuppliers();
        }

        protected void rptSuppliers_ItemCommand(object source, RepeaterCommandEventArgs e)
        {
            int supId = DBConnection.ToInt(e.CommandArgument);
            if (supId <= 0) return;

            if (e.CommandName == "SelectSupplier")
            {
                SelectedSupplierId = supId;
                BindSuppliers();
            }
            else if (e.CommandName == "DeleteSupplier")
            {
                try
                {
                    int usedPo = DBConnection.ToInt(DBConnection.ExecuteScalar(
                        "SELECT COUNT(*) FROM dbo.PurchaseOrders WHERE SupplierID = @Id", new SqlParameter("@Id", supId)));
                    int usedProd = DBConnection.ToInt(DBConnection.ExecuteScalar(
                        "SELECT COUNT(*) FROM dbo.Products WHERE SupplierID = @Id", new SqlParameter("@Id", supId)));

                    if (usedPo > 0 || usedProd > 0)
                    {
                        SecurityHelper.ShowMessage(lblMessage, "Cannot delete this supplier because they are linked to products or purchase orders.", false);
                        return;
                    }

                    DBConnection.ExecuteNonQuery("DELETE FROM dbo.Suppliers WHERE SupplierID = @Id", new SqlParameter("@Id", supId));
                    if (SelectedSupplierId == supId) SelectedSupplierId = 0;
                    SecurityHelper.ShowMessage(lblMessage, "Supplier deleted successfully.", true);
                    BindSuppliers();
                }
                catch (Exception ex)
                {
                    SecurityHelper.ShowMessage(lblMessage, SecurityHelper.FormatSafeError(ex, "Unable to delete supplier."), false);
                }
            }
        }

        protected void btnSettlePayment_Click(object sender, EventArgs e)
        {
            int supId = DBConnection.ToInt(ddlSettleSupplier.SelectedValue);
            decimal amount = DBConnection.ToDecimal(txtSettleAmount.Text);

            if (supId <= 0 || amount <= 0)
            {
                SecurityHelper.ShowMessage(lblMessage, "Select a supplier and enter a valid positive settlement amount.", false);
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
                            decimal bal = 0m;
                            using (SqlCommand chk = new SqlCommand("SELECT CurrentBalance FROM dbo.Suppliers WITH (UPDLOCK) WHERE SupplierID = @Id", con, tx))
                            {
                                chk.Parameters.AddWithValue("@Id", supId);
                                bal = DBConnection.ToDecimal(chk.ExecuteScalar());
                            }

                            if (amount > bal)
                                throw new InvalidOperationException("Settlement amount cannot exceed supplier balance (₹" + bal.ToString("N2") + ").");

                            using (SqlCommand upd = new SqlCommand("UPDATE dbo.Suppliers SET CurrentBalance = CurrentBalance - @Amt WHERE SupplierID = @Id", con, tx))
                            {
                                upd.Parameters.AddWithValue("@Amt", amount);
                                upd.Parameters.AddWithValue("@Id", supId);
                                upd.ExecuteNonQuery();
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

                txtSettleAmount.Text = "";
                SecurityHelper.ShowMessage(lblMessage, "Settled ₹" + amount.ToString("N2") + " with supplier.", true);
                BindSuppliers();
            }
            catch (InvalidOperationException ex)
            {
                SecurityHelper.ShowMessage(lblMessage, ex.Message, false);
            }
            catch (Exception ex)
            {
                SecurityHelper.ShowMessage(lblMessage, SecurityHelper.FormatSafeError(ex, "Unable to settle supplier payment."), false);
            }
        }
    }
}
