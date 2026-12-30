using System;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI;
using System.Web.UI.WebControls;
using StockifyWeb.DAL;

namespace StockifyWeb
{
    public partial class Billing : Page
    {
        private const string CartSessionKey = "Stockify_PosCart";

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!SecurityHelper.RequireLogin(this)) return;

            if (!IsPostBack)
            {
                litCashierName.Text = Server.HtmlEncode(SecurityHelper.GetFullName(Session));
                litNextBillNo.Text = GenerateNextInvoiceNumber();
                BindCustomers();
                BindPosProducts();
                BindCart(true);
                BindInvoices();
            }
        }

        private DataTable GetCart()
        {
            DataTable dt = Session[CartSessionKey] as DataTable;
            if (dt == null)
            {
                dt = new DataTable();
                dt.Columns.Add("ProductID", typeof(int));
                dt.Columns.Add("ProductName", typeof(string));
                dt.Columns.Add("SellingPrice", typeof(decimal));
                dt.Columns.Add("GSTSlab", typeof(decimal));
                dt.Columns.Add("Quantity", typeof(int));
                dt.Columns.Add("MaxStock", typeof(int));
                dt.Columns.Add("ItemTotal", typeof(decimal));
                Session[CartSessionKey] = dt;
            }
            return dt;
        }

        private string GenerateNextInvoiceNumber()
        {
            string prefix = Convert.ToString(DBConnection.ExecuteScalar("SELECT TOP 1 InvoicePrefix FROM dbo.Settings"));
            if (string.IsNullOrWhiteSpace(prefix)) prefix = "INV-";
            int nextNum = DBConnection.ToInt(DBConnection.ExecuteScalar(
                "SELECT ISNULL(MAX(TRY_CAST(SUBSTRING(InvoiceNumber, LEN(@Prefix) + 1, 20) AS INT)), 20840) + 1 FROM dbo.Invoices WHERE InvoiceNumber LIKE @Prefix + '%'",
                new SqlParameter("@Prefix", prefix)), 20841);
            return prefix + nextNum;
        }

        private void BindCustomers()
        {
            DataTable dt = DBConnection.ExecuteDataTable("SELECT CustomerID, FullName + ' (' + Phone + ')' AS DisplayName FROM dbo.Customers ORDER BY CustomerID ASC");
            ddlCustomer.DataSource = dt;
            ddlCustomer.DataTextField = "DisplayName";
            ddlCustomer.DataValueField = "CustomerID";
            ddlCustomer.DataBind();
        }

        private void BindPosProducts()
        {
            string search = txtSearchProduct.Text.Trim();
            DataTable dt = DBConnection.ExecuteDataTable(
                @"SELECT TOP 12 ProductID, ProductName, Category, SellingPrice, StockQuantity, GSTSlab, BarcodeSKU
                  FROM dbo.Products
                  WHERE Status = 'Active'
                    AND (@Search = '' OR ProductName LIKE '%' + @Search + '%' OR BrandName LIKE '%' + @Search + '%' OR BarcodeSKU LIKE '%' + @Search + '%')
                  ORDER BY CASE WHEN StockQuantity > 0 THEN 0 ELSE 1 END, ProductName ASC",
                new SqlParameter("@Search", search));

            rptProducts.DataSource = dt;
            rptProducts.DataBind();
            phNoPosProducts.Visible = dt.Rows.Count == 0;
        }

        private void BindInvoices()
        {
            string search = txtBillSearch.Text.Trim();
            DataTable dt = DBConnection.ExecuteDataTable(
                @"SELECT TOP 25 i.InvoiceID, i.InvoiceNumber, c.FullName AS CustomerName, i.InvoiceDate,
                         i.PaymentMethod, i.TotalPayable, i.PaidAmount, i.DueAmount, i.PaymentStatus
                  FROM dbo.Invoices i
                  INNER JOIN dbo.Customers c ON i.CustomerID = c.CustomerID
                  WHERE (@Search = '' OR i.InvoiceNumber LIKE '%' + @Search + '%' OR c.FullName LIKE '%' + @Search + '%')
                  ORDER BY i.InvoiceDate DESC, i.InvoiceID DESC",
                new SqlParameter("@Search", search));
            rptInvoices.DataSource = dt;
            rptInvoices.DataBind();
            phNoInvoices.Visible = dt.Rows.Count == 0;
        }

        protected void btnSearchProduct_Click(object sender, EventArgs e)
        {
            BindPosProducts();
        }

        protected void btnScanBarcode_Click(object sender, EventArgs e)
        {
            string code = txtScanBarcode.Text.Trim();
            if (string.IsNullOrEmpty(code)) return;

            DataTable dt = DBConnection.ExecuteDataTable(
                "SELECT ProductID FROM dbo.Products WHERE Status = 'Active' AND LOWER(BarcodeSKU) = LOWER(@Code)",
                new SqlParameter("@Code", code));

            if (dt.Rows.Count == 0)
            {
                SecurityHelper.ShowMessage(lblMessage, "No active product found with code '" + code + "'.", false);
                return;
            }

            AddProductToCart(Convert.ToInt32(dt.Rows[0]["ProductID"]));
            txtScanBarcode.Text = "";
        }

        protected void rptProducts_ItemCommand(object source, RepeaterCommandEventArgs e)
        {
            if (e.CommandName == "AddToCart")
            {
                int productId = DBConnection.ToInt(e.CommandArgument);
                AddProductToCart(productId);
            }
        }

        private void AddProductToCart(int productId)
        {
            DataTable dtProd = DBConnection.ExecuteDataTable(
                "SELECT ProductID, ProductName, SellingPrice, GSTSlab, StockQuantity FROM dbo.Products WHERE ProductID = @Id AND Status = 'Active'",
                new SqlParameter("@Id", productId));

            if (dtProd.Rows.Count == 0) return;

            DataRow p = dtProd.Rows[0];
            int stock = Convert.ToInt32(p["StockQuantity"]);
            if (stock <= 0)
            {
                SecurityHelper.ShowMessage(lblMessage, "'" + p["ProductName"] + "' is out of stock and cannot be sold.", false);
                return;
            }

            DataTable cart = GetCart();
            DataRow existing = null;
            foreach (DataRow row in cart.Rows)
            {
                if (Convert.ToInt32(row["ProductID"]) == productId)
                {
                    existing = row;
                    break;
                }
            }

            decimal price = Convert.ToDecimal(p["SellingPrice"]);
            decimal gst = Convert.ToDecimal(p["GSTSlab"]);

            if (existing != null)
            {
                int newQty = Convert.ToInt32(existing["Quantity"]) + 1;
                if (newQty > stock)
                {
                    SecurityHelper.ShowMessage(lblMessage, "Cannot exceed available stock (" + stock + ") for '" + p["ProductName"] + "'.", false);
                    return;
                }
                existing["Quantity"] = newQty;
                existing["MaxStock"] = stock;
                existing["ItemTotal"] = newQty * price;
            }
            else
            {
                DataRow nr = cart.NewRow();
                nr["ProductID"] = productId;
                nr["ProductName"] = p["ProductName"].ToString();
                nr["SellingPrice"] = price;
                nr["GSTSlab"] = gst;
                nr["Quantity"] = 1;
                nr["MaxStock"] = stock;
                nr["ItemTotal"] = price;
                cart.Rows.Add(nr);
            }

            lblMessage.Visible = false;
            BindCart(true);
        }

        protected void rptCart_ItemCommand(object source, RepeaterCommandEventArgs e)
        {
            int productId = DBConnection.ToInt(e.CommandArgument);
            DataTable cart = GetCart();

            for (int i = cart.Rows.Count - 1; i >= 0; i--)
            {
                DataRow r = cart.Rows[i];
                if (Convert.ToInt32(r["ProductID"]) != productId) continue;

                int qty = Convert.ToInt32(r["Quantity"]);
                int maxStock = Convert.ToInt32(r["MaxStock"]);
                decimal price = Convert.ToDecimal(r["SellingPrice"]);

                if (e.CommandName == "Increase")
                {
                    if (qty + 1 > maxStock)
                    {
                        SecurityHelper.ShowMessage(lblMessage, "Cannot sell more than available stock (" + maxStock + ") for '" + r["ProductName"] + "'.", false);
                        return;
                    }
                    r["Quantity"] = qty + 1;
                    r["ItemTotal"] = (qty + 1) * price;
                }
                else if (e.CommandName == "Decrease")
                {
                    if (qty <= 1)
                        cart.Rows.RemoveAt(i);
                    else
                    {
                        r["Quantity"] = qty - 1;
                        r["ItemTotal"] = (qty - 1) * price;
                    }
                }
                else if (e.CommandName == "Remove")
                {
                    cart.Rows.RemoveAt(i);
                }
                break;
            }

            BindCart(true);
        }

        protected void btnClearCart_Click(object sender, EventArgs e)
        {
            Session[CartSessionKey] = null;
            BindCart(true);
        }

        protected void txtDiscount_TextChanged(object sender, EventArgs e)
        {
            BindCart(true);
        }

        protected void txtPaidAmount_TextChanged(object sender, EventArgs e)
        {
            BindCart(false);
        }

        private void CalculateTotals(out decimal subtotal, out decimal discountPct, out decimal discountAmt, out decimal gstAmount, out decimal grandTotal)
        {
            DataTable cart = GetCart();
            subtotal = 0m;
            decimal rawGst = 0m;

            foreach (DataRow r in cart.Rows)
            {
                decimal lineTotal = Convert.ToDecimal(r["ItemTotal"]);
                decimal gstPct = Convert.ToDecimal(r["GSTSlab"]);
                subtotal += lineTotal;
                rawGst += lineTotal * (gstPct / 100m);
            }

            discountPct = DBConnection.ToDecimal(txtDiscount.Text);
            if (discountPct < 0) discountPct = 0;
            if (discountPct > 100) discountPct = 100;

            discountAmt = Math.Round(subtotal * (discountPct / 100m), 2);
            gstAmount = Math.Round(rawGst * (1m - (discountPct / 100m)), 2);
            grandTotal = Math.Round(subtotal - discountAmt + gstAmount, 2);
        }

        private void BindCart(bool resetPaidToGrandTotal)
        {
            DataTable cart = GetCart();
            rptCart.DataSource = cart;
            rptCart.DataBind();

            phEmptyCart.Visible = cart.Rows.Count == 0;
            litCartCount.Text = cart.Rows.Count + " line item" + (cart.Rows.Count == 1 ? "" : "s");

            decimal subtotal, discountPct, discountAmt, gstAmount, grandTotal;
            CalculateTotals(out subtotal, out discountPct, out discountAmt, out gstAmount, out grandTotal);

            litSubtotal.Text = subtotal.ToString("N2");
            litDiscountPct.Text = discountPct.ToString("0.##");
            litDiscountAmt.Text = discountAmt.ToString("N2");
            litGstAmount.Text = gstAmount.ToString("N2");
            litGrandTotal.Text = grandTotal.ToString("N2");

            if (resetPaidToGrandTotal)
            {
                txtPaidAmount.Text = grandTotal.ToString("0.00");
            }

            decimal paid = DBConnection.ToDecimal(txtPaidAmount.Text);
            if (paid < 0) paid = 0;
            if (paid > grandTotal) paid = grandTotal;
            decimal due = Math.Round(grandTotal - paid, 2);
            litDueAmount.Text = due.ToString("N2");
        }

        protected void btnGenerateInvoice_Click(object sender, EventArgs e)
        {
            if (!Page.IsValid) return;

            DataTable cart = GetCart();
            if (cart.Rows.Count == 0)
            {
                SecurityHelper.ShowMessage(lblMessage, "Please add at least one product to the cart before generating a bill.", false);
                return;
            }

            int customerId = DBConnection.ToInt(ddlCustomer.SelectedValue);
            if (customerId <= 0)
            {
                SecurityHelper.ShowMessage(lblMessage, "Please select a customer.", false);
                return;
            }

            decimal subtotal, discountPct, discountAmt, gstAmount, grandTotal;
            CalculateTotals(out subtotal, out discountPct, out discountAmt, out gstAmount, out grandTotal);

            decimal paidAmount = DBConnection.ToDecimal(txtPaidAmount.Text, -1m);
            if (paidAmount < 0 || paidAmount > grandTotal)
            {
                SecurityHelper.ShowMessage(lblMessage, "Paid amount must be between ₹0 and Grand Total (₹" + grandTotal.ToString("N2") + ").", false);
                return;
            }

            decimal dueAmount = Math.Round(grandTotal - paidAmount, 2);
            string paymentStatus = dueAmount == 0 ? "Paid" : (paidAmount > 0 ? "Partial" : "Pending");
            string paymentMethod = ddlPaymentMethod.SelectedValue;
            int? cashierId = SecurityHelper.GetEmployeeId(Session);

            try
            {
                int newInvoiceId = 0;
                string invoiceNo = GenerateNextInvoiceNumber();

                using (SqlConnection con = DBConnection.GetConnection())
                {
                    con.Open();
                    using (SqlTransaction tx = con.BeginTransaction())
                    {
                        try
                        {
                            // 1. Validate live stock for every item using row locks
                            foreach (DataRow item in cart.Rows)
                            {
                                int pid = Convert.ToInt32(item["ProductID"]);
                                int reqQty = Convert.ToInt32(item["Quantity"]);
                                using (SqlCommand chk = new SqlCommand("SELECT StockQuantity, ProductName FROM dbo.Products WITH (UPDLOCK) WHERE ProductID = @Pid", con, tx))
                                {
                                    chk.Parameters.AddWithValue("@Pid", pid);
                                    using (SqlDataReader dr = chk.ExecuteReader())
                                    {
                                        if (!dr.Read())
                                            throw new InvalidOperationException("Product not found.");
                                        int liveStock = Convert.ToInt32(dr["StockQuantity"]);
                                        string pName = dr["ProductName"].ToString();
                                        if (liveStock < reqQty)
                                            throw new InvalidOperationException("Insufficient stock for '" + pName + "'. Available: " + liveStock + ", Requested: " + reqQty);
                                    }
                                }
                            }

                            // 2. Insert Invoice
                            string sqlInv = @"
                                INSERT INTO dbo.Invoices
                                (InvoiceNumber, CustomerID, CashierID, Subtotal, DiscountPercent, DiscountAmount, GSTAmount,
                                 TotalPayable, PaidAmount, DueAmount, PaymentMethod, PaymentStatus)
                                VALUES
                                (@No, @CustId, @CashierId, @Sub, @DiscPct, @DiscAmt, @Gst, @Total, @Paid, @Due, @Method, @Status);
                                SELECT SCOPE_IDENTITY();";

                            using (SqlCommand cmdInv = new SqlCommand(sqlInv, con, tx))
                            {
                                cmdInv.Parameters.AddWithValue("@No", invoiceNo);
                                cmdInv.Parameters.AddWithValue("@CustId", customerId);
                                cmdInv.Parameters.AddWithValue("@CashierId", cashierId.HasValue ? (object)cashierId.Value : DBNull.Value);
                                cmdInv.Parameters.AddWithValue("@Sub", subtotal);
                                cmdInv.Parameters.AddWithValue("@DiscPct", discountPct);
                                cmdInv.Parameters.AddWithValue("@DiscAmt", discountAmt);
                                cmdInv.Parameters.AddWithValue("@Gst", gstAmount);
                                cmdInv.Parameters.AddWithValue("@Total", grandTotal);
                                cmdInv.Parameters.AddWithValue("@Paid", paidAmount);
                                cmdInv.Parameters.AddWithValue("@Due", dueAmount);
                                cmdInv.Parameters.AddWithValue("@Method", paymentMethod);
                                cmdInv.Parameters.AddWithValue("@Status", paymentStatus);
                                newInvoiceId = Convert.ToInt32(cmdInv.ExecuteScalar());
                            }

                            // 3. Insert InvoiceItems, decrease Product stock, and insert StockTransactions
                            foreach (DataRow item in cart.Rows)
                            {
                                int pid = Convert.ToInt32(item["ProductID"]);
                                int qty = Convert.ToInt32(item["Quantity"]);
                                decimal price = Convert.ToDecimal(item["SellingPrice"]);
                                decimal gst = Convert.ToDecimal(item["GSTSlab"]);
                                decimal itemTotal = Convert.ToDecimal(item["ItemTotal"]);

                                using (SqlCommand cmdItem = new SqlCommand(
                                    @"INSERT INTO dbo.InvoiceItems (InvoiceID, ProductID, Quantity, SellingPrice, GSTSlab, ItemTotal)
                                      VALUES (@InvId, @Pid, @Qty, @Price, @Gst, @Total)", con, tx))
                                {
                                    cmdItem.Parameters.AddWithValue("@InvId", newInvoiceId);
                                    cmdItem.Parameters.AddWithValue("@Pid", pid);
                                    cmdItem.Parameters.AddWithValue("@Qty", qty);
                                    cmdItem.Parameters.AddWithValue("@Price", price);
                                    cmdItem.Parameters.AddWithValue("@Gst", gst);
                                    cmdItem.Parameters.AddWithValue("@Total", itemTotal);
                                    cmdItem.ExecuteNonQuery();
                                }

                                using (SqlCommand cmdStock = new SqlCommand(
                                    "UPDATE dbo.Products SET StockQuantity = StockQuantity - @Qty, UpdatedDate = GETDATE() WHERE ProductID = @Pid", con, tx))
                                {
                                    cmdStock.Parameters.AddWithValue("@Qty", qty);
                                    cmdStock.Parameters.AddWithValue("@Pid", pid);
                                    cmdStock.ExecuteNonQuery();
                                }

                                using (SqlCommand cmdTx = new SqlCommand(
                                    @"INSERT INTO dbo.StockTransactions (ProductID, TransactionType, Quantity, ReferenceID, ReferenceType, Remarks)
                                      VALUES (@Pid, 'Sale', @NegQty, @InvId, 'Invoice', @Remarks)", con, tx))
                                {
                                    cmdTx.Parameters.AddWithValue("@Pid", pid);
                                    cmdTx.Parameters.AddWithValue("@NegQty", -qty);
                                    cmdTx.Parameters.AddWithValue("@InvId", newInvoiceId);
                                    cmdTx.Parameters.AddWithValue("@Remarks", "Sold on " + invoiceNo);
                                    cmdTx.ExecuteNonQuery();
                                }
                            }

                            // 4. Record Payment if PaidAmount > 0
                            if (paidAmount > 0)
                            {
                                using (SqlCommand cmdPay = new SqlCommand(
                                    @"INSERT INTO dbo.Payments (InvoiceID, Amount, PaymentMethod, TransactionReference, Notes)
                                      VALUES (@InvId, @Amt, @Method, @Ref, @Notes)", con, tx))
                                {
                                    cmdPay.Parameters.AddWithValue("@InvId", newInvoiceId);
                                    cmdPay.Parameters.AddWithValue("@Amt", paidAmount);
                                    cmdPay.Parameters.AddWithValue("@Method", paymentMethod);
                                    cmdPay.Parameters.AddWithValue("@Ref", invoiceNo + "-PAY");
                                    cmdPay.Parameters.AddWithValue("@Notes", dueAmount == 0 ? "Full payment at billing counter" : "Initial partial payment at billing counter");
                                    cmdPay.ExecuteNonQuery();
                                }
                            }

                            // 5. Update Customer Balance if DueAmount > 0
                            if (dueAmount > 0)
                            {
                                using (SqlCommand cmdCust = new SqlCommand(
                                    "UPDATE dbo.Customers SET CurrentBalance = CurrentBalance + @Due WHERE CustomerID = @CustId", con, tx))
                                {
                                    cmdCust.Parameters.AddWithValue("@Due", dueAmount);
                                    cmdCust.Parameters.AddWithValue("@CustId", customerId);
                                    cmdCust.ExecuteNonQuery();
                                }
                            }

                            tx.Commit();
                        }
                        catch
                        {
                            tx.Rollback();
                            throw;
                        }
                    }
                }

                Session[CartSessionKey] = null;
                Response.Redirect("~/Screens/InvoiceDetails.aspx?id=" + newInvoiceId + "&created=1", false);
                Context.ApplicationInstance.CompleteRequest();
            }
            catch (InvalidOperationException ex)
            {
                SecurityHelper.ShowMessage(lblMessage, ex.Message, false);
                BindPosProducts();
            }
            catch (Exception ex)
            {
                SecurityHelper.ShowMessage(lblMessage, SecurityHelper.FormatSafeError(ex, "Unable to generate invoice."), false);
            }
        }

        protected void btnBillSearch_Click(object sender, EventArgs e)
        {
            BindInvoices();
        }
    }
}
