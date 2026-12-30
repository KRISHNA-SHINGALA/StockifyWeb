<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="InvoiceDetails.aspx.cs" Inherits="StockifyWeb.InvoiceDetails" %>
<%@ Register Src="~/Screens/Sidebar.ascx" TagPrefix="uc" TagName="Sidebar" %>
<%@ Register Src="~/Screens/Topbar.ascx" TagPrefix="uc" TagName="Topbar" %>

<!DOCTYPE html>
<html lang="en">
<head runat="server">
    <meta charset="utf-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />
    <title>Invoice Details - Stockify</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet" />
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.1/font/bootstrap-icons.css">
    <link href="~/Content/Stockify.css" rel="stylesheet" runat="server" />
    <style>
        @media print {
            .sidebar, .top-header, .no-print { display: none !important; }
            .main-content { margin-left: 0 !important; width: 100% !important; }
            .content-body { padding: 0 !important; }
            body { background: #fff !important; }
        }
    </style>
</head>
<body class="dashboard-body">
    <form id="form1" runat="server">
        <div class="dashboard-container">
            <uc:Sidebar runat="server" id="SidebarControl" />
            <main class="main-content">
                <uc:Topbar runat="server" id="TopbarControl" />

                <div class="content-body" style="max-width: 980px;">
                    <div class="page-title-section d-flex justify-content-between align-items-center mb-4 no-print">
                        <div>
                            <h1 class="fw-bold mb-1">Bill / Invoice Details</h1>
                            <p class="text-muted mb-0">Tax invoice summary &amp; payment history</p>
                        </div>
                        <div class="d-flex gap-2">
                            <a href="Billing.aspx" class="btn btn-outline-dark rounded-pill fw-bold px-3 bg-white">
                                <i class="bi bi-arrow-left me-1"></i> Back to Billing
                            </a>
                            <asp:HyperLink ID="hlPayNow" runat="server" Visible="false" CssClass="btn btn-outline-primary rounded-pill fw-bold px-3">
                                <i class="bi bi-credit-card me-1"></i> Record Payment
                            </asp:HyperLink>
                            <button type="button" onclick="window.print();" class="btn btn-new-bill">
                                <i class="bi bi-printer me-1"></i> Print Bill
                            </button>
                        </div>
                    </div>

                    <asp:Label ID="lblMessage" runat="server" Visible="false"></asp:Label>

                    <asp:Panel ID="pnlInvoice" runat="server" CssClass="section-box p-4 p-md-5">
                        <!-- Store & Invoice Header -->
                        <div class="d-flex justify-content-between align-items-start border-bottom pb-4 mb-4">
                            <div>
                                <h2 class="fw-bold mb-1" style="color:#102A43;"><asp:Literal ID="litShopName" runat="server" Text="Stockify Mart" /></h2>
                                <div class="text-muted small"><asp:Literal ID="litShopAddress" runat="server" /></div>
                                <div class="text-muted small">Phone: <asp:Literal ID="litShopPhone" runat="server" /> · GSTIN: <asp:Literal ID="litShopGst" runat="server" /></div>
                            </div>
                            <div class="text-end">
                                <div class="fs-4 fw-bold text-dark"><asp:Literal ID="litInvoiceNumber" runat="server" /></div>
                                <div class="text-muted small"><asp:Literal ID="litInvoiceDate" runat="server" /></div>
                                <span class="badge bg-dark mt-1"><asp:Literal ID="litStatus" runat="server" /></span>
                            </div>
                        </div>

                        <!-- Customer & Cashier -->
                        <div class="row mb-4">
                            <div class="col-md-6">
                                <div class="text-muted small fw-bold text-uppercase">Billed To</div>
                                <div class="fw-bold text-dark fs-6"><asp:Literal ID="litCustomerName" runat="server" /></div>
                                <div class="text-muted small"><asp:Literal ID="litCustomerPhone" runat="server" /></div>
                                <div class="text-muted small"><asp:Literal ID="litCustomerAddress" runat="server" /></div>
                            </div>
                            <div class="col-md-6 text-md-end mt-3 mt-md-0">
                                <div class="text-muted small fw-bold text-uppercase">Billing Info</div>
                                <div class="small">Cashier: <strong><asp:Literal ID="litCashier" runat="server" /></strong></div>
                                <div class="small">Payment Method: <strong><asp:Literal ID="litMethod" runat="server" /></strong></div>
                            </div>
                        </div>

                        <!-- Line Items -->
                        <div class="table-responsive mb-4">
                            <table class="table table-bordered align-middle mb-0">
                                <thead class="table-light">
                                    <tr>
                                        <th>#</th>
                                        <th>Product</th>
                                        <th class="text-center">Qty</th>
                                        <th class="text-end">Rate (₹)</th>
                                        <th class="text-center">GST %</th>
                                        <th class="text-end">Line Total (₹)</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <asp:Repeater ID="rptItems" runat="server">
                                        <ItemTemplate>
                                            <tr>
                                                <td><%# Container.ItemIndex + 1 %></td>
                                                <td class="fw-semibold"><%# Server.HtmlEncode(Eval("ProductName").ToString()) %></td>
                                                <td class="text-center"><%# Eval("Quantity") %></td>
                                                <td class="text-end">₹<%# Convert.ToDecimal(Eval("SellingPrice")).ToString("N2") %></td>
                                                <td class="text-center"><%# Convert.ToDecimal(Eval("GSTSlab")).ToString("0.##") %>%</td>
                                                <td class="text-end fw-bold">₹<%# Convert.ToDecimal(Eval("ItemTotal")).ToString("N2") %></td>
                                            </tr>
                                        </ItemTemplate>
                                    </asp:Repeater>
                                </tbody>
                            </table>
                        </div>

                        <!-- Totals -->
                        <div class="row justify-content-end">
                            <div class="col-md-5">
                                <div class="d-flex justify-content-between py-1"><span>Subtotal</span><strong>₹<asp:Literal ID="litSubtotal" runat="server" /></strong></div>
                                <div class="d-flex justify-content-between py-1 text-danger"><span>Discount (<asp:Literal ID="litDiscPct" runat="server" />%)</span><strong>- ₹<asp:Literal ID="litDiscAmt" runat="server" /></strong></div>
                                <div class="d-flex justify-content-between py-1"><span>GST Amount</span><strong>₹<asp:Literal ID="litGstAmt" runat="server" /></strong></div>
                                <div class="d-flex justify-content-between py-2 border-top border-bottom fs-5 fw-bold text-dark"><span>Grand Total</span><span>₹<asp:Literal ID="litGrandTotal" runat="server" /></span></div>
                                <div class="d-flex justify-content-between py-1 text-success fw-semibold"><span>Paid Amount</span><span>₹<asp:Literal ID="litPaid" runat="server" /></span></div>
                                <div class="d-flex justify-content-between py-1 text-danger fw-bold"><span>Due Amount</span><span>₹<asp:Literal ID="litDue" runat="server" /></span></div>
                            </div>
                        </div>

                        <!-- Payment History -->
                        <div class="mt-4 pt-3 border-top">
                            <h6 class="fw-bold mb-2">Payment History</h6>
                            <table class="table table-sm mb-0">
                                <thead>
                                    <tr>
                                        <th>Date</th>
                                        <th>Method</th>
                                        <th>Reference</th>
                                        <th>Notes</th>
                                        <th class="text-end">Amount</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <asp:Repeater ID="rptPayments" runat="server">
                                        <ItemTemplate>
                                            <tr>
                                                <td class="small"><%# Convert.ToDateTime(Eval("PaymentDate")).ToString("dd MMM yyyy hh:mm tt") %></td>
                                                <td><%# Server.HtmlEncode(Eval("PaymentMethod").ToString()) %></td>
                                                <td class="small text-muted"><%# Server.HtmlEncode(Eval("TransactionReference").ToString()) %></td>
                                                <td class="small text-muted"><%# Server.HtmlEncode(Eval("Notes").ToString()) %></td>
                                                <td class="text-end fw-bold">₹<%# Convert.ToDecimal(Eval("Amount")).ToString("N2") %></td>
                                            </tr>
                                        </ItemTemplate>
                                    </asp:Repeater>
                                    <asp:PlaceHolder ID="phNoPay" runat="server" Visible="false">
                                        <tr><td colspan="5" class="text-muted small text-center">No payments recorded yet.</td></tr>
                                    </asp:PlaceHolder>
                                </tbody>
                            </table>
                        </div>
                    </asp:Panel>
                </div>
            </main>
        </div>
    </form>
</body>
</html>
