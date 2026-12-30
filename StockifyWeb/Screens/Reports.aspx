<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="Reports.aspx.cs" Inherits="StockifyWeb.Reports" %>
<%@ Register Src="~/Screens/Sidebar.ascx" TagPrefix="uc" TagName="Sidebar" %>
<%@ Register Src="~/Screens/Topbar.ascx" TagPrefix="uc" TagName="Topbar" %>

<!DOCTYPE html>
<html lang="en">
<head runat="server">
    <meta charset="utf-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />
    <title>Business Reports - Stockify</title>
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
                            <h1 class="fw-bold mb-1" style="font-size: 32px;">Business Reports</h1>
                            <p class="text-muted mb-0" style="font-size: 15px;">Live financial statements, sales, purchases, stock &amp; payment analytics.</p>
                        </div>
                        <button type="button" onclick="window.print();" class="btn btn-outline-dark rounded-pill fw-bold px-4 bg-white">
                            <i class="bi bi-printer me-1"></i> Print Report
                        </button>
                    </div>

                    <asp:Label ID="lblMessage" runat="server" Visible="false"></asp:Label>

                    <!-- Top KPI Cards -->
                    <div class="row g-4 mb-4">
                        <div class="col-md-6 col-lg-3">
                            <div class="summary-card shadow-sm" style="border-width: 1.5px; padding: 22px;">
                                <div class="d-flex justify-content-between align-items-start">
                                    <div class="summary-title text-muted mb-2">TOTAL REVENUE</div>
                                    <div class="summary-icon" style="background-color: #102A43; color: white; width: 35px; height: 35px; font-size: 16px;"><i class="bi bi-wallet2"></i></div>
                                </div>
                                <div class="summary-value" style="font-size: 28px;">₹<asp:Literal ID="litTotalRevenue" runat="server" Text="0.00" /></div>
                                <div class="mt-2 small text-muted">Total billed sales</div>
                            </div>
                        </div>

                        <div class="col-md-6 col-lg-3">
                            <div class="summary-card shadow-sm" style="border-width: 1.5px; padding: 22px;">
                                <div class="d-flex justify-content-between align-items-start">
                                    <div class="summary-title text-muted mb-2">EST. GROSS PROFIT</div>
                                    <div class="summary-icon" style="background-color: #00A896; color: white; width: 35px; height: 35px; font-size: 16px;"><i class="bi bi-piggy-bank"></i></div>
                                </div>
                                <div class="summary-value" style="font-size: 28px;">₹<asp:Literal ID="litGrossProfit" runat="server" Text="0.00" /></div>
                                <div class="mt-2 small text-muted">Sales margin after discounts</div>
                            </div>
                        </div>

                        <div class="col-md-6 col-lg-3">
                            <div class="summary-card shadow-sm" style="border-width: 1.5px; padding: 22px;">
                                <div class="d-flex justify-content-between align-items-start">
                                    <div class="summary-title text-muted mb-2">TOTAL EXPENSES</div>
                                    <div class="summary-icon" style="background-color: #fee2e2; color: #dc2626; width: 35px; height: 35px; font-size: 16px;"><i class="bi bi-cash"></i></div>
                                </div>
                                <div class="summary-value" style="font-size: 28px;">₹<asp:Literal ID="litTotalExpenses" runat="server" Text="0.00" /></div>
                                <div class="mt-2 small text-muted">Rent, salaries, utilities</div>
                            </div>
                        </div>

                        <div class="col-md-6 col-lg-3">
                            <div class="summary-card shadow-sm" style="border-width: 1.5px; padding: 22px;">
                                <div class="d-flex justify-content-between align-items-start">
                                    <div class="summary-title text-muted mb-2">TOTAL BILLS</div>
                                    <div class="summary-icon" style="background-color: #334155; color: white; width: 35px; height: 35px; font-size: 16px;"><i class="bi bi-receipt"></i></div>
                                </div>
                                <div class="summary-value" style="font-size: 28px;"><asp:Literal ID="litTotalBills" runat="server" Text="0" /></div>
                                <div class="mt-2 small fw-bold text-dark">Avg. ₹<asp:Literal ID="litAvgBill" runat="server" Text="0.00" />/bill</div>
                            </div>
                        </div>
                    </div>

                    <!-- Report Filter & Viewer -->
                    <div class="section-box p-4 mb-4">
                        <div class="row g-3 align-items-end">
                            <div class="col-md-4">
                                <label class="form-label fw-bold small">Select Report Type</label>
                                <asp:DropDownList ID="ddlReportType" runat="server" CssClass="form-select rounded-pill border-dark" AutoPostBack="true" OnSelectedIndexChanged="btnRunReport_Click">
                                    <asp:ListItem Text="1. Daily Sales Report" Value="DailySales"></asp:ListItem>
                                    <asp:ListItem Text="2. Monthly Sales Report" Value="MonthlySales"></asp:ListItem>
                                    <asp:ListItem Text="3. Purchase Report" Value="Purchases"></asp:ListItem>
                                    <asp:ListItem Text="4. Customer Report" Value="Customers"></asp:ListItem>
                                    <asp:ListItem Text="5. Supplier Report" Value="Suppliers"></asp:ListItem>
                                    <asp:ListItem Text="6. Stock Report" Value="Stock"></asp:ListItem>
                                    <asp:ListItem Text="7. Low Stock Report" Value="LowStock"></asp:ListItem>
                                    <asp:ListItem Text="8. Payment Report" Value="Payments"></asp:ListItem>
                                    <asp:ListItem Text="9. Pending Payment Report" Value="PendingPayments"></asp:ListItem>
                                </asp:DropDownList>
                            </div>
                            <div class="col-md-3">
                                <label class="form-label fw-bold small">From Date</label>
                                <asp:TextBox ID="txtFromDate" runat="server" TextMode="Date" CssClass="form-control rounded-pill border-dark"></asp:TextBox>
                            </div>
                            <div class="col-md-3">
                                <label class="form-label fw-bold small">To Date</label>
                                <asp:TextBox ID="txtToDate" runat="server" TextMode="Date" CssClass="form-control rounded-pill border-dark"></asp:TextBox>
                            </div>
                            <div class="col-md-2">
                                <asp:Button ID="btnRunReport" runat="server" Text="Generate" CssClass="btn btn-new-bill w-100 justify-content-center" OnClick="btnRunReport_Click" CausesValidation="false" />
                            </div>
                        </div>
                    </div>

                    <!-- Report Output Table -->
                    <div class="section-box p-0 overflow-hidden">
                        <div class="d-flex justify-content-between align-items-center p-4 border-bottom bg-light">
                            <div>
                                <h3 class="fw-bold mb-0 fs-5"><asp:Literal ID="litReportTitle" runat="server" Text="Report" /></h3>
                                <div class="text-muted small"><asp:Literal ID="litReportSummary" runat="server" /></div>
                            </div>
                        </div>
                        <div class="table-responsive">
                            <asp:GridView ID="gvReport" runat="server" CssClass="table table-hover mb-0 align-middle" AutoGenerateColumns="true" GridLines="None" EmptyDataText="No records found for this report criteria.">
                                <HeaderStyle CssClass="table-light fw-bold" />
                            </asp:GridView>
                        </div>
                    </div>
                </div>
            </main>
        </div>
    </form>
</body>
</html>
