<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="Register.aspx.cs" Inherits="StockifyWeb.Register" %>

<!DOCTYPE html>
<html lang="en">
<head runat="server">
    <meta charset="utf-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />
    <title>Register - Stockify</title>
    <!-- Bootstrap CSS -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet" />
    <!-- Stockify CSS -->
    <link href="~/Content/Stockify.css" rel="stylesheet" runat="server" />
</head>
<body class="login-body">
    <form id="form1" runat="server">
        <div class="login-split-container">
            <!-- LEFT PANEL: REGISTER FORM -->
            <div class="login-left-panel">
                <div class="login-form-wrapper">
                    <div class="mb-4">
                        <!-- Logo & Text Wrapper -->
                        <a href="Default.aspx" class="d-flex align-items-center text-decoration-none" style="gap: 12px;">
                            <img src='<%= ResolveUrl("~/Images/Stockify_white.png") %>' alt="Stockify Logo" class="login-logo-img" />
                            <span class="stockify-brand-text-white">Stockify</span>
                        </a>
                    </div>

                    <h2 class="welcome-title">Create Your Account</h2>
                    <p class="welcome-subtitle">Join Stockify and simplify your shop</p>

                    <asp:Label ID="lblMessage" runat="server" Visible="false"></asp:Label>

                    <!-- Username -->
                    <div class="mb-3 mt-4">
                        <label class="form-label text-white-50 small fw-bold">Username (email)</label>
                        <div class="input-group mb-1">
                            <span class="input-group-text bg-transparent border-secondary text-light">✉</span>
                            <asp:TextBox ID="txtUsername" runat="server" CssClass="form-control bg-transparent text-light border-secondary custom-input" placeholder="Your email"></asp:TextBox>                        
                        </div>
                        <asp:RegularExpressionValidator ID="RegularExpressionValidator1" runat="server" ControlToValidate="txtUsername" Display="Dynamic" ErrorMessage="Email is required and in complete format." ForeColor="Red" ValidationExpression="\w+([-+.']\w+)*@\w+([-.]\w+)*\.\w+([-.]\w+)*"></asp:RegularExpressionValidator>
                        <asp:RequiredFieldValidator ID="Username1" runat="server" ControlToValidate="txtUsername" Display="Dynamic" ErrorMessage="Email is required!" ForeColor="Red"></asp:RequiredFieldValidator>
                    </div>

                    <!-- Full Name -->
                    <div class="mb-3">
                        <label class="form-label text-white-50 small fw-bold">Full name</label>
                        <div class="input-group mb-1">
                            <span class="input-group-text bg-transparent border-secondary text-light">👤</span>
                            <asp:TextBox ID="txtFullName" runat="server" CssClass="form-control bg-transparent text-light border-secondary custom-input" placeholder="Enter your full name"></asp:TextBox>
                        </div>
                        <asp:RequiredFieldValidator ID="Username0" runat="server" ControlToValidate="txtFullName" Display="Dynamic" ErrorMessage="Name is required!" ForeColor="Red"></asp:RequiredFieldValidator>
                    </div>

                    <!-- Password -->
                    <div class="mb-3">
                        <label class="form-label text-white-50 small fw-bold">Password</label>
                        <div class="input-group mb-1">
                            <span class="input-group-text bg-transparent border-secondary text-light">🔒</span>
                            <asp:TextBox ID="txtPassword" runat="server" TextMode="Password" CssClass="form-control bg-transparent text-light border-secondary custom-input" placeholder="Enter your password"></asp:TextBox>
                        </div>
                        <asp:RequiredFieldValidator ID="passR" runat="server" ControlToValidate="txtPassword" Display="Dynamic" ErrorMessage="Password is required!" ForeColor="Red"></asp:RequiredFieldValidator>
                    </div>

                    <!-- Confirm Password -->
                    <div class="mb-3">
                        <label class="form-label text-white-50 small fw-bold">Confirm Password</label>
                        <div class="input-group mb-1">
                            <span class="input-group-text bg-transparent border-secondary text-light">🔒</span>
                            <asp:TextBox ID="txtConfirmPassword" runat="server" TextMode="Password" CssClass="form-control bg-transparent text-light border-secondary custom-input" placeholder="•••••••••"></asp:TextBox>
                        </div>
                        <asp:CompareValidator ID="CompareValidator1" runat="server" ControlToCompare="txtPassword" ControlToValidate="txtConfirmPassword" Display="Dynamic" ErrorMessage="Passwords must be same." ForeColor="Red"></asp:CompareValidator>
                    </div>

                    <!-- Terms Checkbox (Modified to trigger popup) -->
                    <div class="mb-2 form-check terms-checkbox-wrapper">
                        <asp:CheckBox ID="chkTerms" runat="server" CssClass="form-check-input custom-checkbox" />
                        <label class="form-check-label text-white-50 small" for="chkTerms">
                            I agree to the <a href="#" data-bs-toggle="modal" data-bs-target="#termsModal" class="text-info text-decoration-none">Privacy policy</a> and <a href="#" data-bs-toggle="modal" data-bs-target="#termsModal" class="text-info text-decoration-none">Terms</a>
                        </label>
                    </div>
                    <!-- Error message for checkbox -->
                    <asp:Label ID="lblTermsError" runat="server" ForeColor="Red" Font-Size="Small" Visible="false" CssClass="mb-4 d-block">You must agree to the Terms & Conditions.</asp:Label>

                    <!-- Submit Button -->
                    <asp:Button ID="btnRegister" runat="server" Text="Register" CssClass="btn btn-primary w-100 py-2 fw-bold login-submit-btn mb-4 mt-2" OnClick="btnRegister_Click" />

                    <!-- Login Link -->
                    <div class="text-center">
                        <span class="text-white-50 fw-bold">Already Registered? </span>
                        <a href="Login.aspx" class="text-info text-decoration-none fw-bold">Login</a>
                    </div>
                </div>
            </div>

            <!-- RIGHT PANEL: DASHBOARD PREVIEW & FEATURES -->
            <div class="login-right-panel d-none d-lg-flex flex-column justify-content-between align-items-center p-5">
                <div class="w-100 text-center mb-4">
                    <img src='<%= ResolveUrl("~/Images/Login_NET.png") %>' alt="Stockify Dashboard Preview" class="login-preview-img img-fluid shadow-lg rounded" />
                </div>
                <div class="text-center w-100">
                    <h3 class="fw-bold text-dark mb-2">Run your entire shop from one dashboard</h3>
                    <p class="text-muted small mb-4">Inventory, POS billing, GST invoices, suppliers, staff and profit reports<br />— built for grocery, electronics, medical, clothing and hardware stores.</p>
                    
                    <div class="row g-3 justify-content-center">
                        <div class="col-4">
                            <div class="p-3 border rounded bg-white shadow-sm text-center feature-mini-box">
                                <div class="fs-4 mb-1">📦</div>
                                <small class="fw-bold text-dark d-block">Manage Inventory</small>
                            </div>
                        </div>
                        <div class="col-4">
                            <div class="p-3 border rounded bg-white shadow-sm text-center feature-mini-box">
                                <div class="fs-4 mb-1">📄</div>
                                <small class="fw-bold text-dark d-block">Billing & Invoices</small>
                            </div>
                        </div>
                        <div class="col-4">
                            <div class="p-3 border rounded bg-white shadow-sm text-center feature-mini-box">
                                <div class="fs-4 mb-1">👥</div>
                                <small class="fw-bold text-dark d-block">Staff Management</small>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </div>

        <!-- ================= TERMS & CONDITIONS MODAL (POPUP) ================= -->
        <div class="modal fade" id="termsModal" tabindex="-1" aria-labelledby="termsModalLabel" aria-hidden="true">
            <div class="modal-dialog modal-dialog-centered modal-dialog-scrollable">
                <div class="modal-content text-dark">
                    <div class="modal-header">
                        <h5 class="modal-title fw-bold" id="termsModalLabel">Stockify Terms & Conditions</h5>
                        <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                    </div>
                    <div class="modal-body text-start" style="font-family: Arial, sans-serif;">
                        <h6 class="fw-bold text-primary">1. Acceptance of Terms</h6>
                        <p class="small text-muted mb-4">By registering an account on Stockify, you agree to abide by these terms. Stockify provides software tools to manage your shop's inventory, billing, and reporting.</p>
                        
                        <h6 class="fw-bold text-primary">2. Data Privacy & Security</h6>
                        <p class="small text-muted mb-4">We respect your shop's privacy. All your inventory, customer, and supplier data is stored securely. We do not sell or share your business data with third parties.</p>
                        
                        <h6 class="fw-bold text-primary">3. User Responsibilities</h6>
                        <p class="small text-muted mb-4">You are responsible for maintaining the confidentiality of your password and account details. Any activity occurring under your account is your sole responsibility.</p>
                        
                        <h6 class="fw-bold text-primary">4. Service Modifications</h6>
                        <p class="small text-muted mb-0">Stockify reserves the right to modify or discontinue any feature with prior notice. We constantly update the platform to provide a better experience.</p>
                    </div>
                    <div class="modal-footer bg-light">
                        <!--if this button click than modal off and checkbox tick -->
                        <button type="button" class="btn btn-primary px-4 fw-bold" data-bs-dismiss="modal" onclick="document.getElementById('<%= chkTerms.ClientID %>').checked = true;">OK, I Agree</button>
                    </div>
                </div>
            </div>
        </div>
        <!-- ==================================================================== -->

    </form>

    <!-- Bootstrap JS -->
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>