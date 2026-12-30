<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="Billing.aspx.cs" Inherits="StockifyWeb.Billing" %>
<%@ Register Src="~/Screens/Sidebar.ascx" TagPrefix="uc" TagName="Sidebar" %>
<%@ Register Src="~/Screens/Topbar.ascx" TagPrefix="uc" TagName="Topbar" %>

<!DOCTYPE html>
<html lang="en">
<head runat="server">
    <meta charset="utf-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />
    <title>Billing (POS) - Stockify</title>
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
                            <h1 class="fw-bold mb-1">Billing Counter (POS)</h1>
                            <p class="text-muted mb-0">Next Bill #<asp:Literal ID="litNextBillNo" runat="server" /> · Cashier: <asp:Literal ID="litCashierName" runat="server" /></p>
                        </div>
                        <div class="d-flex gap-2">
                            <a href="Payments.aspx" class="btn btn-outline-dark rounded-pill fw-bold px-3 bg-white" style="border-width:1.5px;">
                                <i class="bi bi-credit-card me-1"></i> Payments
                            </a>
                            <button type="button" onclick="window.location.href='AddCustomer.aspx';" class="btn btn-outline-dark rounded-pill fw-bold px-4 bg-white" style="border-width: 1.5px;">
                                <i class="bi bi-person-plus me-1"></i> Add Customer
                            </button>
                        </div>
                    </div>

                    <asp:Label ID="lblMessage" runat="server" Visible="false"></asp:Label>

                    <div class="row g-4 mb-5">
                        <!-- LEFT COLUMN: Products & Cart -->
                        <div class="col-lg-8">
                            <!-- Find Products Section -->
                            <div class="pos-panel mb-4">
                                <div class="pos-panel-header d-flex justify-content-between align-items-center">
                                    <div>
                                        <h3 class="fw-bold mb-0">Find products</h3>
                                        <p class="text-muted small mb-0">Click any product to add it to the bill</p>
                                    </div>
                                </div>

                                <!-- Search Inputs -->
                                <div class="d-flex flex-wrap gap-3 mb-4">
                                    <asp:Panel ID="pnlProdSearch" runat="server" DefaultButton="btnSearchProduct" CssClass="search-bar flex-grow-1 bg-white border-dark rounded-pill" style="border-width: 1px;">
                                        <i class="bi bi-search text-dark"></i>
                                        <asp:TextBox ID="txtSearchProduct" runat="server" CssClass="text-dark bg-transparent border-0 w-100" style="outline:none;" placeholder="Search product name or brand..."></asp:TextBox>
                                        <asp:Button ID="btnSearchProduct" runat="server" Text="Search" CssClass="btn btn-sm btn-dark rounded-pill px-3" OnClick="btnSearchProduct_Click" CausesValidation="false" />
                                    </asp:Panel>
                                    <asp:Panel ID="pnlBarcodeScan" runat="server" DefaultButton="btnScanBarcode" CssClass="search-bar flex-grow-1 bg-white border-dark rounded-pill" style="border-width: 1px;">
                                        <i class="bi bi-upc-scan text-dark"></i>
                                        <asp:TextBox ID="txtScanBarcode" runat="server" CssClass="text-dark bg-transparent border-0 w-100" style="outline:none;" placeholder="Enter exact Barcode / SKU..."></asp:TextBox>
                                        <asp:Button ID="btnScanBarcode" runat="server" Text="Add" CssClass="btn btn-sm btn-outline-dark rounded-pill px-3" OnClick="btnScanBarcode_Click" CausesValidation="false" />
                                    </asp:Panel>
                                </div>

                                <!-- Product Grid -->
                                <div class="pos-product-grid">
                                    <asp:Repeater ID="rptProducts" runat="server" OnItemCommand="rptProducts_ItemCommand">
                                        <ItemTemplate>
                                            <asp:LinkButton ID="btnPickProduct" runat="server" CommandName="AddToCart" CommandArgument='<%# Eval("ProductID") %>' CausesValidation="false" CssClass="pos-product-card text-decoration-none">
                                                <div>
                                                    <div class="fw-bold text-dark" style="font-size: 14px;"><%# Server.HtmlEncode(Eval("ProductName").ToString()) %></div>
                                                    <div class="text-muted" style="font-size: 11px;">
                                                        <%# Server.HtmlEncode(Eval("Category").ToString()) %> ·
                                                        <span class='<%# Convert.ToInt32(Eval("StockQuantity")) <= 0 ? "text-danger fw-bold" : "" %>'>
                                                            <%# Eval("StockQuantity") %> in stock
                                                        </span>
                                                    </div>
                                                </div>
                                                <div class="fw-bold text-dark fs-5">₹<%# Convert.ToDecimal(Eval("SellingPrice")).ToString("N2") %></div>
                                            </asp:LinkButton>
                                        </ItemTemplate>
                                    </asp:Repeater>
                                </div>
                                <asp:PlaceHolder ID="phNoPosProducts" runat="server" Visible="false">
                                    <div class="text-center text-muted small py-3">No matching active products found.</div>
                                </asp:PlaceHolder>
                            </div>

                            <!-- Shopping Cart Section -->
                            <div class="pos-panel">
                                <div class="pos-panel-header d-flex justify-content-between align-items-center mb-3">
                                    <div>
                                        <h3 class="fw-bold mb-0">Shopping cart</h3>
                                        <p class="text-muted small mb-0"><asp:Literal ID="litCartCount" runat="server" Text="0 line items" /></p>
                                    </div>
                                    <asp:LinkButton ID="btnClearCart" runat="server" CssClass="btn btn-sm btn-outline-danger rounded-pill px-3" OnClick="btnClearCart_Click" CausesValidation="false">
                                        <i class="bi bi-x-circle me-1"></i> Clear Cart
                                    </asp:LinkButton>
                                </div>

                                <div class="d-flex flex-column gap-3">
                                    <asp:Repeater ID="rptCart" runat="server" OnItemCommand="rptCart_ItemCommand">
                                        <ItemTemplate>
                                            <div class="cart-item-card d-flex justify-content-between align-items-center">
                                                <div style="flex: 1;">
                                                    <div class="fw-bold text-dark" style="font-size: 14px;"><%# Server.HtmlEncode(Eval("ProductName").ToString()) %></div>
                                                    <div class="text-muted" style="font-size: 11px;">₹<%# Convert.ToDecimal(Eval("SellingPrice")).ToString("N2") %> × <%# Eval("Quantity") %> · <%# Eval("GSTSlab") %>% GST (Avail: <%# Eval("MaxStock") %>)</div>
                                                </div>

                                                <div class="d-flex align-items-center gap-4">
                                                    <div class="qty-selector">
                                                        <asp:LinkButton ID="btnDec" runat="server" CommandName="Decrease" CommandArgument='<%# Eval("ProductID") %>' CausesValidation="false" CssClass="btn btn-sm px-2 text-dark"><i class="bi bi-dash"></i></asp:LinkButton>
                                                        <input type="text" value='<%# Eval("Quantity") %>' readonly />
                                                        <asp:LinkButton ID="btnInc" runat="server" CommandName="Increase" CommandArgument='<%# Eval("ProductID") %>' CausesValidation="false" CssClass="btn btn-sm px-2 text-dark"><i class="bi bi-plus"></i></asp:LinkButton>
                                                    </div>
                                                    <div class="fw-bold text-dark fs-6" style="width: 85px; text-align: right;">₹<%# Convert.ToDecimal(Eval("ItemTotal")).ToString("N2") %></div>
                                                    <asp:LinkButton ID="btnRemove" runat="server" CommandName="Remove" CommandArgument='<%# Eval("ProductID") %>' CausesValidation="false" CssClass="text-danger fs-5"><i class="bi bi-trash3"></i></asp:LinkButton>
                                                </div>
                                            </div>
                                        </ItemTemplate>
                                    </asp:Repeater>
                                    <asp:PlaceHolder ID="phEmptyCart" runat="server" Visible="true">
                                        <div class="text-center text-muted py-4 border rounded bg-light small">
                                            Your cart is empty. Click a product above to start billing.
                                        </div>
                                    </asp:PlaceHolder>
                                </div>
                            </div>
                        </div>

                        <!-- RIGHT COLUMN: Bill Summary -->
                        <div class="col-lg-4">
                            <div class="pos-panel summary-panel">
                                <h3 class="fw-bold mb-4 border-bottom pb-3">Bill summary</h3>

                                <div class="mb-3">
                                    <label class="form-label fw-bold text-dark small">Customer *</label>
                                    <asp:DropDownList ID="ddlCustomer" runat="server" CssClass="form-select border-dark fw-medium"></asp:DropDownList>
                                </div>

                                <div class="mb-3">
                                    <label class="form-label fw-bold text-dark small">Discount (%)</label>
                                    <div class="input-group">
                                        <asp:TextBox ID="txtDiscount" runat="server" CssClass="form-control border-dark" Text="0" AutoPostBack="true" OnTextChanged="txtDiscount_TextChanged"></asp:TextBox>
                                        <asp:Button ID="btnApplyDiscount" runat="server" Text="Apply" CssClass="btn btn-outline-dark" OnClick="txtDiscount_TextChanged" CausesValidation="false" />
                                    </div>
                                    <asp:RangeValidator ID="rvDiscount" runat="server" ControlToValidate="txtDiscount" ErrorMessage="Discount must be 0 to 100%." ForeColor="Red" MaximumValue="100" MinimumValue="0" Type="Double" Display="Dynamic" CssClass="small" />
                                    <asp:RequiredFieldValidator ID="rfvDiscount" runat="server" ControlToValidate="txtDiscount" ErrorMessage="Discount is required!" ForeColor="Red" Display="Dynamic" CssClass="small" />
                                </div>

                                <div class="mb-3">
                                    <label class="form-label fw-bold text-dark small">Payment method</label>
                                    <asp:DropDownList ID="ddlPaymentMethod" runat="server" CssClass="form-select border-dark fw-medium">
                                        <asp:ListItem Text="UPI" Value="UPI"></asp:ListItem>
                                        <asp:ListItem Text="Cash" Value="Cash"></asp:ListItem>
                                        <asp:ListItem Text="Card" Value="Card"></asp:ListItem>
                                    </asp:DropDownList>
                                </div>

                                <div class="mb-3">
                                    <label class="form-label fw-bold text-dark small">Paid Amount (₹)</label>
                                    <asp:TextBox ID="txtPaidAmount" runat="server" CssClass="form-control border-dark fw-bold" Text="0.00" AutoPostBack="true" OnTextChanged="txtPaidAmount_TextChanged"></asp:TextBox>
                                    <small class="text-muted">Enter less than Grand Total for partial/credit billing.</small>
                                </div>

                                <div class="d-flex flex-column gap-2 mb-3 pt-3 border-top">
                                    <div class="d-flex justify-content-between text-dark fw-bold" style="font-size: 14px;">
                                        <span>Subtotal</span>
                                        <span>₹<asp:Literal ID="litSubtotal" runat="server" Text="0.00" /></span>
                                    </div>
                                    <div class="d-flex justify-content-between text-danger fw-bold" style="font-size: 14px;">
                                        <span>Discount (<asp:Literal ID="litDiscountPct" runat="server" Text="0" />%)</span>
                                        <span>- ₹<asp:Literal ID="litDiscountAmt" runat="server" Text="0.00" /></span>
                                    </div>
                                    <div class="d-flex justify-content-between text-dark fw-bold" style="font-size: 14px;">
                                        <span>GST payable</span>
                                        <span>₹<asp:Literal ID="litGstAmount" runat="server" Text="0.00" /></span>
                                    </div>
                                </div>

                                <div class="d-flex justify-content-between align-items-center mb-2 pt-2 border-top">
                                    <span class="fw-bold text-dark fs-5">Grand Total</span>
                                    <span class="fw-bold text-dark fs-4">₹<asp:Literal ID="litGrandTotal" runat="server" Text="0.00" /></span>
                                </div>
                                <div class="d-flex justify-content-between align-items-center mb-4">
                                    <span class="fw-semibold text-muted small">Due Amount</span>
                                    <span class="fw-bold text-danger fs-6">₹<asp:Literal ID="litDueAmount" runat="server" Text="0.00" /></span>
                                </div>

                                <div class="text-center">
                                    <asp:LinkButton ID="btnGenerateInvoice" runat="server" CssClass="btn btn-outline-dark rounded-pill fw-bold bg-white w-100" style="border-width: 1.5px; padding: 12px 24px; font-size: 17px;" OnClick="btnGenerateInvoice_Click">
                                        <i class="bi bi-receipt me-2"></i>Generate Invoice
                                    </asp:LinkButton>
                                </div>
                            </div>
                        </div>
                    </div>

                    <!-- ALL BILLS / RECENT INVOICES -->
                    <div class="section-box p-0 overflow-hidden">
                        <div class="d-flex justify-content-between align-items-center p-4 border-bottom">
                            <div>
                                <h3 class="fw-bold mb-0 fs-4">All Bills &amp; Invoices</h3>
                                <p class="text-muted small mb-0">View bill details, print receipts, or collect due payments</p>
                            </div>
                            <div class="d-flex gap-2">
                                <asp:TextBox ID="txtBillSearch" runat="server" CssClass="form-control form-control-sm rounded-pill border-dark px-3" placeholder="Bill # or Customer..."></asp:TextBox>
                                <asp:Button ID="btnBillSearch" runat="server" Text="Search" CssClass="btn btn-sm btn-dark rounded-pill px-3" OnClick="btnBillSearch_Click" CausesValidation="false" />
                            </div>
                        </div>
                        <div class="table-responsive">
                            <table class="table table-hover mb-0 align-middle">
                                <thead>
                                    <tr>
                                        <th class="ps-4">Bill #</th>
                                        <th>Customer</th>
                                        <th>Date</th>
                                        <th>Method</th>
                                        <th class="text-end">Total</th>
                                        <th class="text-end">Paid</th>
                                        <th class="text-end">Due</th>
                                        <th class="text-center">Status</th>
                                        <th class="text-center">Actions</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <asp:Repeater ID="rptInvoices" runat="server">
                                        <ItemTemplate>
                                            <tr>
                                                <td class="ps-4 fw-bold"><%# Eval("InvoiceNumber") %></td>
                                                <td><%# Server.HtmlEncode(Eval("CustomerName").ToString()) %></td>
                                                <td class="small text-muted"><%# Convert.ToDateTime(Eval("InvoiceDate")).ToString("dd MMM yyyy hh:mm tt") %></td>
                                                <td><%# Server.HtmlEncode(Eval("PaymentMethod").ToString()) %></td>
                                                <td class="text-end fw-bold">₹<%# Convert.ToDecimal(Eval("TotalPayable")).ToString("N2") %></td>
                                                <td class="text-end text-success fw-semibold">₹<%# Convert.ToDecimal(Eval("PaidAmount")).ToString("N2") %></td>
                                                <td class="text-end text-danger fw-semibold">₹<%# Convert.ToDecimal(Eval("DueAmount")).ToString("N2") %></td>
                                                <td class="text-center">
                                                    <span class='<%# Eval("PaymentStatus").ToString() == "Paid" ? "inv-badge inv-in-stock" : "inv-badge inv-low-stock" %>'>
                                                        <%# Server.HtmlEncode(Eval("PaymentStatus").ToString()) %>
                                                    </span>
                                                </td>
                                                <td class="text-center">
                                                    <a href='InvoiceDetails.aspx?id=<%# Eval("InvoiceID") %>' class="btn btn-sm btn-outline-dark rounded-pill px-2 py-0 me-1" title="View / Print Bill">
                                                        <i class="bi bi-printer"></i> View
                                                    </a>
                                                    <asp:HyperLink ID="hlPay" runat="server" Visible='<%# Convert.ToDecimal(Eval("DueAmount")) > 0 %>' NavigateUrl='<%# "Payments.aspx?invoiceId=" + Eval("InvoiceID") %>' CssClass="btn btn-sm btn-outline-primary rounded-pill px-2 py-0">
                                                        Pay Due
                                                    </asp:HyperLink>
                                                </td>
                                            </tr>
                                        </ItemTemplate>
                                    </asp:Repeater>
                                    <asp:PlaceHolder ID="phNoInvoices" runat="server" Visible="false">
                                        <tr><td colspan="9" class="text-center text-muted py-4">No bills generated yet.</td></tr>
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
