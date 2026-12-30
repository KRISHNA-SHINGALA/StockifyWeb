<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="StockManagement.aspx.cs" Inherits="StockifyWeb.StockManagement" %>
<%@ Register Src="~/Screens/Sidebar.ascx" TagPrefix="uc" TagName="Sidebar" %>
<%@ Register Src="~/Screens/Topbar.ascx" TagPrefix="uc" TagName="Topbar" %>

<!DOCTYPE html>
<html lang="en">
<head runat="server">
    <meta charset="utf-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />
    <title>Stock Management - Stockify</title>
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
                            <h1 class="fw-bold mb-1">Stock Management</h1>
                            <p class="text-muted mb-0">Stock In, Stock Out, Adjustments, Low Stock Alerts &amp; Transaction Ledger</p>
                        </div>
                        <a href="Inventory.aspx" class="btn btn-outline-dark rounded-pill fw-bold px-4 bg-white" style="border-width:1.5px;">
                            <i class="bi bi-clipboard-check me-1"></i> Inventory List
                        </a>
                    </div>

                    <asp:Label ID="lblMessage" runat="server" Visible="false"></asp:Label>

                    <div class="row g-4 mb-4">
                        <!-- Low Stock Alerts & History -->
                        <div class="col-lg-8">
                            <!-- Low Stock Alerts -->
                            <div class="section-box mb-4 p-4">
                                <div class="d-flex justify-content-between align-items-center mb-3">
                                    <div>
                                        <h3 class="fw-bold mb-0 fs-5 text-danger"><i class="bi bi-exclamation-triangle me-1"></i> Low Stock Alerts</h3>
                                        <p class="text-muted small mb-0">Products at or below minimum reorder level</p>
                                    </div>
                                </div>
                                <div class="table-responsive">
                                    <table class="table table-sm align-middle mb-0">
                                        <thead>
                                            <tr>
                                                <th>Product</th>
                                                <th>Category</th>
                                                <th class="text-center">Available</th>
                                                <th class="text-center">Min Level</th>
                                                <th class="text-center">Quick Restock</th>
                                            </tr>
                                        </thead>
                                        <tbody>
                                            <asp:Repeater ID="rptLowStock" runat="server" OnItemCommand="rptLowStock_ItemCommand">
                                                <ItemTemplate>
                                                    <tr>
                                                        <td class="fw-bold"><%# Server.HtmlEncode(Eval("ProductName").ToString()) %></td>
                                                        <td><%# Server.HtmlEncode(Eval("Category").ToString()) %></td>
                                                        <td class="text-center">
                                                            <span class='<%# Convert.ToInt32(Eval("StockQuantity")) == 0 ? "inv-badge inv-out-stock" : "inv-badge inv-low-stock" %>'>
                                                                <%# Eval("StockQuantity") %>
                                                            </span>
                                                        </td>
                                                        <td class="text-center"><%# Eval("MinimumStock") %></td>
                                                        <td class="text-center">
                                                            <asp:LinkButton ID="btnSelectProd" runat="server" CommandName="SelectProd" CommandArgument='<%# Eval("ProductID") %>' CssClass="btn btn-sm btn-outline-dark rounded-pill px-3" CausesValidation="false">
                                                                Stock In
                                                            </asp:LinkButton>
                                                        </td>
                                                    </tr>
                                                </ItemTemplate>
                                            </asp:Repeater>
                                            <asp:PlaceHolder ID="phNoLow" runat="server" Visible="false">
                                                <tr><td colspan="5" class="text-center text-muted py-3">All products are sufficiently stocked.</td></tr>
                                            </asp:PlaceHolder>
                                        </tbody>
                                    </table>
                                </div>
                            </div>

                            <!-- Stock History -->
                            <div class="section-box p-0 overflow-hidden">
                                <div class="d-flex flex-wrap justify-content-between align-items-center p-4 border-bottom gap-2">
                                    <h3 class="fw-bold mb-0 fs-5">Stock Transaction History</h3>
                                    <div class="d-flex gap-2">
                                        <asp:DropDownList ID="ddlFilterType" runat="server" CssClass="form-select form-select-sm rounded-pill border-dark" AutoPostBack="true" OnSelectedIndexChanged="FilterChanged">
                                            <asp:ListItem Text="All Types" Value=""></asp:ListItem>
                                            <asp:ListItem Text="Purchase" Value="Purchase"></asp:ListItem>
                                            <asp:ListItem Text="Sale" Value="Sale"></asp:ListItem>
                                            <asp:ListItem Text="StockIn" Value="StockIn"></asp:ListItem>
                                            <asp:ListItem Text="StockOut" Value="StockOut"></asp:ListItem>
                                            <asp:ListItem Text="Adjustment" Value="Adjustment"></asp:ListItem>
                                        </asp:DropDownList>
                                    </div>
                                </div>
                                <div class="table-responsive">
                                    <table class="table table-hover mb-0 align-middle">
                                        <thead>
                                            <tr>
                                                <th class="ps-4">Date</th>
                                                <th>Product</th>
                                                <th>Type</th>
                                                <th class="text-end">Qty Change</th>
                                                <th>Remarks</th>
                                            </tr>
                                        </thead>
                                        <tbody>
                                            <asp:Repeater ID="rptHistory" runat="server">
                                                <ItemTemplate>
                                                    <tr>
                                                        <td class="ps-4 small text-muted"><%# Convert.ToDateTime(Eval("TransactionDate")).ToString("dd MMM yyyy hh:mm tt") %></td>
                                                        <td class="fw-semibold"><%# Server.HtmlEncode(Eval("ProductName").ToString()) %></td>
                                                        <td><span class="badge bg-light text-dark border"><%# Server.HtmlEncode(Eval("TransactionType").ToString()) %></span></td>
                                                        <td class='<%# Convert.ToInt32(Eval("Quantity")) >= 0 ? "text-end fw-bold text-success" : "text-end fw-bold text-danger" %>'>
                                                            <%# Convert.ToInt32(Eval("Quantity")) >= 0 ? "+" + Eval("Quantity") : Eval("Quantity").ToString() %>
                                                        </td>
                                                        <td class="small text-muted"><%# Server.HtmlEncode(Eval("Remarks").ToString()) %></td>
                                                    </tr>
                                                </ItemTemplate>
                                            </asp:Repeater>
                                            <asp:PlaceHolder ID="phNoHistory" runat="server" Visible="false">
                                                <tr><td colspan="5" class="text-center text-muted py-4">No stock transactions found.</td></tr>
                                            </asp:PlaceHolder>
                                        </tbody>
                                    </table>
                                </div>
                            </div>
                        </div>

                        <!-- Stock Adjustment Form -->
                        <div class="col-lg-4">
                            <div class="section-box p-4">
                                <h3 class="fw-bold mb-1 fs-4">Update Stock</h3>
                                <p class="text-muted small mb-4">Stock In, Stock Out, or Manual Adjustment</p>

                                <div class="mb-3">
                                    <label class="form-label fw-bold small text-dark">Product *</label>
                                    <asp:DropDownList ID="ddlProduct" runat="server" CssClass="form-select rounded-pill border-dark" AutoPostBack="true" OnSelectedIndexChanged="ddlProduct_SelectedIndexChanged"></asp:DropDownList>
                                    <asp:RequiredFieldValidator ID="rfvProd" runat="server" ControlToValidate="ddlProduct" InitialValue="" ErrorMessage="Select a product!" ForeColor="Red" Display="Dynamic" CssClass="small" />
                                </div>

                                <div class="p-3 rounded bg-light border mb-3 small">
                                    Current Stock: <strong><asp:Literal ID="litCurrentStock" runat="server" Text="-" /></strong>
                                </div>

                                <div class="mb-3">
                                    <label class="form-label fw-bold small text-dark">Operation *</label>
                                    <asp:DropDownList ID="ddlTxType" runat="server" CssClass="form-select rounded-pill border-dark">
                                        <asp:ListItem Text="Stock In (Add Stock)" Value="StockIn"></asp:ListItem>
                                        <asp:ListItem Text="Stock Out (Damage / Loss / Return)" Value="StockOut"></asp:ListItem>
                                        <asp:ListItem Text="Adjustment (Set Exact Quantity)" Value="Adjustment"></asp:ListItem>
                                    </asp:DropDownList>
                                </div>

                                <div class="mb-3">
                                    <label class="form-label fw-bold small text-dark">Quantity *</label>
                                    <asp:TextBox ID="txtQty" runat="server" TextMode="Number" CssClass="form-control rounded-pill border-dark px-3" placeholder="Enter quantity"></asp:TextBox>
                                    <asp:RequiredFieldValidator ID="rfvQty" runat="server" ControlToValidate="txtQty" ErrorMessage="Quantity is required!" ForeColor="Red" Display="Dynamic" CssClass="small" />
                                    <asp:RangeValidator ID="rvQty" runat="server" ControlToValidate="txtQty" MinimumValue="0" MaximumValue="1000000" Type="Integer" ErrorMessage="Quantity cannot be negative!" ForeColor="Red" Display="Dynamic" CssClass="small" />
                                </div>

                                <div class="mb-4">
                                    <label class="form-label fw-bold small text-dark">Remarks *</label>
                                    <asp:TextBox ID="txtRemarks" runat="server" TextMode="MultiLine" Rows="2" CssClass="form-control rounded-3 border-dark" placeholder="Reason for stock update..."></asp:TextBox>
                                    <asp:RequiredFieldValidator ID="rfvRemarks" runat="server" ControlToValidate="txtRemarks" ErrorMessage="Remarks are required!" ForeColor="Red" Display="Dynamic" CssClass="small" />
                                </div>

                                <asp:LinkButton ID="btnUpdateStock" runat="server" CssClass="btn btn-new-bill w-100 justify-content-center" OnClick="btnUpdateStock_Click">
                                    <i class="bi bi-check-lg me-1"></i> Apply Stock Update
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
