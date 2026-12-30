<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="Employees.aspx.cs" Inherits="StockifyWeb.Employees" %>
<%@ Register Src="~/Screens/Sidebar.ascx" TagPrefix="uc" TagName="Sidebar" %>
<%@ Register Src="~/Screens/Topbar.ascx" TagPrefix="uc" TagName="Topbar" %>

<!DOCTYPE html>
<html lang="en">
<head runat="server">
    <meta charset="utf-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />
    <title>Employees - Stockify</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet" />
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.1/font/bootstrap-icons.css">
    <link href="~/Content/Stockify.css" rel="stylesheet" runat="server" />
</head>
<body class="dashboard-body">
    <form id="form1" runat="server">
        <div class="dashboard-container">
            <uc:Sidebar runat="server" id="SidebarControl" />
            <main class="main-content">
                <uc:Topbar runat="server" id="TopbarControl" />
                <div class="content-body">
                    <div class="page-title-section d-flex justify-content-between align-items-center mb-4">
                        <div>
                            <h1 class="fw-bold mb-1">Employee list</h1>
                            <p class="text-muted mb-0"><asp:Literal ID="litSubtitle" runat="server" Text="0 active employees · ₹0.00 monthly payroll" /></p>
                        </div>
                        <asp:LinkButton ID="btnNewEmployee" runat="server" CssClass="btn btn-outline-dark rounded-pill fw-bold px-4 bg-white" style="border-width: 1.5px;" OnClick="btnNewEmployee_Click" CausesValidation="false">
                            <i class="bi bi-plus-lg me-1"></i> New Employee
                        </asp:LinkButton>
                    </div>

                    <asp:Label ID="lblMessage" runat="server" Visible="false"></asp:Label>
                    <asp:HiddenField ID="hfEmployeeId" runat="server" Value="0" />

                    <div class="row g-4">
                        <!-- LEFT COLUMN: Employee List -->
                        <div class="col-lg-8">
                            <div class="section-box h-100 p-0 overflow-hidden">
                                <div class="d-flex justify-content-between align-items-center p-4 border-bottom">
                                    <h3 class="fw-bold mb-0 fs-4">Employee list</h3>
                                    <div class="d-flex gap-2">
                                        <div class="search-bar bg-white border-dark rounded-pill" style="border-width: 1px; width: 250px; padding: 6px 15px;">
                                            <i class="bi bi-search text-dark"></i>
                                            <asp:TextBox ID="txtSearch" runat="server" CssClass="text-dark bg-transparent border-0 w-100" style="outline:none;" placeholder="Search staff..."></asp:TextBox>
                                        </div>
                                        <asp:Button ID="btnSearch" runat="server" Text="Search" CssClass="btn btn-dark rounded-pill px-3" OnClick="btnSearch_Click" CausesValidation="false" />
                                    </div>
                                </div>

                                <div class="table-responsive">
                                    <table class="table table-hover mb-0 align-middle employee-table">
                                        <thead>
                                            <tr>
                                                <th>Employee</th>
                                                <th>Role</th>
                                                <th>Joined</th>
                                                <th>Salary</th>
                                                <th>Status</th>
                                                <th class="text-center">Actions</th>
                                            </tr>
                                        </thead>
                                        <tbody>
                                            <asp:Repeater ID="rptEmployees" runat="server" OnItemCommand="rptEmployees_ItemCommand">
                                                <ItemTemplate>
                                                    <tr>
                                                        <td>
                                                            <div class="fw-bold text-dark"><%# Server.HtmlEncode(Eval("FullName").ToString()) %></div>
                                                            <div class="text-muted small">EMP-<%# Eval("EmployeeID") %> · <%# Server.HtmlEncode(Eval("Phone").ToString()) %></div>
                                                        </td>
                                                        <td><%# Server.HtmlEncode(Eval("Role").ToString()) %></td>
                                                        <td><%# Convert.ToDateTime(Eval("JoinedDate")).ToString("dd MMM yyyy") %></td>
                                                        <td class="fw-bold">₹<%# Convert.ToDecimal(Eval("MonthlySalary")).ToString("N2") %></td>
                                                        <td><span class='<%# GetStatusBadge(Eval("Status").ToString()) %>'><%# Server.HtmlEncode(Eval("Status").ToString()) %></span></td>
                                                        <td class="text-center">
                                                            <asp:LinkButton ID="btnEdit" runat="server" CommandName="EditEmp" CommandArgument='<%# Eval("EmployeeID") %>' CssClass="text-dark me-2" CausesValidation="false" ToolTip="Edit">
                                                                <i class="bi bi-pencil-square"></i>
                                                            </asp:LinkButton>
                                                            <asp:LinkButton ID="btnDelete" runat="server" CommandName="DeleteEmp" CommandArgument='<%# Eval("EmployeeID") %>' CssClass="text-danger" CausesValidation="false" OnClientClick="return confirm('Delete this employee?');" ToolTip="Delete">
                                                                <i class="bi bi-trash"></i>
                                                            </asp:LinkButton>
                                                        </td>
                                                    </tr>
                                                </ItemTemplate>
                                            </asp:Repeater>
                                            <asp:PlaceHolder ID="phNoEmp" runat="server" Visible="false">
                                                <tr><td colspan="6" class="text-center text-muted py-4">No employees found.</td></tr>
                                            </asp:PlaceHolder>
                                        </tbody>
                                    </table>
                                </div>
                            </div>
                        </div>

                        <!-- RIGHT COLUMN: Add / Edit Employee Form -->
                        <div class="col-lg-4">
                            <div class="section-box mb-4 p-4">
                                <h3 class="fw-bold mb-1 fs-4"><asp:Literal ID="litFormTitle" runat="server" Text="Add employee" /></h3>
                                <p class="text-muted small mb-0">Create or update a staff profile</p>
                            </div>

                            <div class="section-box p-4">
                                <div class="mb-3">
                                    <label class="form-label text-dark small">Full name *</label>
                                    <asp:TextBox ID="txtFullName" runat="server" CssClass="form-control rounded-pill border-dark" placeholder="e.g Aditi Kale" style="border-width: 1px;"></asp:TextBox>
                                    <asp:RequiredFieldValidator ID="rfvName" runat="server" ControlToValidate="txtFullName" ErrorMessage="Full name is required!" ForeColor="Red" Display="Dynamic" CssClass="small" />
                                </div>

                                <div class="mb-3">
                                    <label class="form-label text-dark small">Role *</label>
                                    <asp:DropDownList ID="ddlRole" runat="server" CssClass="form-select rounded-pill border-dark" style="border-width: 1px;">
                                        <asp:ListItem Text="Select Role..." Value=""></asp:ListItem>
                                        <asp:ListItem Text="Store Administrator" Value="Store Administrator"></asp:ListItem>
                                        <asp:ListItem Text="Billing Executive" Value="Billing Executive"></asp:ListItem>
                                        <asp:ListItem Text="Inventory Manager" Value="Inventory Manager"></asp:ListItem>
                                        <asp:ListItem Text="Cashier" Value="Cashier"></asp:ListItem>
                                        <asp:ListItem Text="Warehouse Staff" Value="Warehouse Staff"></asp:ListItem>
                                        <asp:ListItem Text="Accounts Executive" Value="Accounts Executive"></asp:ListItem>
                                    </asp:DropDownList>
                                    <asp:RequiredFieldValidator ID="rfvRole" runat="server" ControlToValidate="ddlRole" InitialValue="" ErrorMessage="Role is required!" ForeColor="Red" Display="Dynamic" CssClass="small" />
                                </div>

                                <div class="row mb-3">
                                    <div class="col-6">
                                        <label class="form-label text-dark small">Phone *</label>
                                        <asp:TextBox ID="txtPhone" runat="server" CssClass="form-control rounded-pill border-dark" placeholder="10-digit phone" style="border-width: 1px;"></asp:TextBox>
                                        <asp:RequiredFieldValidator ID="rfvPhone" runat="server" ControlToValidate="txtPhone" ErrorMessage="Phone number is required!" ForeColor="Red" Display="Dynamic" CssClass="small" />
                                        <asp:RegularExpressionValidator ID="revPhone" runat="server" ControlToValidate="txtPhone" ErrorMessage="Enter 10 digits." ForeColor="Red" ValidationExpression="\d{10}" Display="Dynamic" CssClass="small" />
                                    </div>
                                    <div class="col-6">
                                        <label class="form-label text-dark small">Monthly salary (₹) *</label>
                                        <asp:TextBox ID="txtSalary" runat="server" CssClass="form-control rounded-pill border-dark" Text="25000" style="border-width: 1px;"></asp:TextBox>
                                        <asp:RequiredFieldValidator ID="rfvSalary" runat="server" ControlToValidate="txtSalary" ErrorMessage="Salary is required!" ForeColor="Red" Display="Dynamic" CssClass="small" />
                                        <asp:RangeValidator ID="rvSalary" runat="server" ControlToValidate="txtSalary" MinimumValue="0" MaximumValue="9999999" Type="Double" ErrorMessage="Invalid salary!" ForeColor="Red" Display="Dynamic" CssClass="small" />
                                    </div>
                                </div>

                                <div class="mb-3">
                                    <label class="form-label text-dark small">Email</label>
                                    <asp:TextBox ID="txtEmail" runat="server" CssClass="form-control rounded-pill border-dark" placeholder="staff@stockify.com" style="border-width: 1px;"></asp:TextBox>
                                    <asp:RegularExpressionValidator ID="revEmail" runat="server" ControlToValidate="txtEmail" ErrorMessage="Invalid email format." ForeColor="Red" ValidationExpression="\w+([-+.']\w+)*@\w+([-.]\w+)*\.\w+([-.]\w+)*" Display="Dynamic" CssClass="small" />
                                </div>

                                <div class="mb-3">
                                    <label class="form-label text-dark small">Address</label>
                                    <asp:TextBox ID="txtAddress" runat="server" CssClass="form-control rounded-pill border-dark" placeholder="City / Area" style="border-width: 1px;"></asp:TextBox>
                                </div>

                                <div class="row mb-4">
                                    <div class="col-6">
                                        <label class="form-label text-dark small">Joined Date</label>
                                        <asp:TextBox ID="txtJoinedDate" runat="server" TextMode="Date" CssClass="form-control rounded-pill border-dark" style="border-width: 1px;"></asp:TextBox>
                                    </div>
                                    <div class="col-6">
                                        <label class="form-label text-dark small">Status</label>
                                        <asp:DropDownList ID="ddlStatus" runat="server" CssClass="form-select rounded-pill border-dark" style="border-width: 1px;">
                                            <asp:ListItem Text="Active" Value="Active"></asp:ListItem>
                                            <asp:ListItem Text="InActive" Value="InActive"></asp:ListItem>
                                            <asp:ListItem Text="On Leave" Value="On Leave"></asp:ListItem>
                                        </asp:DropDownList>
                                    </div>
                                </div>

                                <div class="text-center mt-2">
                                    <asp:LinkButton ID="btnSaveEmployee" runat="server" CssClass="btn fw-bold rounded-pill w-100" style="background-color: #dbeafe; color: #1e40af; border: 1px solid #bfdbfe; padding: 10px 30px;" OnClick="btnSaveEmployee_Click">
                                        <i class="bi bi-plus-lg me-2"></i>Save Employee
                                    </asp:LinkButton>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
            </main>
        </div>
    </form>
</body>
</html>
