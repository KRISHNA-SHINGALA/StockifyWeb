<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="Purchases.aspx.cs" Inherits="StockifyWeb.Purchases" %>
<%@ Register Src="~/Screens/Sidebar.ascx" TagPrefix="uc" TagName="Sidebar" %>
<%@ Register Src="~/Screens/Topbar.ascx" TagPrefix="uc" TagName="Topbar" %>

<!DOCTYPE html>
<html lang="en">
<head runat="server">
    <meta charset="utf-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />
    <title>Purchases - Stockify</title>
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
                            <h1 class="fw-bold mb-1">Purchases</h1>
                            <p class="text-muted mb-0">Record incoming stock with multiple products and keep supplier ledgers in sync</p>
                        </div>
                        <a href="Suppliers.aspx" class="btn btn-outline-dark rounded-pill fw-bold px-4 bg-white" style="border-width: 1.5px; background-color: #e0e7ff !important; color: #1e1b4b; border-color: #1e1b4b;">
                            <i class="bi bi-truck me-1"></i> View Suppliers
                        </a>
                    </div>

                    <asp:Label ID="lblMessage" runat="server" Visible="false"></asp:Label>

                    <!-- PURCHASE ENTRY SECTION -->
                    <div class="section-box mb-4 p-4 border-dark rounded-4" style="border-width: 1px;">
                        <h3 class="fw-bold mb-1 fs-4">Purchase entry</h3>
                        <p class="text-muted small mb-0">Purchase order #<asp:Literal ID="litNextPoNo" runat="server" /></p>
                    </div>

                    <div class="p-1 mb-5">
                        <div class="row g-4 mb-4">
                            <div class="col-md-3">
                                <label class="form-label text-dark fw-bold small">Supplier *</label>
                                <asp:DropDownList ID="ddlSupplier" runat="server" CssClass="form-select rounded-pill border-dark py-2 px-3"></asp:DropDownList>
                            </div>
                            <div class="col-md-3">
                                <label class="form-label text-dark fw-bold small">Supplier Invoice No</label>
                                <asp:TextBox ID="txtInvoiceNumber" runat="server" CssClass="form-control rounded-pill border-dark py-2 px-3" placeholder="e.g. INV-991"></asp:TextBox>
                            </div>
                            <div class="col-md-2">
                                <label class="form-label text-dark fw-bold small">Purchase Date *</label>
                                <asp:TextBox ID="txtPurchaseDate" runat="server" TextMode="Date" CssClass="form-control rounded-pill border-dark py-2 px-3"></asp:TextBox>
                            </div>
                            <div class="col-md-2">
                                <label class="form-label text-dark fw-bold small">Payment Status</label>
                                <asp:DropDownList ID="ddlPaymentStatus" runat="server" CssClass="form-select rounded-pill border-dark py-2 px-3">
                                    <asp:ListItem Text="Paid" Value="Paid"></asp:ListItem>
                                    <asp:ListItem Text="Pending" Value="Pending"></asp:ListItem>
                                </asp:DropDownList>
                            </div>
                            <div class="col-md-2">
                                <label class="form-label text-dark fw-bold small">Order Status</label>
                                <asp:DropDownList ID="ddlStatus" runat="server" CssClass="form-select rounded-pill border-dark py-2 px-3">
                                    <asp:ListItem Text="Received" Value="Received"></asp:ListItem>
                                    <asp:ListItem Text="Pending" Value="Pending"></asp:ListItem>
                                </asp:DropDownList>
                            </div>

                            <!-- Item Line Adder -->
                            <div class="col-md-4">
                                <label class="form-label text-dark fw-bold small">Product *</label>
                                <asp:DropDownList ID="ddlProduct" runat="server" CssClass="form-select rounded-pill border-dark py-2 px-3" AutoPostBack="true" OnSelectedIndexChanged="ddlProduct_SelectedIndexChanged"></asp:DropDownList>
                            </div>
                            <div class="col-md-2">
                                <label class="form-label text-dark fw-bold small">Quantity *</label>
                                <asp:TextBox ID="txtQuantity" runat="server" TextMode="Number" CssClass="form-control rounded-pill border-dark py-2 px-3" Text="1"></asp:TextBox>
                            </div>
                            <div class="col-md-2">
                                <label class="form-label text-dark fw-bold small">Cost Price (₹) *</label>
                                <asp:TextBox ID="txtCostPrice" runat="server" CssClass="form-control rounded-pill border-dark py-2 px-3" placeholder="0.00"></asp:TextBox>
                            </div>
                            <div class="col-md-2">
                                <label class="form-label text-dark fw-bold small">GST Slab</label>
                                <asp:DropDownList ID="ddlGstSlab" runat="server" CssClass="form-select rounded-pill border-dark py-2 px-3">
                                    <asp:ListItem Text="0% GST" Value="0"></asp:ListItem>
                                    <asp:ListItem Text="5% GST" Value="5"></asp:ListItem>
                                    <asp:ListItem Text="12% GST" Value="12"></asp:ListItem>
                                    <asp:ListItem Text="18% GST" Value="18"></asp:ListItem>
                                    <asp:ListItem Text="28% GST" Value="28"></asp:ListItem>
                                </asp:DropDownList>
                            </div>
                            <div class="col-md-2 d-flex align-items-end">
                                <asp:LinkButton ID="btnAddItem" runat="server" CssClass="btn btn-dark rounded-pill fw-bold w-100 py-2" OnClick="btnAddItem_Click" CausesValidation="false">
                                    <i class="bi bi-plus-lg"></i> Add Item
                                </asp:LinkButton>
                            </div>
                        </div>

                        <!-- Purchase Cart Table -->
                        <div class="section-box p-0 overflow-hidden mb-4">
                            <div class="p-3 border-bottom d-flex justify-content-between align-items-center bg-light">
                                <span class="fw-bold">Purchase Order Items</span>
                                <span class="fw-bold fs-5 text-dark">Total Amount: ₹<asp:Literal ID="litCartTotal" runat="server" Text="0.00" /></span>
                            </div>
                            <div class="table-responsive">
                                <table class="table mb-0 align-middle">
                                    <thead>
                                        <tr>
                                            <th class="ps-4">Product</th>
                                            <th class="text-center">Qty</th>
                                            <th class="text-end">Cost Price</th>
                                            <th class="text-center">GST %</th>
                                            <th class="text-end">Subtotal (incl. GST)</th>
                                            <th class="text-center">Remove</th>
                                        </tr>
                                    </thead>
                                    <tbody>
                                        <asp:Repeater ID="rptPoCart" runat="server" OnItemCommand="rptPoCart_ItemCommand">
                                            <ItemTemplate>
                                                <tr>
                                                    <td class="ps-4 fw-semibold"><%# Server.HtmlEncode(Eval("ProductName").ToString()) %></td>
                                                    <td class="text-center"><%# Eval("Quantity") %></td>
                                                    <td class="text-end">₹<%# Convert.ToDecimal(Eval("CostPrice")).ToString("N2") %></td>
                                                    <td class="text-center"><%# Eval("GSTSlab") %>%</td>
                                                    <td class="text-end fw-bold">₹<%# Convert.ToDecimal(Eval("SubTotal")).ToString("N2") %></td>
                                                    <td class="text-center">
                                                        <asp:LinkButton ID="btnRemoveItem" runat="server" CommandName="RemoveItem" CommandArgument='<%# Eval("ProductID") %>' CssClass="text-danger" CausesValidation="false">
                                                            <i class="bi bi-trash"></i>
                                                        </asp:LinkButton>
                                                    </td>
                                                </tr>
                                            </ItemTemplate>
                                        </asp:Repeater>
                                        <asp:PlaceHolder ID="phEmptyPoCart" runat="server" Visible="true">
                                            <tr><td colspan="6" class="text-center text-muted py-3 small">No items added yet. Select a product and click "Add Item" (or click Save Purchase Order directly for a single item).</td></tr>
                                        </asp:PlaceHolder>
                                    </tbody>
                                </table>
                            </div>
                        </div>

                        <!-- Form Buttons -->
                        <div class="d-flex gap-3">
                            <asp:LinkButton ID="btnAddPurchaseOrder" runat="server" CssClass="btn btn-outline-dark rounded-pill fw-bold px-4 py-2" style="background-color: #e0e7ff; color: #1e1b4b; border-color: #1e1b4b; border-width: 1.5px;" OnClick="btnAddPurchaseOrder_Click" CausesValidation="false">
                                <i class="bi bi-file-earmark-plus me-1"></i> Save Purchase Order
                            </asp:LinkButton>
                            <asp:Button ID="btnClearForm" runat="server" Text="Clear Form" CssClass="btn btn-outline-dark rounded-pill fw-bold px-4 py-2 bg-white" OnClick="btnClearForm_Click" CausesValidation="false" />
                        </div>
                    </div>

                    <!-- PURCHASE ORDERS HISTORY -->
                    <div class="section-box mb-4 p-3 border-dark rounded-4 d-flex justify-content-between align-items-center" style="border-width: 1px;">
                        <h3 class="fw-bold mb-0 fs-4 px-2">Purchase orders</h3>
                    </div>

                    <div class="table-responsive bg-white rounded-3 border">
                        <table class="table mb-0 align-middle text-center purchase-table">
                            <thead>
                                <tr>
                                    <th class="text-start ps-4">PO number</th>
                                    <th class="text-start">Supplier</th>
                                    <th>Date</th>
                                    <th>Items (Qty)</th>
                                    <th>Amount</th>
                                    <th>Payment</th>
                                    <th>Status</th>
                                    <th>Action</th>
                                </tr>
                            </thead>
                            <tbody>
                                <asp:Repeater ID="rptPurchases" runat="server" OnItemCommand="rptPurchases_ItemCommand">
                                    <ItemTemplate>
                                        <tr>
                                            <td class="text-start ps-4 fw-bold text-dark"><%# Eval("PONumber") %></td>
                                            <td class="text-start fw-bold text-dark"><%# Server.HtmlEncode(Eval("SupplierName").ToString()) %></td>
                                            <td class="fw-bold text-dark"><%# Convert.ToDateTime(Eval("PurchaseDate")).ToString("dd MMM yyyy") %></td>
                                            <td class="fw-bold text-dark"><%# Eval("TotalQty") %></td>
                                            <td class="fw-bold text-dark">₹<%# Convert.ToDecimal(Eval("TotalAmount")).ToString("N2") %></td>
                                            <td><span class="badge bg-light text-dark border"><%# Server.HtmlEncode(Eval("PaymentStatus").ToString()) %></span></td>
                                            <td>
                                                <span class='<%# Eval("Status").ToString() == "Received" ? "pur-badge badge-received" : "pur-badge badge-pending" %>'>
                                                    <%# Server.HtmlEncode(Eval("Status").ToString()) %>
                                                </span>
                                            </td>
                                            <td>
                                                <asp:LinkButton ID="btnReceive" runat="server" Visible='<%# Eval("Status").ToString() == "Pending" %>' CommandName="MarkReceived" CommandArgument='<%# Eval("POID") %>' CssClass="btn btn-sm btn-outline-success rounded-pill px-2 py-0" CausesValidation="false" OnClientClick="return confirm('Mark this purchase order as Received and add items to stock?');">
                                                    Receive Stock
                                                </asp:LinkButton>
                                            </td>
                                        </tr>
                                    </ItemTemplate>
                                </asp:Repeater>
                                <asp:PlaceHolder ID="phNoPurchases" runat="server" Visible="false">
                                    <tr><td colspan="8" class="text-center text-muted py-4">No purchase orders recorded yet.</td></tr>
                                </asp:PlaceHolder>
                            </tbody>
                        </table>
                    </div>
                </div>
            </main>
        </div>
    </form>
</body>
</html>
