<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="Products.aspx.cs" Inherits="StockifyWeb.Products" %>
<%@ Register Src="~/Screens/Sidebar.ascx" TagPrefix="uc" TagName="Sidebar" %>
<%@ Register Src="~/Screens/Topbar.ascx" TagPrefix="uc" TagName="Topbar" %>

<!DOCTYPE html>
<html lang="en">
<head runat="server">
    <meta charset="utf-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />
    <title>Products - Stockify</title>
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
                            <h1 class="fw-bold mb-1">Product Management</h1>
                            <p class="text-muted mb-0">Create a new product or update an existing catalogue entry</p>
                        </div>
                        <div class="d-flex gap-2">
                            <a href="Inventory.aspx" class="btn btn-outline-dark rounded-pill fw-bold px-3 bg-white" style="border-width:1.5px;">
                                <i class="bi bi-list-ul me-1"></i> View Inventory
                            </a>
                            <asp:LinkButton ID="btnNewProduct" runat="server" CssClass="btn btn-outline-dark rounded-pill fw-bold px-4 bg-white" style="border-width: 1.5px; background-color: #e0e7ff !important; color: #1e1b4b; border-color: #1e1b4b;" OnClick="btnNewProduct_Click" CausesValidation="false">
                                <i class="bi bi-box-seam me-1"></i> New Product
                            </asp:LinkButton>
                        </div>
                    </div>

                    <asp:Label ID="lblMessage" runat="server" Visible="false"></asp:Label>
                    <asp:HiddenField ID="hfProductId" runat="server" Value="0" />

                    <div class="row g-4">
                        <!-- LEFT COLUMN: Product Details Form -->
                        <div class="col-lg-8">
                            <div class="section-box mb-4 p-4 border-dark rounded-4" style="border-width: 1px;">
                                <h3 class="fw-bold mb-1 fs-4"><asp:Literal ID="litFormTitle" runat="server" Text="Product details" /></h3>
                                <p class="text-muted small mb-0">All fields marked with * are required</p>
                            </div>

                            <div class="p-1">
                                <div class="row g-4 mb-4">
                                    <div class="col-md-6">
                                        <label class="form-label text-dark fw-bold small">Product Name *</label>
                                        <asp:TextBox ID="txtProductName" runat="server" CssClass="form-control rounded-pill border-dark py-2 px-3" placeholder="e.g. Aashirvaad Atta 10 kg"></asp:TextBox>
                                        <asp:RequiredFieldValidator ID="rfvProductName" runat="server" ControlToValidate="txtProductName" ErrorMessage="Product name is required!" ForeColor="Red" Display="Dynamic" CssClass="small" />
                                    </div>
                                    <div class="col-md-6">
                                        <label class="form-label text-dark fw-bold small">Brand Name *</label>
                                        <asp:TextBox ID="txtBrandName" runat="server" CssClass="form-control rounded-pill border-dark py-2 px-3" placeholder="e.g. Aashirvaad"></asp:TextBox>
                                        <asp:RequiredFieldValidator ID="rfvBrandName" runat="server" ControlToValidate="txtBrandName" ErrorMessage="Brand name is required!" ForeColor="Red" Display="Dynamic" CssClass="small" />
                                    </div>

                                    <div class="col-md-6">
                                        <div class="d-flex justify-content-between">
                                            <label class="form-label text-dark fw-bold small">Category *</label>
                                            <a href="Categories.aspx" class="small text-decoration-none">+ Manage Categories</a>
                                        </div>
                                        <asp:DropDownList ID="ddlCategory" runat="server" CssClass="form-select rounded-pill border-dark py-2 px-3"></asp:DropDownList>
                                        <asp:RequiredFieldValidator ID="rfvCategory" runat="server" ControlToValidate="ddlCategory" InitialValue="" ErrorMessage="Category is required!" ForeColor="Red" Display="Dynamic" CssClass="small" />
                                    </div>
                                    <div class="col-md-6">
                                        <label class="form-label text-dark fw-bold small">Barcode / Product Code *</label>
                                        <div class="input-group">
                                            <span class="input-group-text rounded-start-pill border-dark bg-transparent border-end-0 ps-3 pe-2 text-muted"><i class="bi bi-upc-scan"></i></span>
                                            <asp:TextBox ID="txtBarcode" runat="server" CssClass="form-control rounded-end-pill border-dark border-start-0 py-2" placeholder="e.g. GRC-ATT-10"></asp:TextBox>
                                        </div>
                                        <asp:RequiredFieldValidator ID="rfvBarcode" runat="server" ControlToValidate="txtBarcode" ErrorMessage="Product code / barcode is required!" ForeColor="Red" Display="Dynamic" CssClass="small" />
                                    </div>

                                    <div class="col-md-6">
                                        <label class="form-label text-dark fw-bold small">Supplier</label>
                                        <asp:DropDownList ID="ddlSupplier" runat="server" CssClass="form-select rounded-pill border-dark py-2 px-3"></asp:DropDownList>
                                    </div>
                                    <div class="col-md-3">
                                        <label class="form-label text-dark fw-bold small">Unit</label>
                                        <asp:TextBox ID="txtUnit" runat="server" CssClass="form-control rounded-pill border-dark py-2 px-3" Text="pcs" placeholder="pcs / kg / box"></asp:TextBox>
                                    </div>
                                    <div class="col-md-3">
                                        <label class="form-label text-dark fw-bold small">Min Stock Alert *</label>
                                        <asp:TextBox ID="txtMinStock" runat="server" TextMode="Number" CssClass="form-control rounded-pill border-dark py-2 px-3" Text="10"></asp:TextBox>
                                        <asp:RangeValidator ID="rvMinStock" runat="server" ControlToValidate="txtMinStock" MinimumValue="0" MaximumValue="100000" Type="Integer" ErrorMessage="Must be 0 or more" ForeColor="Red" Display="Dynamic" CssClass="small" />
                                    </div>

                                    <div class="col-md-6">
                                        <label class="form-label text-dark fw-bold small">Purchase Price (₹) *</label>
                                        <asp:TextBox ID="txtPurchasePrice" runat="server" CssClass="form-control rounded-pill border-dark py-2 px-3" placeholder="0.00"></asp:TextBox>
                                        <asp:RequiredFieldValidator ID="rfvPurchasePrice" runat="server" ControlToValidate="txtPurchasePrice" ErrorMessage="Purchase Price is required!" ForeColor="Red" Display="Dynamic" CssClass="small" />
                                        <asp:RangeValidator ID="rvPurchasePrice" runat="server" ControlToValidate="txtPurchasePrice" MinimumValue="0.01" MaximumValue="9999999" Type="Double" ErrorMessage="Enter a valid positive price!" ForeColor="Red" Display="Dynamic" CssClass="small" />
                                    </div>
                                    <div class="col-md-6">
                                        <label class="form-label text-dark fw-bold small">Selling Price (₹) *</label>
                                        <asp:TextBox ID="txtSellingPrice" runat="server" CssClass="form-control rounded-pill border-dark py-2 px-3" placeholder="0.00"></asp:TextBox>
                                        <asp:RequiredFieldValidator ID="rfvSellingPrice" runat="server" ControlToValidate="txtSellingPrice" ErrorMessage="Selling Price is required!" ForeColor="Red" Display="Dynamic" CssClass="small" />
                                        <asp:RangeValidator ID="rvSellingPrice" runat="server" ControlToValidate="txtSellingPrice" MinimumValue="0.01" MaximumValue="9999999" Type="Double" ErrorMessage="Enter a valid positive price!" ForeColor="Red" Display="Dynamic" CssClass="small" />
                                    </div>

                                    <div class="col-md-6">
                                        <label class="form-label text-dark fw-bold small">Stock Quantity *</label>
                                        <asp:TextBox ID="txtOpeningQuantity" runat="server" TextMode="Number" CssClass="form-control rounded-pill border-dark py-2 px-3" Text="0"></asp:TextBox>
                                        <asp:RequiredFieldValidator ID="rfvQty" runat="server" ControlToValidate="txtOpeningQuantity" ErrorMessage="Quantity is required!" ForeColor="Red" Display="Dynamic" CssClass="small" />
                                        <asp:RangeValidator ID="rvQty" runat="server" ControlToValidate="txtOpeningQuantity" MinimumValue="0" MaximumValue="1000000" Type="Integer" ErrorMessage="Stock cannot be negative!" ForeColor="Red" Display="Dynamic" CssClass="small" />
                                    </div>
                                    <div class="col-md-6">
                                        <label class="form-label text-dark fw-bold small">GST Slab</label>
                                        <asp:DropDownList ID="ddlGstSlab" runat="server" CssClass="form-select rounded-pill border-dark py-2 px-3">
                                            <asp:ListItem Text="0% GST" Value="0"></asp:ListItem>
                                            <asp:ListItem Text="5% GST" Value="5"></asp:ListItem>
                                            <asp:ListItem Text="12% GST" Value="12"></asp:ListItem>
                                            <asp:ListItem Text="18% GST" Value="18"></asp:ListItem>
                                            <asp:ListItem Text="28% GST" Value="28"></asp:ListItem>
                                        </asp:DropDownList>
                                    </div>
                                </div>

                                <div class="mb-4">
                                    <label class="form-label text-dark fw-bold small">Description</label>
                                    <asp:TextBox ID="txtDescription" runat="server" TextMode="MultiLine" Rows="3" CssClass="form-control border-dark rounded-3 p-3" placeholder="Short product description shown on invoices..."></asp:TextBox>
                                </div>

                                <div class="mb-4">
                                    <label class="form-label text-dark fw-bold small">Product Image</label>
                                    <div class="upload-box d-flex flex-column align-items-center justify-content-center border-dark rounded-3 p-4">
                                        <div class="upload-icon-wrapper mb-2">
                                            <i class="bi bi-image"></i>
                                            <span class="upload-plus"><i class="bi bi-plus"></i></span>
                                        </div>
                                        <asp:FileUpload ID="fuProductImage" runat="server" CssClass="form-control form-control-sm mt-2" style="max-width:320px;" />
                                        <div class="text-muted small mt-1">PNG or JPG up to 5 MB (Optional)</div>
                                    </div>
                                </div>

                                <div class="d-flex gap-3">
                                    <asp:LinkButton ID="btnSaveProduct" runat="server" CssClass="btn btn-outline-dark rounded-pill fw-bold px-4 py-2" style="background-color: #e0e7ff; color: #1e1b4b; border-color: #1e1b4b; border-width: 1.5px;" OnClick="btnSaveProduct_Click">
                                        <i class="bi bi-save me-1"></i> Save Product
                                    </asp:LinkButton>
                                    <asp:Button ID="btnReset" runat="server" Text="Reset Details" CssClass="btn btn-outline-dark rounded-pill fw-bold px-4 py-2 bg-white" OnClick="btnNewProduct_Click" CausesValidation="false" />
                                </div>
                            </div>
                        </div>

                        <!-- RIGHT COLUMN: Recently Added -->
                        <div class="col-lg-4">
                            <div class="section-box mb-4 p-4 border-dark rounded-4" style="border-width: 1px;">
                                <h3 class="fw-bold mb-1 fs-4">Recently added</h3>
                                <p class="text-muted small mb-0">Last 6 catalogue entries (click to edit)</p>
                            </div>

                            <div class="d-flex flex-column gap-3">
                                <asp:Repeater ID="rptRecentProducts" runat="server">
                                    <ItemTemplate>
                                        <a href='Products.aspx?id=<%# Eval("ProductID") %>' class="text-decoration-none">
                                            <div class="recent-product-card d-flex justify-content-between align-items-center">
                                                <div>
                                                    <div class="fw-bold text-dark fs-6"><%# Server.HtmlEncode(Eval("ProductName").ToString()) %></div>
                                                    <div class="text-muted small"><%# Server.HtmlEncode(Eval("BrandName").ToString()) %> · <%# Eval("GSTSlab") %>% GST · Stock: <%# Eval("StockQuantity") %></div>
                                                </div>
                                                <div class="price-badge">₹<%# Convert.ToDecimal(Eval("SellingPrice")).ToString("N0") %></div>
                                            </div>
                                        </a>
                                    </ItemTemplate>
                                </asp:Repeater>
                                <asp:PlaceHolder ID="phNoRecent" runat="server" Visible="false">
                                    <div class="text-muted small p-3 bg-white rounded border">No products added yet.</div>
                                </asp:PlaceHolder>
                            </div>
                        </div>
                    </div>

                </div>
            </main>
        </div>
    </form>
</body>
</html>
