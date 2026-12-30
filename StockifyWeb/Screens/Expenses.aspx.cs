using System;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI;
using System.Web.UI.WebControls;
using StockifyWeb.DAL;

namespace StockifyWeb
{
    public partial class Expenses : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!SecurityHelper.RequireLogin(this, "Admin")) return;

            if (!IsPostBack)
            {
                txtDate.Text = DateTime.Today.ToString("yyyy-MM-dd");
                BindExpenses();
            }
        }

        private void BindExpenses()
        {
            decimal total = DBConnection.ToDecimal(DBConnection.ExecuteScalar("SELECT ISNULL(SUM(Amount), 0) FROM dbo.Expenses"));
            int count = DBConnection.ToInt(DBConnection.ExecuteScalar("SELECT COUNT(*) FROM dbo.Expenses"));
            litSubtitle.Text = "₹" + total.ToString("N2") + " recorded across " + count + " entries";

            litSalaries.Text = DBConnection.ToDecimal(DBConnection.ExecuteScalar("SELECT ISNULL(SUM(Amount), 0) FROM dbo.Expenses WHERE Category = 'Salaries'")).ToString("N2");
            litRent.Text = DBConnection.ToDecimal(DBConnection.ExecuteScalar("SELECT ISNULL(SUM(Amount), 0) FROM dbo.Expenses WHERE Category = 'Rent'")).ToString("N2");
            litElectricity.Text = DBConnection.ToDecimal(DBConnection.ExecuteScalar("SELECT ISNULL(SUM(Amount), 0) FROM dbo.Expenses WHERE Category = 'Electricity'")).ToString("N2");

            DataTable dt = DBConnection.ExecuteDataTable("SELECT * FROM dbo.Expenses ORDER BY ExpenseDate DESC, ExpenseID DESC");
            rptExpenses.DataSource = dt;
            rptExpenses.DataBind();
            phNoExpenses.Visible = dt.Rows.Count == 0;
        }

        protected void btnSaveExpense_Click(object sender, EventArgs e)
        {
            if (!Page.IsValid) return;

            string cat = ddlCategory.SelectedValue;
            string note = txtNote.Text.Trim();
            decimal amount = DBConnection.ToDecimal(txtAmount.Text);
            string mode = ddlPaymentMode.SelectedValue;
            DateTime expDate;
            if (!DateTime.TryParse(txtDate.Text, out expDate))
                expDate = DateTime.Today;

            if (amount <= 0)
            {
                SecurityHelper.ShowMessage(lblMessage, "Amount must be greater than zero.", false);
                return;
            }

            try
            {
                int nextNum = DBConnection.ToInt(DBConnection.ExecuteScalar(
                    "SELECT ISNULL(MAX(TRY_CAST(SUBSTRING(ReferenceNo, 5, 20) AS INT)), 900) + 1 FROM dbo.Expenses WHERE ReferenceNo LIKE 'EXP-%'"), 901);
                string refNo = "EXP-" + nextNum;

                DBConnection.ExecuteNonQuery(
                    @"INSERT INTO dbo.Expenses (ReferenceNo, Category, Note, Amount, ExpenseDate, PaymentMode)
                      VALUES (@Ref, @Cat, @Note, @Amt, @Date, @Mode)",
                    new SqlParameter("@Ref", refNo),
                    new SqlParameter("@Cat", cat),
                    new SqlParameter("@Note", note),
                    new SqlParameter("@Amt", amount),
                    new SqlParameter("@Date", expDate.Date),
                    new SqlParameter("@Mode", mode));

                txtNote.Text = "";
                txtAmount.Text = "";
                SecurityHelper.ShowMessage(lblMessage, "Expense " + refNo + " recorded successfully.", true);
                BindExpenses();
            }
            catch (Exception ex)
            {
                SecurityHelper.ShowMessage(lblMessage, SecurityHelper.FormatSafeError(ex, "Unable to save expense."), false);
            }
        }

        protected void rptExpenses_ItemCommand(object source, RepeaterCommandEventArgs e)
        {
            if (e.CommandName == "DeleteExp")
            {
                int id = DBConnection.ToInt(e.CommandArgument);
                if (id <= 0) return;
                try
                {
                    DBConnection.ExecuteNonQuery("DELETE FROM dbo.Expenses WHERE ExpenseID = @Id", new SqlParameter("@Id", id));
                    SecurityHelper.ShowMessage(lblMessage, "Expense deleted successfully.", true);
                    BindExpenses();
                }
                catch (Exception ex)
                {
                    SecurityHelper.ShowMessage(lblMessage, SecurityHelper.FormatSafeError(ex, "Unable to delete expense."), false);
                }
            }
        }

        protected string GetCategoryBadge(string cat)
        {
            if (cat == "Rent") return "exp-badge badge-rent";
            if (cat == "Salaries") return "exp-badge badge-salaries";
            if (cat == "Electricity") return "exp-badge badge-electricity";
            return "exp-badge badge-supplies";
        }
    }
}
