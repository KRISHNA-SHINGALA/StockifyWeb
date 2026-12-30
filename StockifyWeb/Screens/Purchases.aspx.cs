using System;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI;
using System.Web.UI.WebControls;
using StockifyWeb.DAL;

namespace StockifyWeb
{
    public partial class Purchases : Page
    {
        private const string PoCartSessionKey = "Stockify_PoCart";

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!SecurityHelper.RequireLogin(this)) return;

            if (!IsPostBack)
            {
                txtPurchaseDate.Text = DateTime.Today.ToString("yyyy-MM-dd");
                litNextPoNo.Text = GenerateNextPoNumber();
                BindDropdowns();
                BindPoCart();
                BindPurchases();
            }
        }

        private DataTable GetPoCart()
        {
            DataTable dt = Session[PoCartSessionKey] as DataTable;
            if (dt == null)
            {
                dt = new DataTable();
                dt.Columns.Add("ProductID", typeof(int));
                dt.Columns.Add("ProductName", typeof(string));
                dt.Columns.Add("Quantity", typeof(int));
                dt.Columns.Add("CostPrice", typeof(decimal));
                dt.Columns.Add("GSTSlab", typeof(decimal));
                dt.Columns.Add("SubTotal", typeof(decimal));
                Session[PoCartSessionKey] = dt;
            }
            return dt;
        }

        private string GenerateNextPoNumber()
        {
            int nextNum = DBConnection.ToInt(DBConnection.ExecuteScalar(
                "SELECT ISNULL(MAX(TRY_CAST(SUBSTRING(PONumber, 4, 20) AS INT)), 4470) + 1 FROM dbo.PurchaseOrders WHERE PONumber LIKE 'PO-%'"), 4471);
            return "PO-" + nextNum;
        }

        private void BindDropdowns()
        {
            DataTable dtSup = DBConnection.ExecuteDataTable("SELECT SupplierID, SupplierName FROM dbo.Suppliers WHERE Status <> 'Inactive' ORDER BY SupplierName ASC");
            ddlSupplier.DataSource = dtSup;
            ddlSupplier.DataTextField = "SupplierName";
            ddlSupplier.DataValueField = "SupplierID";
            ddlSupplier.DataBind();
            ddlSupplier.Items.Insert(0, new ListItem("Select Supplier...", ""));

            DataTable dtProd = DBConnection.ExecuteDataTable("SELECT ProductID, ProductName + ' (' + BarcodeSKU + ')' AS DisplayName FROM dbo.Products ORDER BY ProductName ASC");
            ddlProduct.DataSource = dtProd;
            ddlProduct.DataTextField = "DisplayName";
            ddlProduct.DataValueField = "ProductID";
            ddlProduct.DataBind();
            ddlProduct.Items.Insert(0, new ListItem("Select Product...", ""));
        }

        protected void ddlProduct_SelectedIndexChanged(object sender, EventArgs e)
        {
            int pid = DBConnection.ToInt(ddlProduct.SelectedValue);
            if (pid <= 0) return;

            DataTable dt = DBConnection.ExecuteDataTable("SELECT PurchasePrice, GSTSlab FROM dbo.Products WHERE ProductID = @Id", new SqlParameter("@Id", pid));
            if (dt.Rows.Count > 0)
            {
                txtCostPrice.Text = Convert.ToDecimal(dt.Rows[0]["PurchasePrice"]).ToString("0.00");
                string gst = Convert.ToDecimal(dt.Rows[0]["GSTSlab"]).ToString("0");
                if (ddlGstSlab.Items.FindByValue(gst) != null)
                    ddlGstSlab.SelectedValue = gst;
            }
        }

        protected void btnAddItem_Click(object sender, EventArgs e)
        {
            AddCurrentSelectionToCart();
        }

        private bool AddCurrentSelectionToCart()
        {
            int pid = DBConnection.ToInt(ddlProduct.SelectedValue);
            int qty = DBConnection.ToInt(txtQuantity.Text);
            decimal cost = DBConnection.ToDecimal(txtCostPrice.Text);
            decimal gst = DBConnection.ToDecimal(ddlGstSlab.SelectedValue);

            if (pid <= 0 || qty <= 0 || cost <= 0)
            {
                SecurityHelper.ShowMessage(lblMessage, "Select a product and enter valid positive Quantity and Cost Price.", false);
                return false;
            }

            string pName = ddlProduct.SelectedItem.Text;
            decimal lineSub = Math.Round(qty * cost * (1m + gst / 100m), 2);

            DataTable cart = GetPoCart();
            DataRow existing = null;
            foreach (DataRow row in cart.Rows)
            {
                if (Convert.ToInt32(row["ProductID"]) == pid)
                {
                    existing = row;
                    break;
                }
            }

            if (existing != null)
            {
                int newQty = Convert.ToInt32(existing["Quantity"]) + qty;
                existing["Quantity"] = newQty;
                existing["CostPrice"] = cost;
                existing["GSTSlab"] = gst;
                existing["SubTotal"] = Math.Round(newQty * cost * (1m + gst / 100m), 2);
            }
            else
            {
                DataRow nr = cart.NewRow();
                nr["ProductID"] = pid;
                nr["ProductName"] = pName;
                nr["Quantity"] = qty;
                nr["CostPrice"] = cost;
                nr["GSTSlab"] = gst;
                nr["SubTotal"] = lineSub;
                cart.Rows.Add(nr);
            }

            lblMessage.Visible = false;
            BindPoCart();
            return true;
        }

        protected void rptPoCart_ItemCommand(object source, RepeaterCommandEventArgs e)
        {
            if (e.CommandName == "RemoveItem")
            {
                int pid = DBConnection.ToInt(e.CommandArgument);
                DataTable cart = GetPoCart();
                for (int i = cart.Rows.Count - 1; i >= 0; i--)
                {
                    if (Convert.ToInt32(cart.Rows[i]["ProductID"]) == pid)
                    {
                        cart.Rows.RemoveAt(i);
                        break;
                    }
                }
                BindPoCart();
            }
        }

        private void BindPoCart()
        {
            DataTable cart = GetPoCart();
            rptPoCart.DataSource = cart;
            rptPoCart.DataBind();
            phEmptyPoCart.Visible = cart.Rows.Count == 0;

            decimal total = 0m;
            foreach (DataRow r in cart.Rows)
                total += Convert.ToDecimal(r["SubTotal"]);

            litCartTotal.Text = total.ToString("N2");
        }

        protected void btnAddPurchaseOrder_Click(object sender, EventArgs e)
        {
            int supplierId = DBConnection.ToInt(ddlSupplier.SelectedValue);
            if (supplierId <= 0)
            {
                SecurityHelper.ShowMessage(lblMessage, "Please select a supplier.", false);
                return;
            }

            DataTable cart = GetPoCart();
            if (cart.Rows.Count == 0)
            {
                if (!AddCurrentSelectionToCart()) return;
                cart = GetPoCart();
            }

            DateTime poDate;
            if (!DateTime.TryParse(txtPurchaseDate.Text, out poDate))
                poDate = DateTime.Today;

            string supplierInv = txtInvoiceNumber.Text.Trim();
            string paymentStatus = ddlPaymentStatus.SelectedValue;
            string orderStatus = ddlStatus.SelectedValue;

            decimal totalAmount = 0m;
            foreach (DataRow r in cart.Rows)
                totalAmount += Convert.ToDecimal(r["SubTotal"]);

            decimal paidAmount = paymentStatus == "Paid" ? totalAmount : 0m;
            string poNumber = GenerateNextPoNumber();

            try
            {
                using (SqlConnection con = DBConnection.GetConnection())
                {
                    con.Open();
                    using (SqlTransaction tx = con.BeginTransaction())
                    {
                        try
                        {
                            int newPoId;
                            using (SqlCommand cmdPo = new SqlCommand(
                                @"INSERT INTO dbo.PurchaseOrders
                                  (PONumber, SupplierID, SupplierInvoiceNo, PurchaseDate, TotalAmount, PaidAmount, PaymentStatus, Status)
                                  VALUES (@PoNo, @SupId, @SupInv, @Date, @Total, @Paid, @PayStatus, @Status);
                                  SELECT SCOPE_IDENTITY();", con, tx))
                            {
                                cmdPo.Parameters.AddWithValue("@PoNo", poNumber);
                                cmdPo.Parameters.AddWithValue("@SupId", supplierId);
                                cmdPo.Parameters.AddWithValue("@SupInv", string.IsNullOrEmpty(supplierInv) ? (object)DBNull.Value : supplierInv);
                                cmdPo.Parameters.AddWithValue("@Date", poDate.Date);
                                cmdPo.Parameters.AddWithValue("@Total", totalAmount);
                                cmdPo.Parameters.AddWithValue("@Paid", paidAmount);
                                cmdPo.Parameters.AddWithValue("@PayStatus", paymentStatus);
                                cmdPo.Parameters.AddWithValue("@Status", orderStatus);
                                newPoId = Convert.ToInt32(cmdPo.ExecuteScalar());
                            }

                            foreach (DataRow item in cart.Rows)
                            {
                                int pid = Convert.ToInt32(item["ProductID"]);
                                int qty = Convert.ToInt32(item["Quantity"]);
                                decimal cost = Convert.ToDecimal(item["CostPrice"]);
                                decimal gst = Convert.ToDecimal(item["GSTSlab"]);
                                decimal sub = Convert.ToDecimal(item["SubTotal"]);

                                using (SqlCommand cmdItem = new SqlCommand(
                                    @"INSERT INTO dbo.PurchaseOrderItems (POID, ProductID, Quantity, CostPrice, GSTSlab, SubTotal)
                                      VALUES (@PoId, @Pid, @Qty, @Cost, @Gst, @Sub)", con, tx))
                                {
                                    cmdItem.Parameters.AddWithValue("@PoId", newPoId);
                                    cmdItem.Parameters.AddWithValue("@Pid", pid);
                                    cmdItem.Parameters.AddWithValue("@Qty", qty);
                                    cmdItem.Parameters.AddWithValue("@Cost", cost);
                                    cmdItem.Parameters.AddWithValue("@Gst", gst);
                                    cmdItem.Parameters.AddWithValue("@Sub", sub);
                                    cmdItem.ExecuteNonQuery();
                                }

                                if (orderStatus == "Received")
                                {
                                    using (SqlCommand cmdStock = new SqlCommand(
                                        @"UPDATE dbo.Products
                                          SET StockQuantity = StockQuantity + @Qty,
                                              PurchasePrice = @Cost,
                                              UpdatedDate = GETDATE()
                                          WHERE ProductID = @Pid", con, tx))
                                    {
                                        cmdStock.Parameters.AddWithValue("@Qty", qty);
                                        cmdStock.Parameters.AddWithValue("@Cost", cost);
                                        cmdStock.Parameters.AddWithValue("@Pid", pid);
                                        cmdStock.ExecuteNonQuery();
                                    }

                                    using (SqlCommand cmdTx = new SqlCommand(
                                        @"INSERT INTO dbo.StockTransactions (ProductID, TransactionType, Quantity, ReferenceID, ReferenceType, Remarks)
                                          VALUES (@Pid, 'Purchase', @Qty, @PoId, 'PurchaseOrder', @Remarks)", con, tx))
                                    {
                                        cmdTx.Parameters.AddWithValue("@Pid", pid);
                                        cmdTx.Parameters.AddWithValue("@Qty", qty);
                                        cmdTx.Parameters.AddWithValue("@PoId", newPoId);
                                        cmdTx.Parameters.AddWithValue("@Remarks", poNumber + " Stock Received");
                                        cmdTx.ExecuteNonQuery();
                                    }
                                }
                            }

                            decimal unpaid = totalAmount - paidAmount;
                            if (unpaid > 0)
                            {
                                using (SqlCommand cmdSup = new SqlCommand(
                                    "UPDATE dbo.Suppliers SET CurrentBalance = CurrentBalance + @Unpaid WHERE SupplierID = @SupId", con, tx))
                                {
                                    cmdSup.Parameters.AddWithValue("@Unpaid", unpaid);
                                    cmdSup.Parameters.AddWithValue("@SupId", supplierId);
                                    cmdSup.ExecuteNonQuery();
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

                ClearForm();
                litNextPoNo.Text = GenerateNextPoNumber();
                BindPurchases();
                SecurityHelper.ShowMessage(lblMessage, "Purchase Order " + poNumber + " saved successfully!", true);
            }
            catch (Exception ex)
            {
                SecurityHelper.ShowMessage(lblMessage, SecurityHelper.FormatSafeError(ex, "Unable to save purchase order."), false);
            }
        }

        protected void rptPurchases_ItemCommand(object source, RepeaterCommandEventArgs e)
        {
            if (e.CommandName == "MarkReceived")
            {
                int poId = DBConnection.ToInt(e.CommandArgument);
                if (poId <= 0) return;

                try
                {
                    using (SqlConnection con = DBConnection.GetConnection())
                    {
                        con.Open();
                        using (SqlTransaction tx = con.BeginTransaction())
                        {
                            try
                            {
                                string status = "";
                                string poNo = "";
                                using (SqlCommand chk = new SqlCommand("SELECT Status, PONumber FROM dbo.PurchaseOrders WITH (UPDLOCK) WHERE POID = @Id", con, tx))
                                {
                                    chk.Parameters.AddWithValue("@Id", poId);
                                    using (SqlDataReader dr = chk.ExecuteReader())
                                    {
                                        if (!dr.Read()) throw new InvalidOperationException("PO not found.");
                                        status = dr["Status"].ToString();
                                        poNo = dr["PONumber"].ToString();
                                    }
                                }

                                if (status != "Pending")
                                    throw new InvalidOperationException("Only pending purchase orders can be marked received.");

                                DataTable dtItems = new DataTable();
                                using (SqlCommand cmdItems = new SqlCommand("SELECT ProductID, Quantity, CostPrice FROM dbo.PurchaseOrderItems WHERE POID = @PoId", con, tx))
                                {
                                    cmdItems.Parameters.AddWithValue("@PoId", poId);
                                    using (SqlDataAdapter da = new SqlDataAdapter(cmdItems))
                                    {
                                        da.Fill(dtItems);
                                    }
                                }

                                foreach (DataRow r in dtItems.Rows)
                                {
                                    int pid = Convert.ToInt32(r["ProductID"]);
                                    int qty = Convert.ToInt32(r["Quantity"]);
                                    decimal cost = Convert.ToDecimal(r["CostPrice"]);

                                    using (SqlCommand cmdUpd = new SqlCommand(
                                        "UPDATE dbo.Products SET StockQuantity = StockQuantity + @Qty, PurchasePrice = @Cost, UpdatedDate = GETDATE() WHERE ProductID = @Pid", con, tx))
                                    {
                                        cmdUpd.Parameters.AddWithValue("@Qty", qty);
                                        cmdUpd.Parameters.AddWithValue("@Cost", cost);
                                        cmdUpd.Parameters.AddWithValue("@Pid", pid);
                                        cmdUpd.ExecuteNonQuery();
                                    }

                                    using (SqlCommand cmdLog = new SqlCommand(
                                        @"INSERT INTO dbo.StockTransactions (ProductID, TransactionType, Quantity, ReferenceID, ReferenceType, Remarks)
                                          VALUES (@Pid, 'Purchase', @Qty, @PoId, 'PurchaseOrder', @Remarks)", con, tx))
                                    {
                                        cmdLog.Parameters.AddWithValue("@Pid", pid);
                                        cmdLog.Parameters.AddWithValue("@Qty", qty);
                                        cmdLog.Parameters.AddWithValue("@PoId", poId);
                                        cmdLog.Parameters.AddWithValue("@Remarks", poNo + " marked Received");
                                        cmdLog.ExecuteNonQuery();
                                    }
                                }

                                using (SqlCommand cmdPo = new SqlCommand("UPDATE dbo.PurchaseOrders SET Status = 'Received' WHERE POID = @Id", con, tx))
                                {
                                    cmdPo.Parameters.AddWithValue("@Id", poId);
                                    cmdPo.ExecuteNonQuery();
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

                    BindPurchases();
                    SecurityHelper.ShowMessage(lblMessage, "Purchase Order marked Received and stock increased!", true);
                }
                catch (Exception ex)
                {
                    SecurityHelper.ShowMessage(lblMessage, SecurityHelper.FormatSafeError(ex, "Unable to receive purchase order."), false);
                }
            }
        }

        private void BindPurchases()
        {
            DataTable dt = DBConnection.ExecuteDataTable(
                @"SELECT po.POID, po.PONumber, s.SupplierName, po.PurchaseDate, po.TotalAmount, po.PaymentStatus, po.Status,
                         ISNULL((SELECT SUM(poi.Quantity) FROM dbo.PurchaseOrderItems poi WHERE poi.POID = po.POID), 0) AS TotalQty
                  FROM dbo.PurchaseOrders po
                  INNER JOIN dbo.Suppliers s ON po.SupplierID = s.SupplierID
                  ORDER BY po.POID DESC");
            rptPurchases.DataSource = dt;
            rptPurchases.DataBind();
            phNoPurchases.Visible = dt.Rows.Count == 0;
        }

        protected void btnClearForm_Click(object sender, EventArgs e)
        {
            ClearForm();
        }

        private void ClearForm()
        {
            Session[PoCartSessionKey] = null;
            ddlSupplier.SelectedIndex = 0;
            ddlProduct.SelectedIndex = 0;
            txtQuantity.Text = "1";
            txtCostPrice.Text = "";
            txtInvoiceNumber.Text = "";
            txtPurchaseDate.Text = DateTime.Today.ToString("yyyy-MM-dd");
            BindPoCart();
        }
    }
}
