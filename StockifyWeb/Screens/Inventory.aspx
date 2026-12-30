<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="Inventory.aspx.cs" Inherits="StockifyWeb.Inventory" %>
<%@ Register Src="~/Screens/Sidebar.ascx" TagPrefix="uc" TagName="Sidebar" %>
<%@ Register Src="~/Screens/Topbar.ascx" TagPrefix="uc" TagName="Topbar" %>

<!DOCTYPE html>
<html lang="en">
<head runat="server">
    <meta charset="utf-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />
    <title>Inventory - Stockify</title>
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
                            <h1>Inventory</h1>
                            <p><asp:Literal ID="litSubtitle" runat="server" Text="0 products tracked across 0 categories" /></p>
                        </div>
                        <div class="d-flex gap-2">
                            <a href="StockManagement.aspx" class="btn btn-outline-dark rounded-pill fw-bold px-3 bg-white">
                                <i class="bi bi-arrow-left-right me-1"></i> Stock Adjust
                            </a>
                            <button type="button" onclick="window.location.href='Products.aspx';" class="btn btn-new-bill">
                                <i class="bi bi-plus-lg"></i> Add Product
                            </button>
                        </div>
                    </div>

                    <asp:Label ID="lblMessage" runat="server" Visible="false"></asp:Label>

                    <!-- Filter Section -->
                    <div class="d-flex flex-wrap gap-3 mb-4 align-items-center">
                        <div class="search-bar flex-grow-1" style="max-width: 420px; background-color: #e2e8f0; border-color: #cbd5e1;">
                            <i class="bi bi-search text-dark"></i>
                            <asp:TextBox ID="txtSearch" runat="server" CssClass="text-dark fw-medium bg-transparent border-0 w-100" style="outline:none;" placeholder="Search product name, brand, or code..."></asp:TextBox>
                        </div>

                        <asp:DropDownList ID="ddlCategoryFilter" runat="server" CssClass="form-select custom-filter-select w-auto fw-bold rounded-pill border-dark" AutoPostBack="true" OnSelectedIndexChanged="FilterChanged"></asp:DropDownList>

                        <asp:DropDownList ID="ddlStockStatus" runat="server" CssClass="form-select custom-filter-select w-auto fw-bold rounded-pill border-dark" AutoPostBack="true" OnSelectedIndexChanged="FilterChanged">
                            <asp:ListItem Text="All Stock Status" Value=""></asp:ListItem>
                            <asp:ListItem Text="In Stock" Value="InStock"></asp:ListItem>
                            <asp:ListItem Text="Low Stock" Value="LowStock"></asp:ListItem>
                            <asp:ListItem Text="Out of Stock" Value="OutOfStock"></asp:ListItem>
                        </asp:DropDownList>

                        <asp:Button ID="btnSearch" runat="server" Text="Search" CssClass="btn btn-dark rounded-pill px-4 fw-bold" OnClick="FilterChanged" CausesValidation="false" />
                    </div>

                    <!-- Selected Product Quick Details Panel -->
                    <asp:Panel ID="pnlDetails" runat="server" Visible="false" CssClass="section-box mb-4 p-4 border-dark">
                        <div class="d-flex justify-content-between align-items-start mb-2">
                            <div>
                                <h4 class="fw-bold mb-1"><asp:Literal ID="litDetailName" runat="server" /></h4>
                                <div class="text-muted small"><asp:Literal ID="litDetailMeta" runat="server" /></div>
                            </div>
                            <asp:LinkButton ID="btnCloseDetails" runat="server" CssClass="btn btn-sm btn-outline-secondary rounded-pill" OnClick="btnCloseDetails_Click" CausesValidation="false">Close</asp:LinkButton>
                        </div>
                        <p class="mb-2 text-dark small"><asp:Literal ID="litDetailDesc" runat="server" /></p>
                        <div class="d-flex flex-wrap gap-4 small fw-semibold">
                            <span>Purchase: ₹<asp:Literal ID="litDetailPurchase" runat="server" /></span>
                            <span>Selling: ₹<asp:Literal ID="litDetailSelling" runat="server" /></span>
                            <span>Current Stock: <asp:Literal ID="litDetailStock" runat="server" /></span>
                            <span>Min Stock: <asp:Literal ID="litDetailMin" runat="server" /></span>
                            <span>GST: <asp:Literal ID="litDetailGst" runat="server" />%</span>
                        </div>
                    </asp:Panel>

                    <!-- Inventory Table -->
                    <div class="section-box p-0 overflow-hidden">
                        <div class="table-responsive">
                            <table class="table table-hover mb-0 align-middle inventory-table">
                                <thead>
                                    <tr>
                                        <th>Product</th>
                                        <th>Category</th>
                                        <th>Code / SKU</th>
                                        <th>Purchase</th>
                                        <th>Selling</th>
                                        <th>Qty</th>
                                        <th>Status</th>
                                        <th class="text-center">Actions</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <asp:Repeater ID="rptProducts" runat="server" OnItemCommand="rptProducts_ItemCommand">
                                        <ItemTemplate>
                                            <tr>
                                                <td>
                                                    <div class="fw-bold text-dark"><%# Server.HtmlEncode(Eval("ProductName").ToString()) %></div>
                                                    <div class="text-muted small"><%# Server.HtmlEncode(Eval("BrandName").ToString()) %> · <%# Server.HtmlEncode(Eval("Unit").ToString()) %></div>
                                                </td>
                                                <td class="fw-bold"><%# Server.HtmlEncode(Eval("CategoryName").ToString()) %></td>
                                                <td><%# Server.HtmlEncode(Eval("BarcodeSKU").ToString()) %></td>
                                                <td>₹<%# Convert.ToDecimal(Eval("PurchasePrice")).ToString("N2") %></td>
                                                <td>₹<%# Convert.ToDecimal(Eval("SellingPrice")).ToString("N2") %></td>
                                                <td class="fw-bold"><%# Eval("StockQuantity") %></td>
                                                <td>
                                                    <span class='<%# GetStatusClass(Convert.ToInt32(Eval("StockQuantity")), Convert.ToInt32(Eval("MinimumStock"))) %>'>
                                                        <%# GetStatusText(Convert.ToInt32(Eval("StockQuantity")), Convert.ToInt32(Eval("MinimumStock"))) %>
                                                    </span>
                                                </td>
                                                <td class="text-center action-icons">
                                                    <asp:LinkButton ID="btnView" runat="server" CommandName="ViewProduct" CommandArgument='<%# Eval("ProductID") %>' CssClass="text-primary me-2" CausesValidation="false" ToolTip="View Details">
                                                        <i class="bi bi-eye"></i>
                                                    </asp:LinkButton>
                                                    <a href='Products.aspx?id=<%# Eval("ProductID") %>' class="text-dark me-2" title="Edit Product"><i class="bi bi-pencil-square"></i></a>
                                                    <a href='StockManagement.aspx?productId=<%# Eval("ProductID") %>' class="text-success me-2" title="Update Stock"><i class="bi bi-plus-slash-minus"></i></a>
                                                    <asp:LinkButton ID="btnDelete" runat="server" CommandName="DeleteProduct" CommandArgument='<%# Eval("ProductID") %>' CssClass="text-danger" CausesValidation="false" OnClientClick="return confirm('Are you sure you want to delete this product?');" ToolTip="Delete">
                                                        <i class="bi bi-trash"></i>
                                                    </asp:LinkButton>
                                                </td>
                                            </tr>
                                        </ItemTemplate>
                                    </asp:Repeater>
                                    <asp:PlaceHolder ID="phNoProducts" runat="server" Visible="false">
                                        <tr><td colspan="8" class="text-center text-muted py-4">No products matched your filter criteria.</td></tr>
                                    </asp:PlaceHolder>
                                </tbody>
                            </table>
                        </div>
                    </div>

                </div>
            </main>
        </div>
    </form>
</body>
</html>
