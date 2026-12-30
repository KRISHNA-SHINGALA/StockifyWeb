<%@ Control Language="C#" AutoEventWireup="true" CodeBehind="Topbar.ascx.cs" Inherits="StockifyWeb.Topbar" %>

<header class="top-header">
    <asp:Panel ID="pnlTopSearch" runat="server" DefaultButton="btnTopSearch" CssClass="search-bar">
        <i class="bi bi-search text-muted"></i>
        <asp:TextBox ID="txtGlobalSearch" runat="server" CssClass="border-0 bg-transparent w-100" style="outline:none;" placeholder="Search Products, SKU..."></asp:TextBox>
        <asp:Button ID="btnTopSearch" runat="server" Text="Go" OnClick="btnTopSearch_Click" CausesValidation="false" style="display:none;" />
    </asp:Panel>
    <div class="header-actions">
        <a href='<%= ResolveUrl("~/Screens/StockManagement.aspx?filter=low") %>' class="position-relative text-decoration-none" title="Low Stock Alerts">
            <i class="bi bi-bell fs-5 text-dark"></i>
            <asp:Label ID="lblLowStockCount" runat="server" CssClass="position-absolute top-0 start-100 translate-middle badge rounded-pill bg-danger" style="font-size:10px;" Visible="false">0</asp:Label>
        </a>
        <div class="user-profile">
            <div class="user-avatar"><asp:Literal ID="litInitials" runat="server" Text="U" /></div>
            <div>
                <div class="fw-bold fs-6 text-dark lh-1"><asp:Literal ID="litUserName" runat="server" Text="Guest" /></div>
                <div class="text-muted" style="font-size:10px;"><asp:Literal ID="litUserRole" runat="server" Text="Staff" /></div>
            </div>
        </div>
    </div>
</header>
