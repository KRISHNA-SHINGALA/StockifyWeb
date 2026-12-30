<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="Customers.aspx.cs" Inherits="StockifyWeb.Customers" %>
<%@ Register Src="~/Screens/Sidebar.ascx" TagPrefix="uc" TagName="Sidebar" %>
<%@ Register Src="~/Screens/Topbar.ascx" TagPrefix="uc" TagName="Topbar" %>

<!DOCTYPE html>
<html lang="en">
<head runat="server">
    <meta charset="utf-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />
    <title>Customers - Stockify</title>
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
                            <h1 class="fw-bold mb-1">Customers</h1>
                            <p class="text-muted mb-0"><asp:Literal ID="litSubtitle" runat="server" Text="0 customers · ₹0.00 outstanding" /></p>
                        </div>
                        <button type="button" onclick="window.location.href='AddCustomer.aspx';" class="btn btn-outline-dark rounded-pill fw-bold px-4 bg-white" style="border-width: 1.5px;">
                            <i class="bi bi-plus-lg me-1"></i> Add Customer
                        </button>
                    </div>

                    <asp:Label ID="lblMessage" runat="server" Visible="false"></asp:Label>

                    <div class="row g-4">
                        <!-- LEFT COLUMN: Customer List -->
                        <div class="col-lg-8">
                            <div class="section-box h-100 p-0 overflow-hidden">
                                <div class="d-flex justify-content-between align-items-center p-4 border-bottom">
                                    <h3 class="fw-bold mb-0 fs-4">Customer list</h3>
                                    <div class="d-flex gap-2">
                                        <div class="search-bar bg-white border-dark rounded-pill" style="border-width: 1px; width: 250px; padding: 6px 15px;">
                                            <i class="bi bi-search text-dark"></i>
                                            <asp:TextBox ID="txtSearch" runat="server" CssClass="text-dark bg-transparent border-0 w-100" style="outline:none;" placeholder="Search Customers..."></asp:TextBox>
                                        </div>
                                        <asp:Button ID="btnSearch" runat="server" Text="Search" CssClass="btn btn-dark rounded-pill px-3" OnClick="btnSearch_Click" CausesValidation="false" />
                                    </div>
                                </div>

                                <div class="table-responsive">
                                    <table class="table table-hover mb-0 align-middle customer-table">
                                        <thead>
                                            <tr>
                                                <th>Customer</th>
                                                <th class="text-center">Type</th>
                                                <th class="text-center">Orders</th>
                                                <th class="text-end">Total Spent</th>
                                                <th class="text-end">Balance</th>
                                                <th class="text-center">Actions</th>
                                            </tr>
                                        </thead>
                                        <tbody>
                                            <asp:Repeater ID="rptCustomers" runat="server" OnItemCommand="rptCustomers_ItemCommand">
                                                <ItemTemplate>
                                                    <tr class='<%# Convert.ToInt32(Eval("CustomerID")) == SelectedCustomerId ? "table-active" : "" %>'>
                                                        <td>
                                                            <asp:LinkButton ID="btnSelect" runat="server" CommandName="SelectCustomer" CommandArgument='<%# Eval("CustomerID") %>' CssClass="text-decoration-none text-dark d-block" CausesValidation="false">
                                                                <div class="fw-bold text-dark"><%# Server.HtmlEncode(Eval("FullName").ToString()) %></div>
                                                                <div class="text-muted small"><%# Server.HtmlEncode(Eval("Phone").ToString()) %> · <%# Server.HtmlEncode(Eval("Address").ToString()) %></div>
                                                            </asp:LinkButton>
                                                        </td>
                                                        <td class="text-center"><span class='<%# GetTypeBadge(Eval("CustomerType").ToString()) %>'><%# Server.HtmlEncode(Eval("CustomerType").ToString()) %></span></td>
                                                        <td class="text-center fw-bold text-dark"><%# Eval("OrderCount") %></td>
                                                        <td class="text-end fw-bold text-dark">₹<%# Convert.ToDecimal(Eval("TotalSpent")).ToString("N2") %></td>
                                                        <td class="text-end fw-bold text-danger">₹<%# Convert.ToDecimal(Eval("CurrentBalance")).ToString("N2") %></td>
                                                        <td class="text-center">
                                                            <a href='AddCustomer.aspx?id=<%# Eval("CustomerID") %>' class="text-dark me-2" title="Edit"><i class="bi bi-pencil-square"></i></a>
                                                            <asp:LinkButton ID="btnDelete" runat="server" CommandName="DeleteCustomer" CommandArgument='<%# Eval("CustomerID") %>' CssClass="text-danger" CausesValidation="false" OnClientClick="return confirm('Delete this customer?');" ToolTip="Delete">
                                                                <i class="bi bi-trash"></i>
                                                            </asp:LinkButton>
                                                        </td>
                                                    </tr>
                                                </ItemTemplate>
                                            </asp:Repeater>
                                            <asp:PlaceHolder ID="phNoCustomers" runat="server" Visible="false">
                                                <tr><td colspan="6" class="text-center text-muted py-4">No customers found.</td></tr>
                                            </asp:PlaceHolder>
                                        </tbody>
                                    </table>
                                </div>
                            </div>
                        </div>

                        <!-- RIGHT COLUMN: Profile & History -->
                        <div class="col-lg-4">
                            <div class="mb-4">
                                <h3 class="fw-bold mb-0 fs-4">Customer profile</h3>
                                <p class="text-muted small mb-3">Click any customer to view profile &amp; history</p>

                                <div class="section-box p-4">
                                    <div class="d-flex align-items-center gap-3 mb-4">
                                        <div class="profile-avatar"><asp:Literal ID="litAvatar" runat="server" Text="C" /></div>
                                        <div>
                                            <div class="fw-bold text-dark fs-5"><asp:Literal ID="litProfileName" runat="server" Text="-" /></div>
                                            <div class="text-muted small"><asp:Literal ID="litProfileMeta" runat="server" Text="-" /></div>
                                        </div>
                                    </div>

                                    <div class="row g-3 mb-3">
                                        <div class="col-6">
                                            <div class="stat-box">
                                                <div class="text-muted small">Total orders</div>
                                                <div class="fw-bold text-dark fs-5"><asp:Literal ID="litProfileOrders" runat="server" Text="0" /></div>
                                            </div>
                                        </div>
                                        <div class="col-6">
                                            <div class="stat-box">
                                                <div class="text-muted small">Lifetime value</div>
                                                <div class="fw-bold text-dark fs-5">₹<asp:Literal ID="litProfileSpent" runat="server" Text="0" /></div>
                                            </div>
                                        </div>
                                        <div class="col-6">
                                            <div class="stat-box">
                                                <div class="text-muted small">Pending balance</div>
                                                <div class="fw-bold text-danger fs-5">₹<asp:Literal ID="litProfileBalance" runat="server" Text="0" /></div>
                                            </div>
                                        </div>
                                        <div class="col-6">
                                            <div class="stat-box">
                                                <div class="text-muted small">Phone</div>
                                                <div class="fw-bold text-dark small"><asp:Literal ID="litProfilePhone" runat="server" Text="-" /></div>
                                            </div>
                                        </div>
                                    </div>
                                    <div class="text-muted small"><i class="bi bi-geo-alt me-1"></i> <asp:Literal ID="litProfileAddress" runat="server" Text="-" /></div>
                                </div>
                            </div>

                            <!-- Purchase History -->
                            <div>
                                <h3 class="fw-bold mb-3 fs-4">Purchase history</h3>
                                <div class="d-flex flex-column gap-2">
                                    <asp:Repeater ID="rptHistory" runat="server">
                                        <ItemTemplate>
                                            <a href='InvoiceDetails.aspx?id=<%# Eval("InvoiceID") %>' class="text-decoration-none">
                                                <div class="history-card">
                                                    <div>
                                                        <div class="fw-bold text-dark fs-6"><%# Eval("InvoiceNumber") %></div>
                                                        <div class="text-muted small"><%# Eval("ItemCount") %> items · <%# Server.HtmlEncode(Eval("PaymentMethod").ToString()) %> · <%# Convert.ToDateTime(Eval("InvoiceDate")).ToString("dd MMM yyyy") %></div>
                                                    </div>
                                                    <div class="text-end">
                                                        <div class="fw-bold text-dark">₹<%# Convert.ToDecimal(Eval("TotalPayable")).ToString("N2") %></div>
                                                        <div class="small text-danger"><%# Convert.ToDecimal(Eval("DueAmount")) > 0 ? "Due: ₹" + Convert.ToDecimal(Eval("DueAmount")).ToString("N2") : "Paid" %></div>
                                                    </div>
                                                </div>
                                            </a>
                                        </ItemTemplate>
                                    </asp:Repeater>
                                    <asp:PlaceHolder ID="phNoHistory" runat="server" Visible="false">
                                        <div class="text-muted small p-3 bg-white border rounded">No bills recorded for this customer yet.</div>
                                    </asp:PlaceHolder>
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
