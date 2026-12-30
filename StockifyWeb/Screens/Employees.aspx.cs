using System;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI;
using System.Web.UI.WebControls;
using StockifyWeb.DAL;

namespace StockifyWeb
{
    public partial class Employees : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!SecurityHelper.RequireLogin(this, "Admin")) return;

            if (!IsPostBack)
            {
                txtJoinedDate.Text = DateTime.Today.ToString("yyyy-MM-dd");
                BindEmployees();
            }
        }

        private void BindEmployees()
        {
            int activeCount = DBConnection.ToInt(DBConnection.ExecuteScalar("SELECT COUNT(*) FROM dbo.Employees WHERE Status = 'Active'"));
            decimal totalPayroll = DBConnection.ToDecimal(DBConnection.ExecuteScalar("SELECT ISNULL(SUM(MonthlySalary), 0) FROM dbo.Employees WHERE Status = 'Active'"));
            litSubtitle.Text = activeCount + " active employees · ₹" + totalPayroll.ToString("N2") + " monthly payroll";

            string search = txtSearch.Text.Trim();
            DataTable dt = DBConnection.ExecuteDataTable(
                @"SELECT EmployeeID, FullName, Role, Phone, MonthlySalary, Status, JoinedDate
                  FROM dbo.Employees
                  WHERE (@Search = '' OR FullName LIKE '%' + @Search + '%' OR Role LIKE '%' + @Search + '%' OR Phone LIKE '%' + @Search + '%')
                  ORDER BY EmployeeID DESC",
                new SqlParameter("@Search", search));

            rptEmployees.DataSource = dt;
            rptEmployees.DataBind();
            phNoEmp.Visible = dt.Rows.Count == 0;
        }

        protected void btnSearch_Click(object sender, EventArgs e)
        {
            BindEmployees();
        }

        protected void btnSaveEmployee_Click(object sender, EventArgs e)
        {
            if (!Page.IsValid) return;

            int empId = DBConnection.ToInt(hfEmployeeId.Value);
            string fullName = txtFullName.Text.Trim();
            string role = ddlRole.SelectedValue;
            string phone = txtPhone.Text.Trim();
            string email = txtEmail.Text.Trim();
            string address = txtAddress.Text.Trim();
            decimal salary = DBConnection.ToDecimal(txtSalary.Text);
            string status = ddlStatus.SelectedValue;
            DateTime joined;
            if (!DateTime.TryParse(txtJoinedDate.Text, out joined))
                joined = DateTime.Today;

            try
            {
                int dupPhone = DBConnection.ToInt(DBConnection.ExecuteScalar(
                    "SELECT COUNT(*) FROM dbo.Employees WHERE Phone = @Phone AND EmployeeID <> @Id",
                    new SqlParameter("@Phone", phone),
                    new SqlParameter("@Id", empId)));

                if (dupPhone > 0)
                {
                    SecurityHelper.ShowMessage(lblMessage, "An employee with this phone number already exists.", false);
                    return;
                }

                if (empId == 0)
                {
                    DBConnection.ExecuteNonQuery(
                        @"INSERT INTO dbo.Employees (FullName, Role, Phone, Email, Address, MonthlySalary, Status, JoinedDate)
                          VALUES (@Name, @Role, @Phone, @Email, @Addr, @Salary, @Status, @Joined)",
                        new SqlParameter("@Name", fullName),
                        new SqlParameter("@Role", role),
                        new SqlParameter("@Phone", phone),
                        new SqlParameter("@Email", string.IsNullOrEmpty(email) ? (object)DBNull.Value : email),
                        new SqlParameter("@Addr", string.IsNullOrEmpty(address) ? (object)DBNull.Value : address),
                        new SqlParameter("@Salary", salary),
                        new SqlParameter("@Status", status),
                        new SqlParameter("@Joined", joined.Date));
                    SecurityHelper.ShowMessage(lblMessage, "Employee added successfully.", true);
                }
                else
                {
                    DBConnection.ExecuteNonQuery(
                        @"UPDATE dbo.Employees
                          SET FullName = @Name, Role = @Role, Phone = @Phone, Email = @Email, Address = @Addr,
                              MonthlySalary = @Salary, Status = @Status, JoinedDate = @Joined
                          WHERE EmployeeID = @Id",
                        new SqlParameter("@Name", fullName),
                        new SqlParameter("@Role", role),
                        new SqlParameter("@Phone", phone),
                        new SqlParameter("@Email", string.IsNullOrEmpty(email) ? (object)DBNull.Value : email),
                        new SqlParameter("@Addr", string.IsNullOrEmpty(address) ? (object)DBNull.Value : address),
                        new SqlParameter("@Salary", salary),
                        new SqlParameter("@Status", status),
                        new SqlParameter("@Joined", joined.Date),
                        new SqlParameter("@Id", empId));
                    SecurityHelper.ShowMessage(lblMessage, "Employee updated successfully.", true);
                }

                ClearForm();
                BindEmployees();
            }
            catch (Exception ex)
            {
                SecurityHelper.ShowMessage(lblMessage, SecurityHelper.FormatSafeError(ex, "Unable to save employee."), false);
            }
        }

        protected void rptEmployees_ItemCommand(object source, RepeaterCommandEventArgs e)
        {
            int empId = DBConnection.ToInt(e.CommandArgument);
            if (empId <= 0) return;

            if (e.CommandName == "EditEmp")
            {
                DataTable dt = DBConnection.ExecuteDataTable("SELECT * FROM dbo.Employees WHERE EmployeeID = @Id", new SqlParameter("@Id", empId));
                if (dt.Rows.Count > 0)
                {
                    DataRow r = dt.Rows[0];
                    hfEmployeeId.Value = empId.ToString();
                    litFormTitle.Text = "Edit employee #" + empId;
                    txtFullName.Text = r["FullName"].ToString();
                    ListItem roleItem = ddlRole.Items.FindByValue(r["Role"].ToString());
                    if (roleItem != null) ddlRole.SelectedValue = roleItem.Value;
                    txtPhone.Text = r["Phone"].ToString();
                    txtEmail.Text = r["Email"] == DBNull.Value ? "" : r["Email"].ToString();
                    txtAddress.Text = r["Address"] == DBNull.Value ? "" : r["Address"].ToString();
                    txtSalary.Text = Convert.ToDecimal(r["MonthlySalary"]).ToString("0.00");
                    txtJoinedDate.Text = Convert.ToDateTime(r["JoinedDate"]).ToString("yyyy-MM-dd");
                    ListItem stItem = ddlStatus.Items.FindByValue(r["Status"].ToString());
                    if (stItem != null) ddlStatus.SelectedValue = stItem.Value;
                }
            }
            else if (e.CommandName == "DeleteEmp")
            {
                try
                {
                    int linkedInv = DBConnection.ToInt(DBConnection.ExecuteScalar(
                        "SELECT COUNT(*) FROM dbo.Invoices WHERE CashierID = @Id", new SqlParameter("@Id", empId)));
                    int linkedUsr = DBConnection.ToInt(DBConnection.ExecuteScalar(
                        "SELECT COUNT(*) FROM dbo.Users WHERE EmployeeID = @Id", new SqlParameter("@Id", empId)));

                    if (linkedInv > 0 || linkedUsr > 0)
                    {
                        SecurityHelper.ShowMessage(lblMessage, "Cannot delete this employee because they are linked to user accounts or sales bills.", false);
                        return;
                    }

                    DBConnection.ExecuteNonQuery("DELETE FROM dbo.Employees WHERE EmployeeID = @Id", new SqlParameter("@Id", empId));
                    if (DBConnection.ToInt(hfEmployeeId.Value) == empId) ClearForm();
                    SecurityHelper.ShowMessage(lblMessage, "Employee deleted successfully.", true);
                    BindEmployees();
                }
                catch (Exception ex)
                {
                    SecurityHelper.ShowMessage(lblMessage, SecurityHelper.FormatSafeError(ex, "Unable to delete employee."), false);
                }
            }
        }

        protected void btnNewEmployee_Click(object sender, EventArgs e)
        {
            ClearForm();
        }

        private void ClearForm()
        {
            hfEmployeeId.Value = "0";
            litFormTitle.Text = "Add employee";
            txtFullName.Text = "";
            ddlRole.SelectedIndex = 0;
            txtPhone.Text = "";
            txtEmail.Text = "";
            txtAddress.Text = "";
            txtSalary.Text = "25000";
            txtJoinedDate.Text = DateTime.Today.ToString("yyyy-MM-dd");
            ddlStatus.SelectedIndex = 0;
        }

        protected string GetStatusBadge(string status)
        {
            if (status == "Active") return "emp-badge emp-active";
            if (status == "On Leave") return "emp-badge emp-leave";
            return "emp-badge emp-inactive";
        }
    }
}
