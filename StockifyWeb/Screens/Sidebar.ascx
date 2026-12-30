<%@ Control Language="C#" AutoEventWireup="true" CodeBehind="Sidebar.ascx.cs" Inherits="StockifyWeb.Sidebar" %>


<aside class="sidebar">
    <div class="sidebar-brand">
        <img src='<%= ResolveUrl("~/Images/Stockify_white.png") %>' alt="Logo" />
        <div>
            <div class="brand-title">Stockify</div>
            <div class="brand-subtitle">Shop Management<br />Suite</div>
        </div>
    </div>

    <div class="sidebar-menu">
        <div class="menu-label">Main Menu</div>

        <a href='<%= ResolveUrl("~/Screens/Dashboard.aspx") %>' class='nav-link <%= Request.Url.AbsolutePath.ToLower().Contains("dashboard") ? "active" : "" %>'>
            <i class="bi bi-grid-1x2"></i> Dashboard
        </a>
        <a href='<%= ResolveUrl("~/Screens/Inventory.aspx") %>' class='nav-link <%= Request.Url.AbsolutePath.ToLower().Contains("inventory") ? "active" : "" %>'>
            <i class="bi bi-clipboard-check"></i> Inventory
        </a>
        <a href='<%= ResolveUrl("~/Screens/Products.aspx") %>' class='nav-link <%= Request.Url.AbsolutePath.ToLower().Contains("products") ? "active" : "" %>'>
            <i class="bi bi-box"></i> Products
        </a>
        <a href='<%= ResolveUrl("~/Screens/Categories.aspx") %>' class='nav-link <%= Request.Url.AbsolutePath.ToLower().Contains("categories") ? "active" : "" %>'>
            <i class="bi bi-tags"></i> Categories
        </a>
        <a href='<%= ResolveUrl("~/Screens/StockManagement.aspx") %>' class='nav-link <%= Request.Url.AbsolutePath.ToLower().Contains("stockmanagement") ? "active" : "" %>'>
            <i class="bi bi-arrow-left-right"></i> Stock Ledger
        </a>
        <a href='<%= ResolveUrl("~/Screens/Billing.aspx") %>' class='nav-link <%= Request.Url.AbsolutePath.ToLower().Contains("billing") || Request.Url.AbsolutePath.ToLower().Contains("invoicedetails") ? "active" : "" %>'>
            <i class="bi bi-receipt"></i> Billing
        </a>
        <a href='<%= ResolveUrl("~/Screens/Payments.aspx") %>' class='nav-link <%= Request.Url.AbsolutePath.ToLower().Contains("payments") ? "active" : "" %>'>
            <i class="bi bi-credit-card"></i> Payments
        </a>
        <a href='<%= ResolveUrl("~/Screens/Purchases.aspx") %>' class='nav-link <%= Request.Url.AbsolutePath.ToLower().Contains("purchases") ? "active" : "" %>'>
            <i class="bi bi-bag"></i> Purchases
        </a>
        <a href='<%= ResolveUrl("~/Screens/Suppliers.aspx") %>' class='nav-link <%= Request.Url.AbsolutePath.ToLower().Contains("supplier") ? "active" : "" %>'>
            <i class="bi bi-truck"></i> Supplier
        </a>
        <a href='<%= ResolveUrl("~/Screens/Customers.aspx") %>' class='nav-link <%= Request.Url.AbsolutePath.ToLower().Contains("customer") ? "active" : "" %>'>
            <i class="bi bi-people"></i> Customers
        </a>
        <asp:PlaceHolder ID="phAdminLinks" runat="server">
            <a href='<%= ResolveUrl("~/Screens/Employees.aspx") %>' class='nav-link <%= Request.Url.AbsolutePath.ToLower().Contains("employees") ? "active" : "" %>'>
                <i class="bi bi-person"></i> Employees
            </a>
            <a href='<%= ResolveUrl("~/Screens/Expenses.aspx") %>' class='nav-link <%= Request.Url.AbsolutePath.ToLower().Contains("expenses") ? "active" : "" %>'>
                <i class="bi bi-wallet2"></i> Expenses
            </a>
        </asp:PlaceHolder>
        <a href='<%= ResolveUrl("~/Screens/Reports.aspx") %>' class='nav-link <%= Request.Url.AbsolutePath.ToLower().Contains("report") ? "active" : "" %>'>
            <i class="bi bi-graph-up"></i> Report
        </a>
        <a href='<%= ResolveUrl("~/Screens/Settings.aspx") %>' class='nav-link <%= Request.Url.AbsolutePath.ToLower().Contains("setting") ? "active" : "" %>'>
            <i class="bi bi-gear"></i> Setting
        </a>

        <div style="margin-top: 20px;"></div>

        <asp:LinkButton ID="btnLogout" runat="server" CssClass="nav-link logout-link" OnClick="btnLogout_Click" CausesValidation="false">
            <i class="bi bi-box-arrow-right"></i> Logout
        </asp:LinkButton>
    </div>
</aside>
