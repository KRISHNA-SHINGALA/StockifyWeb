<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="Expenses.aspx.cs" Inherits="StockifyWeb.Expenses" %>
<%@ Register Src="~/Screens/Sidebar.ascx" TagPrefix="uc" TagName="Sidebar" %>
<%@ Register Src="~/Screens/Topbar.ascx" TagPrefix="uc" TagName="Topbar" %>

<!DOCTYPE html>
<html lang="en">
<head runat="server">
    <meta charset="utf-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />
    <title>Expenses - Stockify</title>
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
                            <h1 class="fw-bold mb-1">Expenses</h1>
                            <p class="text-muted mb-0"><asp:Literal ID="litSubtitle" runat="server" Text="₹0.00 recorded" /></p>
                        </div>
                    </div>

                    <asp:Label ID="lblMessage" runat="server" Visible="false"></asp:Label>

                    <!-- Summary Cards Row -->
                    <div class="row g-4 mb-4">
                        <div class="col-md-4">
                            <div class="section-box h-100 mb-0 p-4">
                                <div class="d-flex justify-content-between align-items-start mb-3">
                                    <div class="exp-icon-box"><i class="bi bi-wallet2 text-dark"></i></div>
                                    <div class="fw-bold text-muted small text-uppercase">Salaries</div>
                                </div>
                                <div class="fw-bold text-dark fs-3 mb-1">₹<asp:Literal ID="litSalaries" runat="server" Text="0.00" /></div>
                                <div class="text-muted small">Recorded payroll expenses</div>
                            </div>
                        </div>

                        <div class="col-md-4">
                            <div class="section-box h-100 mb-0 p-4">
                                <div class="d-flex justify-content-between align-items-start mb-3">
                                    <div class="exp-icon-box"><i class="bi bi-building text-primary"></i></div>
                                    <div class="fw-bold text-muted small text-uppercase">Rent</div>
                                </div>
                                <div class="fw-bold text-dark fs-3 mb-1">₹<asp:Literal ID="litRent" runat="server" Text="0.00" /></div>
                                <div class="text-muted small">Facility &amp; shop rent</div>
                            </div>
                        </div>

                        <div class="col-md-4">
                            <div class="section-box h-100 mb-0 p-4">
                                <div class="d-flex justify-content-between align-items-start mb-3">
                                    <div class="exp-icon-box"><i class="bi bi-lightning-charge text-danger"></i></div>
                                    <div class="fw-bold text-muted small text-uppercase">Electricity &amp; Utilities</div>
                                </div>
                                <div class="fw-bold text-dark fs-3 mb-1">₹<asp:Literal ID="litElectricity" runat="server" Text="0.00" /></div>
                                <div class="text-muted small">Utility bills</div>
                            </div>
                        </div>
                    </div>

                    <div class="row g-4">
                        <!-- LEFT COLUMN: Recent Expenses Table -->
                        <div class="col-lg-8">
                            <div class="section-box h-100 p-0 overflow-hidden">
                                <div class="d-flex justify-content-between align-items-center p-4 border-bottom">
                                    <h3 class="fw-bold mb-0 fs-5">Expense Records</h3>
                                </div>

                                <div class="table-responsive">
                                    <table class="table table-hover mb-0 align-middle exp-table">
                                        <thead>
                                            <tr class="text-muted small text-uppercase">
                                                <th>Ref</th>
                                                <th>Category</th>
                                                <th>Note</th>
                                                <th>Date</th>
                                                <th>Mode</th>
                                                <th class="text-end">Amount</th>
                                                <th class="text-center">Action</th>
                                            </tr>
                                        </thead>
                                        <tbody>
                                            <asp:Repeater ID="rptExpenses" runat="server" OnItemCommand="rptExpenses_ItemCommand">
                                                <ItemTemplate>
                                                    <tr>
                                                        <td class="fw-bold small text-primary"><%# Server.HtmlEncode(Eval("ReferenceNo").ToString()) %></td>
                                                        <td><span class='<%# GetCategoryBadge(Eval("Category").ToString()) %>'><%# Server.HtmlEncode(Eval("Category").ToString()) %></span></td>
                                                        <td class="text-dark fw-medium small"><%# Server.HtmlEncode(Eval("Note").ToString()) %></td>
                                                        <td class="text-muted small"><%# Convert.ToDateTime(Eval("ExpenseDate")).ToString("dd MMM yyyy") %></td>
                                                        <td class="text-muted small"><%# Server.HtmlEncode(Eval("PaymentMode").ToString()) %></td>
                                                        <td class="text-end fw-bold text-dark">₹<%# Convert.ToDecimal(Eval("Amount")).ToString("N2") %></td>
                                                        <td class="text-center">
                                                            <asp:LinkButton ID="btnDelete" runat="server" CommandName="DeleteExp" CommandArgument='<%# Eval("ExpenseID") %>' CssClass="text-danger" CausesValidation="false" OnClientClick="return confirm('Delete this expense record?');">
                                                                <i class="bi bi-trash"></i>
                                                            </asp:LinkButton>
                                                        </td>
                                                    </tr>
                                                </ItemTemplate>
                                            </asp:Repeater>
                                            <asp:PlaceHolder ID="phNoExpenses" runat="server" Visible="false">
                                                <tr><td colspan="7" class="text-center text-muted py-4">No expenses recorded yet.</td></tr>
                                            </asp:PlaceHolder>
                                        </tbody>
                                    </table>
                                </div>
                            </div>
                        </div>

                        <!-- RIGHT COLUMN: Add Expense Form -->
                        <div class="col-lg-4">
                            <div class="section-box p-4">
                                <h3 class="fw-bold mb-1 fs-5">Add Expense</h3>
                                <p class="text-muted small mb-4">Record a new outbound payment.</p>

                                <div class="mb-3">
                                    <label class="form-label text-dark fw-bold" style="font-size: 12px;">Category *</label>
                                    <asp:DropDownList ID="ddlCategory" runat="server" CssClass="form-select exp-input border-0 bg-light">
                                        <asp:ListItem Text="Select category..." Value=""></asp:ListItem>
                                        <asp:ListItem Text="Rent" Value="Rent"></asp:ListItem>
                                        <asp:ListItem Text="Salaries" Value="Salaries"></asp:ListItem>
                                        <asp:ListItem Text="Electricity" Value="Electricity"></asp:ListItem>
                                        <asp:ListItem Text="Supplies" Value="Supplies"></asp:ListItem>
                                        <asp:ListItem Text="Marketing" Value="Marketing"></asp:ListItem>
                                    </asp:DropDownList>
                                    <asp:RequiredFieldValidator ID="rfvCat" runat="server" ControlToValidate="ddlCategory" InitialValue="" ErrorMessage="Category is required!" ForeColor="Red" Display="Dynamic" CssClass="small" />
                                </div>

                                <div class="mb-3">
                                    <label class="form-label text-dark fw-bold" style="font-size: 12px;">Note *</label>
                                    <asp:TextBox ID="txtNote" runat="server" CssClass="form-control exp-input border-0 bg-light" placeholder="e.g. Shop rent"></asp:TextBox>
                                    <asp:RequiredFieldValidator ID="rfvNote" runat="server" ControlToValidate="txtNote" ErrorMessage="Note is required!" ForeColor="Red" Display="Dynamic" CssClass="small" />
                                </div>

                                <div class="row mb-3">
                                    <div class="col-6">
                                        <label class="form-label text-dark fw-bold" style="font-size: 12px;">Amount (₹) *</label>
                                        <asp:TextBox ID="txtAmount" runat="server" CssClass="form-control exp-input border-0 bg-light" placeholder="0.00"></asp:TextBox>
                                        <asp:RequiredFieldValidator ID="rfvAmount" runat="server" ControlToValidate="txtAmount" ErrorMessage="Amount is required!" ForeColor="Red" Display="Dynamic" CssClass="small" />
                                        <asp:RangeValidator ID="rvAmount" runat="server" ControlToValidate="txtAmount" MinimumValue="0.01" MaximumValue="9999999" Type="Double" ErrorMessage="Enter positive amount!" ForeColor="Red" Display="Dynamic" CssClass="small" />
                                    </div>
                                    <div class="col-6">
                                        <label class="form-label text-dark fw-bold" style="font-size: 12px;">Date *</label>
                                        <asp:TextBox ID="txtDate" runat="server" TextMode="Date" CssClass="form-control exp-input border-0 bg-light"></asp:TextBox>
                                        <asp:RequiredFieldValidator ID="rfvDate" runat="server" ControlToValidate="txtDate" ErrorMessage="Date is required!" ForeColor="Red" Display="Dynamic" CssClass="small" />
                                    </div>
                                </div>

                                <div class="mb-4">
                                    <label class="form-label text-dark fw-bold" style="font-size: 12px;">Payment mode *</label>
                                    <asp:DropDownList ID="ddlPaymentMode" runat="server" CssClass="form-select exp-input border-0 bg-light">
                                        <asp:ListItem Text="Bank Transfer" Value="Bank Transfer"></asp:ListItem>
                                        <asp:ListItem Text="UPI" Value="UPI"></asp:ListItem>
                                        <asp:ListItem Text="Card" Value="Card"></asp:ListItem>
                                        <asp:ListItem Text="Cash" Value="Cash"></asp:ListItem>
                                    </asp:DropDownList>
                                </div>

                                <asp:LinkButton ID="btnSaveExpense" runat="server" CssClass="btn w-100 fw-bold" style="background-color: #dbeafe; color: #1e40af; border-radius: 8px; padding: 10px;" OnClick="btnSaveExpense_Click">
                                    Save Expense
                                </asp:LinkButton>
                            </div>
                        </div>
                    </div>
                </div>
            </main>
        </div>
    </form>
</body>
</html>
