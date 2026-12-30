<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="Payments.aspx.cs" Inherits="StockifyWeb.Payments" %>
<%@ Register Src="~/Screens/Sidebar.ascx" TagPrefix="uc" TagName="Sidebar" %>
<%@ Register Src="~/Screens/Topbar.ascx" TagPrefix="uc" TagName="Topbar" %>

<!DOCTYPE html>
<html lang="en">
<head runat="server">
    <meta charset="utf-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />
    <title>Payments - Stockify</title>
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
                            <h1 class="fw-bold mb-1">Payments &amp; Dues</h1>
                            <p class="text-muted mb-0">Collect partial or full payments against pending bills</p>
                        </div>
                        <a href="Billing.aspx" class="btn btn-new-bill">
                            <i class="bi bi-receipt me-1"></i> Go to Billing
                        </a>
                    </div>

                    <asp:Label ID="lblMessage" runat="server" Visible="false"></asp:Label>

                    <!-- Summary Cards -->
                    <div class="row g-4 mb-4">
                        <div class="col-md-4">
                            <div class="summary-card">
                                <div class="summary-title">TOTAL COLLECTED</div>
                                <div class="summary-value text-success">₹<asp:Literal ID="litTotalCollected" runat="server" Text="0.00" /></div>
                            </div>
                        </div>
                        <div class="col-md-4">
                            <div class="summary-card">
                                <div class="summary-title">OUTSTANDING DUES</div>
                                <div class="summary-value text-danger">₹<asp:Literal ID="litTotalDue" runat="server" Text="0.00" /></div>
                            </div>
                        </div>
                        <div class="col-md-4">
                            <div class="summary-card">
                                <div class="summary-title">PENDING INVOICES</div>
                                <div class="summary-value"><asp:Literal ID="litPendingCount" runat="server" Text="0" /></div>
                            </div>
                        </div>
                    </div>

                    <div class="row g-4 mb-4">
                        <!-- Pending Invoices -->
                        <div class="col-lg-8">
                            <div class="section-box p-0 overflow-hidden h-100">
                                <div class="d-flex justify-content-between align-items-center p-4 border-bottom">
                                    <h3 class="fw-bold mb-0 fs-4">Pending Payments</h3>
                                    <div class="d-flex gap-2">
                                        <asp:TextBox ID="txtSearch" runat="server" CssClass="form-control form-control-sm rounded-pill border-dark px-3" placeholder="Bill # or Customer..."></asp:TextBox>
                                        <asp:Button ID="btnSearch" runat="server" Text="Filter" CssClass="btn btn-sm btn-dark rounded-pill px-3" OnClick="btnSearch_Click" CausesValidation="false" />
                                    </div>
                                </div>
                                <div class="table-responsive">
                                    <table class="table table-hover mb-0 align-middle">
                                        <thead>
                                            <tr>
                                                <th class="ps-4">Bill #</th>
                                                <th>Customer</th>
                                                <th class="text-end">Total</th>
                                                <th class="text-end">Paid</th>
                                                <th class="text-end">Due</th>
                                                <th class="text-center">Action</th>
                                            </tr>
                                        </thead>
                                        <tbody>
                                            <asp:Repeater ID="rptPending" runat="server" OnItemCommand="rptPending_ItemCommand">
                                                <ItemTemplate>
                                                    <tr>
                                                        <td class="ps-4 fw-bold"><a href='InvoiceDetails.aspx?id=<%# Eval("InvoiceID") %>' class="text-decoration-none"><%# Eval("InvoiceNumber") %></a></td>
                                                        <td><%# Server.HtmlEncode(Eval("CustomerName").ToString()) %></td>
                                                        <td class="text-end">₹<%# Convert.ToDecimal(Eval("TotalPayable")).ToString("N2") %></td>
                                                        <td class="text-end text-success">₹<%# Convert.ToDecimal(Eval("PaidAmount")).ToString("N2") %></td>
                                                        <td class="text-end fw-bold text-danger">₹<%# Convert.ToDecimal(Eval("DueAmount")).ToString("N2") %></td>
                                                        <td class="text-center">
                                                            <asp:LinkButton ID="btnSelect" runat="server" CommandName="SelectInvoice" CommandArgument='<%# Eval("InvoiceID") %>' CssClass="btn btn-sm btn-outline-primary rounded-pill px-3" CausesValidation="false">
                                                                Collect
                                                            </asp:LinkButton>
                                                        </td>
                                                    </tr>
                                                </ItemTemplate>
                                            </asp:Repeater>
                                            <asp:PlaceHolder ID="phNoPending" runat="server" Visible="false">
                                                <tr><td colspan="6" class="text-center text-muted py-4">No pending dues! All invoices are fully paid.</td></tr>
                                            </asp:PlaceHolder>
                                        </tbody>
                                    </table>
                                </div>
                            </div>
                        </div>

                        <!-- Record Payment Form -->
                        <div class="col-lg-4">
                            <div class="section-box p-4">
                                <h3 class="fw-bold mb-1 fs-4">Record Payment</h3>
                                <p class="text-muted small mb-4">Never allows paying more than outstanding due</p>

                                <div class="mb-3">
                                    <label class="form-label fw-bold small text-dark">Pending Invoice *</label>
                                    <asp:DropDownList ID="ddlPendingInvoice" runat="server" CssClass="form-select rounded-pill border-dark" AutoPostBack="true" OnSelectedIndexChanged="ddlPendingInvoice_SelectedIndexChanged"></asp:DropDownList>
                                    <asp:RequiredFieldValidator ID="rfvInv" runat="server" ControlToValidate="ddlPendingInvoice" InitialValue="" ErrorMessage="Select an invoice!" ForeColor="Red" Display="Dynamic" CssClass="small" />
                                </div>

                                <div class="p-3 rounded bg-light border mb-3 small">
                                    <div class="d-flex justify-content-between"><span>Grand Total:</span><strong>₹<asp:Literal ID="litSelTotal" runat="server" Text="0.00" /></strong></div>
                                    <div class="d-flex justify-content-between"><span>Already Paid:</span><strong class="text-success">₹<asp:Literal ID="litSelPaid" runat="server" Text="0.00" /></strong></div>
                                    <div class="d-flex justify-content-between"><span>Outstanding Due:</span><strong class="text-danger">₹<asp:Literal ID="litSelDue" runat="server" Text="0.00" /></strong></div>
                                </div>

                                <div class="mb-3">
                                    <label class="form-label fw-bold small text-dark">Payment Amount (₹) *</label>
                                    <asp:TextBox ID="txtAmount" runat="server" CssClass="form-control rounded-pill border-dark px-3" placeholder="0.00"></asp:TextBox>
                                    <asp:RequiredFieldValidator ID="rfvAmount" runat="server" ControlToValidate="txtAmount" ErrorMessage="Amount is required!" ForeColor="Red" Display="Dynamic" CssClass="small" />
                                    <asp:RangeValidator ID="rvAmount" runat="server" ControlToValidate="txtAmount" MinimumValue="0.01" MaximumValue="9999999" Type="Double" ErrorMessage="Enter a positive amount!" ForeColor="Red" Display="Dynamic" CssClass="small" />
                                </div>

                                <div class="mb-3">
                                    <label class="form-label fw-bold small text-dark">Payment Method *</label>
                                    <asp:DropDownList ID="ddlMethod" runat="server" CssClass="form-select rounded-pill border-dark">
                                        <asp:ListItem Text="Cash" Value="Cash"></asp:ListItem>
                                        <asp:ListItem Text="UPI" Value="UPI"></asp:ListItem>
                                        <asp:ListItem Text="Card" Value="Card"></asp:ListItem>
                                    </asp:DropDownList>
                                </div>

                                <div class="mb-3">
                                    <label class="form-label fw-bold small text-dark">Transaction Reference</label>
                                    <asp:TextBox ID="txtReference" runat="server" CssClass="form-control rounded-pill border-dark px-3" placeholder="UPI Ref / Card Auth #"></asp:TextBox>
                                </div>

                                <div class="mb-4">
                                    <label class="form-label fw-bold small text-dark">Notes</label>
                                    <asp:TextBox ID="txtNotes" runat="server" CssClass="form-control rounded-3 border-dark" TextMode="MultiLine" Rows="2" placeholder="Optional remarks..."></asp:TextBox>
                                </div>

                                <asp:LinkButton ID="btnRecordPayment" runat="server" CssClass="btn btn-new-bill w-100 justify-content-center" OnClick="btnRecordPayment_Click">
                                    <i class="bi bi-check2-circle me-1"></i> Save Payment
                                </asp:LinkButton>
                            </div>
                        </div>
                    </div>

                    <!-- Payment History -->
                    <div class="section-box p-0 overflow-hidden">
                        <div class="p-4 border-bottom">
                            <h3 class="fw-bold mb-0 fs-4">Payment History</h3>
                        </div>
                        <div class="table-responsive">
                            <table class="table table-hover mb-0 align-middle">
                                <thead>
                                    <tr>
                                        <th class="ps-4">Date</th>
                                        <th>Bill #</th>
                                        <th>Customer</th>
                                        <th>Method</th>
                                        <th>Reference</th>
                                        <th>Notes</th>
                                        <th class="text-end pe-4">Amount</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <asp:Repeater ID="rptHistory" runat="server">
                                        <ItemTemplate>
                                            <tr>
                                                <td class="ps-4 small text-muted"><%# Convert.ToDateTime(Eval("PaymentDate")).ToString("dd MMM yyyy hh:mm tt") %></td>
                                                <td class="fw-bold"><a href='InvoiceDetails.aspx?id=<%# Eval("InvoiceID") %>' class="text-decoration-none"><%# Eval("InvoiceNumber") %></a></td>
                                                <td><%# Server.HtmlEncode(Eval("CustomerName").ToString()) %></td>
                                                <td><span class="badge bg-light text-dark border"><%# Server.HtmlEncode(Eval("PaymentMethod").ToString()) %></span></td>
                                                <td class="small text-muted"><%# Server.HtmlEncode(Eval("TransactionReference").ToString()) %></td>
                                                <td class="small text-muted"><%# Server.HtmlEncode(Eval("Notes").ToString()) %></td>
                                                <td class="text-end pe-4 fw-bold text-success">₹<%# Convert.ToDecimal(Eval("Amount")).ToString("N2") %></td>
                                            </tr>
                                        </ItemTemplate>
                                    </asp:Repeater>
                                    <asp:PlaceHolder ID="phNoHistory" runat="server" Visible="false">
                                        <tr><td colspan="7" class="text-center text-muted py-4">No payments recorded yet.</td></tr>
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
