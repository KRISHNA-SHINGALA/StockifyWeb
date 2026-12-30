using System;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI;
using System.Web.UI.WebControls;
using StockifyWeb.DAL;

namespace StockifyWeb
{
    public partial class Payments : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!SecurityHelper.RequireLogin(this)) return;

            if (!IsPostBack)
            {
                BindAll();
                int reqInvId = DBConnection.ToInt(Request.QueryString["invoiceId"]);
                if (reqInvId > 0)
                {
                    SelectInvoiceInForm(reqInvId);
                }
            }
        }

        private void BindAll()
        {
            litTotalCollected.Text = DBConnection.ToDecimal(DBConnection.ExecuteScalar("SELECT ISNULL(SUM(Amount), 0) FROM dbo.Payments")).ToString("N2");
            litTotalDue.Text = DBConnection.ToDecimal(DBConnection.ExecuteScalar("SELECT ISNULL(SUM(DueAmount), 0) FROM dbo.Invoices WHERE DueAmount > 0")).ToString("N2");
            litPendingCount.Text = DBConnection.ToInt(DBConnection.ExecuteScalar("SELECT COUNT(*) FROM dbo.Invoices WHERE DueAmount > 0")).ToString();

            string search = txtSearch.Text.Trim();
            DataTable dtPending = DBConnection.ExecuteDataTable(
                @"SELECT i.InvoiceID, i.InvoiceNumber, c.FullName AS CustomerName, i.TotalPayable, i.PaidAmount, i.DueAmount
                  FROM dbo.Invoices i
                  INNER JOIN dbo.Customers c ON i.CustomerID = c.CustomerID
                  WHERE i.DueAmount > 0
                    AND (@Search = '' OR i.InvoiceNumber LIKE '%' + @Search + '%' OR c.FullName LIKE '%' + @Search + '%')
                  ORDER BY i.InvoiceDate DESC",
                new SqlParameter("@Search", search));

            rptPending.DataSource = dtPending;
            rptPending.DataBind();
            phNoPending.Visible = dtPending.Rows.Count == 0;

            DataTable dtDdl = DBConnection.ExecuteDataTable(
                @"SELECT i.InvoiceID, i.InvoiceNumber + ' - ' + c.FullName + ' (Due: Rs.' + CAST(i.DueAmount AS VARCHAR(20)) + ')' AS DisplayText
                  FROM dbo.Invoices i
                  INNER JOIN dbo.Customers c ON i.CustomerID = c.CustomerID
                  WHERE i.DueAmount > 0
                  ORDER BY i.InvoiceDate DESC");

            ddlPendingInvoice.DataSource = dtDdl;
            ddlPendingInvoice.DataTextField = "DisplayText";
            ddlPendingInvoice.DataValueField = "InvoiceID";
            ddlPendingInvoice.DataBind();
            ddlPendingInvoice.Items.Insert(0, new ListItem("Select Pending Bill...", ""));

            DataTable dtHistory = DBConnection.ExecuteDataTable(
                @"SELECT TOP 30 p.PaymentDate, p.Amount, p.PaymentMethod,
                         ISNULL(p.TransactionReference, '') AS TransactionReference,
                         ISNULL(p.Notes, '') AS Notes,
                         i.InvoiceID, i.InvoiceNumber, c.FullName AS CustomerName
                  FROM dbo.Payments p
                  INNER JOIN dbo.Invoices i ON p.InvoiceID = i.InvoiceID
                  INNER JOIN dbo.Customers c ON i.CustomerID = c.CustomerID
                  ORDER BY p.PaymentDate DESC, p.PaymentID DESC");

            rptHistory.DataSource = dtHistory;
            rptHistory.DataBind();
            phNoHistory.Visible = dtHistory.Rows.Count == 0;
        }

        private void SelectInvoiceInForm(int invoiceId)
        {
            ListItem item = ddlPendingInvoice.Items.FindByValue(invoiceId.ToString());
            if (item != null)
            {
                ddlPendingInvoice.SelectedValue = item.Value;
                LoadSelectedInvoiceDetails(invoiceId);
            }
        }

        private void LoadSelectedInvoiceDetails(int invoiceId)
        {
            if (invoiceId <= 0)
            {
                litSelTotal.Text = "0.00";
                litSelPaid.Text = "0.00";
                litSelDue.Text = "0.00";
                txtAmount.Text = "";
                return;
            }

            DataTable dt = DBConnection.ExecuteDataTable(
                "SELECT TotalPayable, PaidAmount, DueAmount FROM dbo.Invoices WHERE InvoiceID = @Id",
                new SqlParameter("@Id", invoiceId));
            if (dt.Rows.Count > 0)
            {
                DataRow r = dt.Rows[0];
                decimal due = Convert.ToDecimal(r["DueAmount"]);
                litSelTotal.Text = Convert.ToDecimal(r["TotalPayable"]).ToString("N2");
                litSelPaid.Text = Convert.ToDecimal(r["PaidAmount"]).ToString("N2");
                litSelDue.Text = due.ToString("N2");
                txtAmount.Text = due.ToString("0.00");
            }
        }

        protected void ddlPendingInvoice_SelectedIndexChanged(object sender, EventArgs e)
        {
            LoadSelectedInvoiceDetails(DBConnection.ToInt(ddlPendingInvoice.SelectedValue));
        }

        protected void rptPending_ItemCommand(object source, RepeaterCommandEventArgs e)
        {
            if (e.CommandName == "SelectInvoice")
            {
                SelectInvoiceInForm(DBConnection.ToInt(e.CommandArgument));
            }
        }

        protected void btnSearch_Click(object sender, EventArgs e)
        {
            BindAll();
        }

        protected void btnRecordPayment_Click(object sender, EventArgs e)
        {
            if (!Page.IsValid) return;

            int invoiceId = DBConnection.ToInt(ddlPendingInvoice.SelectedValue);
            decimal amount = DBConnection.ToDecimal(txtAmount.Text);
            string method = ddlMethod.SelectedValue;
            string reference = txtReference.Text.Trim();
            string notes = txtNotes.Text.Trim();

            if (invoiceId <= 0 || amount <= 0)
            {
                SecurityHelper.ShowMessage(lblMessage, "Select a pending invoice and enter a valid positive payment amount.", false);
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
                            decimal liveDue = 0m;
                            int customerId = 0;

                            using (SqlCommand chk = new SqlCommand("SELECT DueAmount, CustomerID FROM dbo.Invoices WITH (UPDLOCK) WHERE InvoiceID = @Id", con, tx))
                            {
                                chk.Parameters.AddWithValue("@Id", invoiceId);
                                using (SqlDataReader dr = chk.ExecuteReader())
                                {
                                    if (!dr.Read()) throw new InvalidOperationException("Invoice not found.");
                                    liveDue = Convert.ToDecimal(dr["DueAmount"]);
                                    customerId = Convert.ToInt32(dr["CustomerID"]);
                                }
                            }

                            if (liveDue <= 0)
                                throw new InvalidOperationException("This invoice is already fully paid.");
                            if (amount > liveDue)
                                throw new InvalidOperationException("Payment amount (₹" + amount.ToString("N2") + ") cannot exceed outstanding due (₹" + liveDue.ToString("N2") + ").");

                            using (SqlCommand cmdPay = new SqlCommand(
                                @"INSERT INTO dbo.Payments (InvoiceID, Amount, PaymentMethod, TransactionReference, Notes)
                                  VALUES (@InvId, @Amt, @Method, @Ref, @Notes)", con, tx))
                            {
                                cmdPay.Parameters.AddWithValue("@InvId", invoiceId);
                                cmdPay.Parameters.AddWithValue("@Amt", amount);
                                cmdPay.Parameters.AddWithValue("@Method", method);
                                cmdPay.Parameters.AddWithValue("@Ref", string.IsNullOrEmpty(reference) ? (object)DBNull.Value : reference);
                                cmdPay.Parameters.AddWithValue("@Notes", string.IsNullOrEmpty(notes) ? (object)DBNull.Value : notes);
                                cmdPay.ExecuteNonQuery();
                            }

                            decimal newDue = Math.Round(liveDue - amount, 2);
                            string newStatus = newDue <= 0 ? "Paid" : "Partial";

                            using (SqlCommand cmdInv = new SqlCommand(
                                @"UPDATE dbo.Invoices
                                  SET PaidAmount = PaidAmount + @Amt,
                                      DueAmount = @NewDue,
                                      PaymentStatus = @Status
                                  WHERE InvoiceID = @InvId", con, tx))
                            {
                                cmdInv.Parameters.AddWithValue("@Amt", amount);
                                cmdInv.Parameters.AddWithValue("@NewDue", newDue);
                                cmdInv.Parameters.AddWithValue("@Status", newStatus);
                                cmdInv.Parameters.AddWithValue("@InvId", invoiceId);
                                cmdInv.ExecuteNonQuery();
                            }

                            using (SqlCommand cmdCust = new SqlCommand(
                                @"UPDATE dbo.Customers
                                  SET CurrentBalance = CASE WHEN CurrentBalance >= @Amt THEN CurrentBalance - @Amt ELSE 0 END
                                  WHERE CustomerID = @CustId", con, tx))
                            {
                                cmdCust.Parameters.AddWithValue("@Amt", amount);
                                cmdCust.Parameters.AddWithValue("@CustId", customerId);
                                cmdCust.ExecuteNonQuery();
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

                txtReference.Text = "";
                txtNotes.Text = "";
                SecurityHelper.ShowMessage(lblMessage, "Payment of ₹" + amount.ToString("N2") + " recorded successfully!", true);
                BindAll();
                LoadSelectedInvoiceDetails(0);
            }
            catch (InvalidOperationException ex)
            {
                SecurityHelper.ShowMessage(lblMessage, ex.Message, false);
            }
            catch (Exception ex)
            {
                SecurityHelper.ShowMessage(lblMessage, SecurityHelper.FormatSafeError(ex, "Unable to record payment."), false);
            }
        }
    }
}
