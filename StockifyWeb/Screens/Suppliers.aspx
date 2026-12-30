<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="Suppliers.aspx.cs" Inherits="StockifyWeb.Suppliers" %>
<%@ Register Src="~/Screens/Sidebar.ascx" TagPrefix="uc" TagName="Sidebar" %>
<%@ Register Src="~/Screens/Topbar.ascx" TagPrefix="uc" TagName="Topbar" %>

<!DOCTYPE html>
<html lang="en">
<head runat="server">
    <meta charset="utf-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />
    <title>Suppliers - Stockify</title>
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
                            <h1 class="fw-bold mb-1">Suppliers</h1>
                            <p class="text-muted mb-0"><asp:Literal ID="litSubtitle" runat="server" Text="0 active vendors · ₹0.00 outstanding" /></p>
                        </div>
                        <button type="button" onclick="window.location.href='AddSupplier.aspx';" class="btn btn-outline-dark rounded-pill fw-bold px-4 bg-white" style="border-width: 1.5px; background-color: #e0e7ff !important; color: #1e1b4b; border-color: #1e1b4b;">
                            <i class="bi bi-plus-lg me-1"></i> Add Supplier
                        </button>
                    </div>

                    <asp:Label ID="lblMessage" runat="server" Visible="false"></asp:Label>

                    <div class="row g-4">
                        <!-- LEFT COLUMN: Supplier List -->
                        <div class="col-lg-8">
                            <div class="section-box h-100 p-0 overflow-hidden border-dark rounded-4" style="border-width: 1px;">
                                <div class="d-flex justify-content-between align-items-center p-4 border-bottom border-dark">
                                    <h3 class="fw-bold mb-0 fs-4">Supplier list</h3>
                                    <div class="d-flex gap-2">
                                        <div class="search-bar bg-white border-dark rounded-pill" style="border-width: 1px; width: 250px; padding: 6px 15px;">
                                            <i class="bi bi-search text-dark"></i>
                                            <asp:TextBox ID="txtSearch" runat="server" CssClass="text-dark bg-transparent border-0 w-100" style="outline:none;" placeholder="Search Suppliers..."></asp:TextBox>
                                        </div>
                                        <asp:Button ID="btnSearch" runat="server" Text="Search" CssClass="btn btn-dark rounded-pill px-3" OnClick="btnSearch_Click" CausesValidation="false" />
                                    </div>
                                </div>

                                <div class="table-responsive">
                                    <table class="table table-hover mb-0 align-middle supplier-table">
                                        <thead>
                                            <tr>
                                                <th class="ps-4">Supplier</th>
                                                <th>Contact</th>
                                                <th>Purchases</th>
                                                <th>Outstanding</th>
                                                <th>Status</th>
                                                <th class="text-center">Actions</th>
                                            </tr>
                                        </thead>
                                        <tbody>
                                            <asp:Repeater ID="rptSuppliers" runat="server" OnItemCommand="rptSuppliers_ItemCommand">
                                                <ItemTemplate>
                                                    <tr class='<%# Convert.ToInt32(Eval("SupplierID")) == SelectedSupplierId ? "table-active" : "" %>'>
                                                        <td class="ps-4">
                                                            <asp:LinkButton ID="btnSelect" runat="server" CommandName="SelectSupplier" CommandArgument='<%# Eval("SupplierID") %>' CssClass="text-decoration-none text-dark d-block" CausesValidation="false">
                                                                <div class="fw-bold text-dark fs-6"><%# Server.HtmlEncode(Eval("SupplierName").ToString()) %></div>
                                                                <div class="text-muted small">SUP-<%# Eval("SupplierID") %> · <%# Server.HtmlEncode(Eval("Address").ToString()) %></div>
                                                            </asp:LinkButton>
                                                        </td>
                                                        <td>
                                                            <div class="fw-bold text-dark"><%# Server.HtmlEncode(Eval("ContactPerson").ToString()) %></div>
                                                            <div class="text-muted small"><%# Server.HtmlEncode(Eval("Phone").ToString()) %></div>
                                                        </td>
                                                        <td class="fw-bold text-dark fs-6">₹<%# Convert.ToDecimal(Eval("TotalPurchased")).ToString("N2") %></td>
                                                        <td class="fw-bold text-danger fs-6">₹<%# Convert.ToDecimal(Eval("CurrentBalance")).ToString("N2") %></td>
                                                        <td>
                                                            <span class='<%# Eval("Status").ToString() == "Active" ? "sup-badge sup-active" : "sup-badge sup-hold" %>'>
                                                                <%# Server.HtmlEncode(Eval("Status").ToString()) %>
                                                            </span>
                                                        </td>
                                                        <td class="text-center">
                                                            <a href='AddSupplier.aspx?id=<%# Eval("SupplierID") %>' class="text-dark me-2" title="Edit"><i class="bi bi-pencil-square"></i></a>
                                                            <asp:LinkButton ID="btnDelete" runat="server" CommandName="DeleteSupplier" CommandArgument='<%# Eval("SupplierID") %>' CssClass="text-danger" CausesValidation="false" OnClientClick="return confirm('Delete this supplier?');" ToolTip="Delete">
                                                                <i class="bi bi-trash"></i>
                                                            </asp:LinkButton>
                                                        </td>
                                                    </tr>
                                                </ItemTemplate>
                                            </asp:Repeater>
                                            <asp:PlaceHolder ID="phNoSuppliers" runat="server" Visible="false">
                                                <tr><td colspan="6" class="text-center text-muted py-4">No suppliers found.</td></tr>
                                            </asp:PlaceHolder>
                                        </tbody>
                                    </table>
                                </div>
                            </div>
                        </div>

                        <!-- RIGHT COLUMN: History & Outstanding -->
                        <div class="col-lg-4">
                            <!-- Purchase History -->
                            <div class="section-box mb-4 p-4 border-dark rounded-4" style="border-width: 1px;">
                                <h3 class="fw-bold mb-1 fs-4">Purchase history</h3>
                                <p class="text-muted small mb-3"><asp:Literal ID="litHistoryTitle" runat="server" Text="Recent purchase orders" /></p>

                                <div class="d-flex flex-column gap-3">
                                    <asp:Repeater ID="rptPurchaseHistory" runat="server">
                                        <ItemTemplate>
                                            <div class="d-flex justify-content-between border-bottom pb-2">
                                                <div>
                                                    <div class="fw-bold text-dark small"><%# Server.HtmlEncode(Eval("SupplierName").ToString()) %></div>
                                                    <div class="text-muted" style="font-size: 11px;"><%# Eval("PONumber") %> · <%# Convert.ToDateTime(Eval("PurchaseDate")).ToString("dd MMM yyyy") %> · <%# Eval("ItemQty") %> items</div>
                                                </div>
                                                <div class="text-end">
                                                    <div class="fw-bold text-dark small">₹<%# Convert.ToDecimal(Eval("TotalAmount")).ToString("N2") %></div>
                                                    <span class='<%# Eval("Status").ToString() == "Received" ? "pur-badge badge-received" : "pur-badge badge-pending" %>' style="font-size: 10px; padding: 2px 8px;"><%# Eval("Status") %></span>
                                                </div>
                                            </div>
                                        </ItemTemplate>
                                    </asp:Repeater>
                                    <asp:PlaceHolder ID="phNoHistory" runat="server" Visible="false">
                                        <div class="text-muted small">No purchase orders found.</div>
                                    </asp:PlaceHolder>
                                </div>
                            </div>

                            <!-- Outstanding Payments & Settle -->
                            <div class="section-box p-4 border-dark rounded-4" style="border-width: 1px;">
                                <h3 class="fw-bold mb-3 fs-4">Outstanding payments</h3>

                                <div class="d-flex flex-column gap-2 mb-3">
                                    <asp:Repeater ID="rptOutstanding" runat="server">
                                        <ItemTemplate>
                                            <div class="d-flex justify-content-between border border-dark rounded p-2">
                                                <div class="fw-bold text-dark" style="font-size: 12px;"><%# Server.HtmlEncode(Eval("SupplierName").ToString()) %></div>
                                                <div class="fw-bold text-danger" style="font-size: 12px;">₹<%# Convert.ToDecimal(Eval("CurrentBalance")).ToString("N2") %></div>
                                            </div>
                                        </ItemTemplate>
                                    </asp:Repeater>
                                    <asp:PlaceHolder ID="phNoOut" runat="server" Visible="false">
                                        <div class="text-muted small">No pending supplier balances.</div>
                                    </asp:PlaceHolder>
                                </div>

                                <div class="border-top pt-3 mt-2">
                                    <label class="form-label fw-bold small">Settle Supplier Balance</label>
                                    <asp:DropDownList ID="ddlSettleSupplier" runat="server" CssClass="form-select form-select-sm rounded-pill border-dark mb-2"></asp:DropDownList>
                                    <asp:TextBox ID="txtSettleAmount" runat="server" CssClass="form-control form-control-sm rounded-pill border-dark mb-2 px-3" placeholder="Amount to settle (₹)"></asp:TextBox>
                                    <asp:LinkButton ID="btnSettlePayment" runat="server" CssClass="btn w-100 fw-bold border-dark rounded-pill py-2 bg-white" style="border-width: 1.5px; color: #0f172a;" OnClick="btnSettlePayment_Click" CausesValidation="false">
                                        Settle Payment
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
