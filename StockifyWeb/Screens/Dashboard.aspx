<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="Dashboard.aspx.cs" Inherits="StockifyWeb.Dashboard" %>
<%@ Register Src="~/Screens/Sidebar.ascx" TagPrefix="uc" TagName="Sidebar" %>
<%@ Register Src="~/Screens/Topbar.ascx" TagPrefix="uc" TagName="Topbar" %>

<!DOCTYPE html>
<html lang="en">
<head runat="server">
    <meta charset="utf-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />
    <title>Dashboard - Stockify</title>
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
                    <div class="page-title-section">
                        <div>
                            <h1>Dashboard</h1>
                            <p><%: DateTime.Now.ToString("dddd, dd MMMM yyyy") %> • Business performance overview</p>
                        </div>
                        <button type="button" onclick="window.location.href='Billing.aspx';" class="btn btn-new-bill"><i class="bi bi-plus-lg"></i> New Bill</button>
                    </div>

                    <asp:Label ID="lblMessage" runat="server" Visible="false"></asp:Label>

                    <!-- Primary Summary Cards -->
                    <div class="row g-4 mb-4">
                        <div class="col-md-4">
                            <div class="summary-card">
                                <div class="d-flex justify-content-between align-items-start">
                                    <div>
                                        <div class="summary-title">TOTAL PRODUCTS</div>
                                        <div class="summary-value"><asp:Literal ID="litTotalProducts" runat="server" Text="0" /></div>
                                    </div>
                                    <div class="summary-icon icon-blue"><i class="bi bi-box"></i></div>
                                </div>
                                <div class="mt-2">
                                    <span class="trend-badge trend-up"><i class="bi bi-exclamation-triangle"></i> <asp:Literal ID="litLowStockBadge" runat="server" Text="0" /> low stock</span>
                                    <span class="trend-text"><asp:Literal ID="litTotalUnits" runat="server" Text="0" /> units in stock</span>
                                </div>
                            </div>
                        </div>
                        <div class="col-md-4">
                            <div class="summary-card">
                                <div class="d-flex justify-content-between align-items-start">
                                    <div>
                                        <div class="summary-title">TOTAL SALES / REVENUE</div>
                                        <div class="summary-value">₹<asp:Literal ID="litTotalRevenue" runat="server" Text="0.00" /></div>
                                    </div>
                                    <div class="summary-icon icon-gray"><i class="bi bi-graph-up-arrow"></i></div>
                                </div>
                                <div class="mt-2">
                                    <span class="trend-badge trend-up"><i class="bi bi-receipt"></i> <asp:Literal ID="litTotalSalesCount" runat="server" Text="0" /> bills</span>
                                    <span class="trend-text">Today: ₹<asp:Literal ID="litTodayRevenue" runat="server" Text="0.00" /></span>
                                </div>
                            </div>
                        </div>
                        <div class="col-md-4">
                            <div class="summary-card">
                                <div class="d-flex justify-content-between align-items-start">
                                    <div>
                                        <div class="summary-title">PENDING PAYMENTS</div>
                                        <div class="summary-value">₹<asp:Literal ID="litPendingPayments" runat="server" Text="0.00" /></div>
                                    </div>
                                    <div class="summary-icon icon-blue"><i class="bi bi-currency-rupee"></i></div>
                                </div>
                                <div class="mt-2">
                                    <span class="trend-badge" style="background-color:#fee2e2;color:#b91c1c;"><asp:Literal ID="litPendingCount" runat="server" Text="0" /> unpaid/partial</span>
                                    <span class="trend-text"><a href="Payments.aspx" class="text-decoration-none fw-semibold">Collect dues →</a></span>
                                </div>
                            </div>
                        </div>
                    </div>

                    <!-- Secondary KPI Strip -->
                    <div class="row g-3 mb-4">
                        <div class="col-6 col-lg-3">
                            <div class="summary-card py-3">
                                <div class="summary-title">TOTAL CUSTOMERS</div>
                                <div class="fw-bold fs-4 text-dark"><asp:Literal ID="litTotalCustomers" runat="server" Text="0" /></div>
                            </div>
                        </div>
                        <div class="col-6 col-lg-3">
                            <div class="summary-card py-3">
                                <div class="summary-title">TOTAL SUPPLIERS</div>
                                <div class="fw-bold fs-4 text-dark"><asp:Literal ID="litTotalSuppliers" runat="server" Text="0" /></div>
                            </div>
                        </div>
                        <div class="col-6 col-lg-3">
                            <div class="summary-card py-3">
                                <div class="summary-title">TOTAL EMPLOYEES</div>
                                <div class="fw-bold fs-4 text-dark"><asp:Literal ID="litTotalEmployees" runat="server" Text="0" /></div>
                            </div>
                        </div>
                        <div class="col-6 col-lg-3">
                            <div class="summary-card py-3">
                                <div class="summary-title">TOTAL PURCHASES</div>
                                <div class="fw-bold fs-4 text-dark">₹<asp:Literal ID="litTotalPurchases" runat="server" Text="0.00" /></div>
                            </div>
                        </div>
                    </div>

                    <!-- Recent Sales / Bills Table -->
                    <div class="section-box">
                        <div class="section-header d-flex justify-content-between align-items-center">
                            <div>
                                <h4>Recent Sales &amp; Bills</h4>
                                <p class="text-muted mb-0" style="font-size: 13px;">Latest invoices generated at the counter</p>
                            </div>
                            <a href="Billing.aspx" class="btn btn-sm btn-outline-dark rounded-pill px-3 fw-semibold">Go to Billing</a>
                        </div>
                        <div class="table-responsive">
                            <table class="table mb-0 align-middle">
                                <thead>
                                    <tr>
                                        <th>Invoice</th>
                                        <th>Customer</th>
                                        <th>Method</th>
                                        <th>Items</th>
                                        <th>Grand Total</th>
                                        <th>Due</th>
                                        <th>Status</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <asp:Repeater ID="rptRecentSales" runat="server">
                                        <ItemTemplate>
                                            <tr>
                                                <td class="fw-bold">
                                                    <a href='InvoiceDetails.aspx?id=<%# Eval("InvoiceID") %>' class="text-decoration-none"><%# Eval("InvoiceNumber") %></a>
                                                </td>
                                                <td>
                                                    <%# Server.HtmlEncode(Eval("CustomerName").ToString()) %><br />
                                                    <small class="text-muted"><%# Convert.ToDateTime(Eval("InvoiceDate")).ToString("dd MMM yyyy hh:mm tt") %></small>
                                                </td>
                                                <td><%# Server.HtmlEncode(Eval("PaymentMethod").ToString()) %></td>
                                                <td><%# Eval("ItemCount") %></td>
                                                <td class="fw-bold">₹<%# Convert.ToDecimal(Eval("TotalPayable")).ToString("N2") %></td>
                                                <td class="fw-bold text-danger">₹<%# Convert.ToDecimal(Eval("DueAmount")).ToString("N2") %></td>
                                                <td>
                                                    <span class='<%# Eval("PaymentStatus").ToString() == "Paid" ? "status-paid fw-bold" : "badge bg-warning text-dark" %>'>
                                                        <%# Server.HtmlEncode(Eval("PaymentStatus").ToString()) %>
                                                    </span>
                                                </td>
                                            </tr>
                                        </ItemTemplate>
                                    </asp:Repeater>
                                    <asp:PlaceHolder ID="phNoSales" runat="server" Visible="false">
                                        <tr><td colspan="7" class="text-center text-muted py-4">No sales recorded yet.</td></tr>
                                    </asp:PlaceHolder>
                                </tbody>
                            </table>
                        </div>
                    </div>

                    <div class="row g-4">
                        <!-- Low Stock Products -->
                        <div class="col-lg-6">
                            <div class="section-box h-100">
                                <div class="section-header d-flex justify-content-between align-items-center">
                                    <div>
                                        <h4>Low Stock Products</h4>
                                        <p class="text-muted mb-0" style="font-size: 13px;">Items at or below minimum stock level</p>
                                    </div>
                                    <a href="StockManagement.aspx?filter=low" class="text-decoration-none small fw-bold">Manage Stock →</a>
                                </div>
                                <asp:Repeater ID="rptLowStock" runat="server">
                                    <ItemTemplate>
                                        <div class="low-stock-item">
                                            <div>
                                                <div class="fw-bold text-dark"><%# Server.HtmlEncode(Eval("ProductName").ToString()) %></div>
                                                <div class="text-muted" style="font-size: 12px;"><%# Server.HtmlEncode(Eval("Category").ToString()) %> • reorder at <%# Eval("MinimumStock") %></div>
                                            </div>
                                            <span class='<%# Convert.ToInt32(Eval("StockQuantity")) == 0 ? "inv-badge inv-out-stock" : "stock-badge-yellow" %>'>
                                                <%# Convert.ToInt32(Eval("StockQuantity")) == 0 ? "Out of Stock" : Eval("StockQuantity") + " Left" %>
                                            </span>
                                        </div>
                                    </ItemTemplate>
                                </asp:Repeater>
                                <asp:PlaceHolder ID="phNoLowStock" runat="server" Visible="false">
                                    <div class="text-muted small py-3">All active products have healthy stock levels.</div>
                                </asp:PlaceHolder>
                            </div>
                        </div>

                        <!-- Recent Stock Transactions -->
                        <div class="col-lg-6">
                            <div class="section-box h-100">
                                <div class="section-header d-flex justify-content-between align-items-center">
                                    <div>
                                        <h4>Recent Stock Transactions</h4>
                                        <p class="text-muted mb-0" style="font-size: 13px;">Latest inventory movements</p>
                                    </div>
                                    <a href="StockManagement.aspx" class="text-decoration-none small fw-bold">View Ledger →</a>
                                </div>
                                <div class="table-responsive">
                                    <table class="table table-sm mb-0 align-middle">
                                        <thead>
                                            <tr>
                                                <th>Product</th>
                                                <th>Type</th>
                                                <th class="text-end">Qty</th>
                                                <th>Date</th>
                                            </tr>
                                        </thead>
                                        <tbody>
                                            <asp:Repeater ID="rptRecentTx" runat="server">
                                                <ItemTemplate>
                                                    <tr>
                                                        <td class="fw-semibold"><%# Server.HtmlEncode(Eval("ProductName").ToString()) %></td>
                                                        <td><span class="badge bg-light text-dark border"><%# Server.HtmlEncode(Eval("TransactionType").ToString()) %></span></td>
                                                        <td class='<%# Convert.ToInt32(Eval("Quantity")) >= 0 ? "text-end fw-bold text-success" : "text-end fw-bold text-danger" %>'>
                                                            <%# Convert.ToInt32(Eval("Quantity")) >= 0 ? "+" + Eval("Quantity") : Eval("Quantity").ToString() %>
                                                        </td>
                                                        <td class="text-muted small"><%# Convert.ToDateTime(Eval("TransactionDate")).ToString("dd MMM HH:mm") %></td>
                                                    </tr>
                                                </ItemTemplate>
                                            </asp:Repeater>
                                            <asp:PlaceHolder ID="phNoTx" runat="server" Visible="false">
                                                <tr><td colspan="4" class="text-center text-muted py-3">No stock transactions recorded yet.</td></tr>
                                            </asp:PlaceHolder>
                                        </tbody>
                                    </table>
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
