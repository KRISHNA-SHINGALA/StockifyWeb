<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="Categories.aspx.cs" Inherits="StockifyWeb.Categories" %>
<%@ Register Src="~/Screens/Sidebar.ascx" TagPrefix="uc" TagName="Sidebar" %>
<%@ Register Src="~/Screens/Topbar.ascx" TagPrefix="uc" TagName="Topbar" %>

<!DOCTYPE html>
<html lang="en">
<head runat="server">
    <meta charset="utf-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />
    <title>Categories - Stockify</title>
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
                            <h1 class="fw-bold mb-1">Category Management</h1>
                            <p class="text-muted mb-0">Organize your product catalogue into structured categories</p>
                        </div>
                        <a href="Products.aspx" class="btn btn-outline-dark rounded-pill fw-bold px-4 bg-white" style="border-width:1.5px;">
                            <i class="bi bi-box me-1"></i> Manage Products
                        </a>
                    </div>

                    <asp:Label ID="lblMessage" runat="server" Visible="false"></asp:Label>

                    <div class="row g-4">
                        <!-- Category List -->
                        <div class="col-lg-8">
                            <div class="section-box p-0 overflow-hidden">
                                <div class="d-flex justify-content-between align-items-center p-4 border-bottom">
                                    <h3 class="fw-bold mb-0 fs-4">All Categories</h3>
                                    <div class="d-flex gap-2">
                                        <div class="search-bar bg-white border-dark rounded-pill" style="border-width:1px; width:240px; padding:6px 15px;">
                                            <i class="bi bi-search text-dark"></i>
                                            <asp:TextBox ID="txtSearch" runat="server" CssClass="text-dark bg-transparent border-0 w-100" style="outline:none;" placeholder="Search categories..."></asp:TextBox>
                                        </div>
                                        <asp:Button ID="btnSearch" runat="server" Text="Filter" CssClass="btn btn-dark rounded-pill px-3" OnClick="btnSearch_Click" CausesValidation="false" />
                                    </div>
                                </div>
                                <div class="table-responsive">
                                    <table class="table table-hover mb-0 align-middle">
                                        <thead>
                                            <tr>
                                                <th class="ps-4">Category</th>
                                                <th>Description</th>
                                                <th class="text-center">Products</th>
                                                <th class="text-center">Actions</th>
                                            </tr>
                                        </thead>
                                        <tbody>
                                            <asp:Repeater ID="rptCategories" runat="server" OnItemCommand="rptCategories_ItemCommand">
                                                <ItemTemplate>
                                                    <tr>
                                                        <td class="ps-4 fw-bold text-dark"><%# Server.HtmlEncode(Eval("CategoryName").ToString()) %></td>
                                                        <td class="text-muted small"><%# Server.HtmlEncode(Eval("Description").ToString()) %></td>
                                                        <td class="text-center"><span class="badge bg-light text-dark border"><%# Eval("ProductCount") %></span></td>
                                                        <td class="text-center">
                                                            <asp:LinkButton ID="btnEdit" runat="server" CommandName="EditCat" CommandArgument='<%# Eval("CategoryID") %>' CssClass="text-dark me-2" CausesValidation="false" ToolTip="Edit">
                                                                <i class="bi bi-pencil-square"></i>
                                                            </asp:LinkButton>
                                                            <asp:LinkButton ID="btnDelete" runat="server" CommandName="DeleteCat" CommandArgument='<%# Eval("CategoryID") %>' CssClass="text-danger" CausesValidation="false" OnClientClick="return confirm('Delete this category?');" ToolTip="Delete">
                                                                <i class="bi bi-trash"></i>
                                                            </asp:LinkButton>
                                                        </td>
                                                    </tr>
                                                </ItemTemplate>
                                            </asp:Repeater>
                                            <asp:PlaceHolder ID="phNoCategories" runat="server" Visible="false">
                                                <tr><td colspan="4" class="text-center text-muted py-4">No categories found.</td></tr>
                                            </asp:PlaceHolder>
                                        </tbody>
                                    </table>
                                </div>
                            </div>
                        </div>

                        <!-- Add / Edit Form -->
                        <div class="col-lg-4">
                            <div class="section-box p-4">
                                <h3 class="fw-bold mb-1 fs-4"><asp:Literal ID="litFormTitle" runat="server" Text="Add Category" /></h3>
                                <p class="text-muted small mb-4">Create or update a product category</p>

                                <asp:HiddenField ID="hfCategoryId" runat="server" Value="0" />

                                <div class="mb-3">
                                    <label class="form-label fw-bold small text-dark">Category Name *</label>
                                    <asp:TextBox ID="txtCategoryName" runat="server" CssClass="form-control rounded-pill border-dark px-3" placeholder="e.g. Beverages"></asp:TextBox>
                                    <asp:RequiredFieldValidator ID="rfvCatName" runat="server" ControlToValidate="txtCategoryName" ErrorMessage="Category name is required!" ForeColor="Red" Display="Dynamic" CssClass="small" />
                                </div>

                                <div class="mb-4">
                                    <label class="form-label fw-bold small text-dark">Description</label>
                                    <asp:TextBox ID="txtDescription" runat="server" TextMode="MultiLine" Rows="3" CssClass="form-control rounded-3 border-dark" placeholder="Short description..."></asp:TextBox>
                                </div>

                                <div class="d-flex gap-2">
                                    <asp:LinkButton ID="btnSave" runat="server" CssClass="btn btn-new-bill flex-grow-1 justify-content-center" OnClick="btnSave_Click">
                                        <i class="bi bi-save me-1"></i> Save Category
                                    </asp:LinkButton>
                                    <asp:Button ID="btnCancelEdit" runat="server" Text="Reset" CssClass="btn btn-outline-dark rounded-pill" OnClick="btnCancelEdit_Click" CausesValidation="false" />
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
