namespace StockifyWeb
{
    public partial class Billing
    {
        protected global::System.Web.UI.WebControls.Literal litNextBillNo;
        protected global::System.Web.UI.WebControls.Literal litCashierName;
        protected global::System.Web.UI.WebControls.Label lblMessage;
        protected global::System.Web.UI.WebControls.Panel pnlProdSearch;
        protected global::System.Web.UI.WebControls.TextBox txtSearchProduct;
        protected global::System.Web.UI.WebControls.Button btnSearchProduct;
        protected global::System.Web.UI.WebControls.Panel pnlBarcodeScan;
        protected global::System.Web.UI.WebControls.TextBox txtScanBarcode;
        protected global::System.Web.UI.WebControls.Button btnScanBarcode;
        protected global::System.Web.UI.WebControls.Repeater rptProducts;
        protected global::System.Web.UI.WebControls.PlaceHolder phNoPosProducts;
        protected global::System.Web.UI.WebControls.Literal litCartCount;
        protected global::System.Web.UI.WebControls.LinkButton btnClearCart;
        protected global::System.Web.UI.WebControls.Repeater rptCart;
        protected global::System.Web.UI.WebControls.PlaceHolder phEmptyCart;
        protected global::System.Web.UI.WebControls.DropDownList ddlCustomer;
        protected global::System.Web.UI.WebControls.TextBox txtDiscount;
        protected global::System.Web.UI.WebControls.Button btnApplyDiscount;
        protected global::System.Web.UI.WebControls.DropDownList ddlPaymentMethod;
        protected global::System.Web.UI.WebControls.TextBox txtPaidAmount;
        protected global::System.Web.UI.WebControls.Literal litSubtotal;
        protected global::System.Web.UI.WebControls.Literal litDiscountPct;
        protected global::System.Web.UI.WebControls.Literal litDiscountAmt;
        protected global::System.Web.UI.WebControls.Literal litGstAmount;
        protected global::System.Web.UI.WebControls.Literal litGrandTotal;
        protected global::System.Web.UI.WebControls.Literal litDueAmount;
        protected global::System.Web.UI.WebControls.LinkButton btnGenerateInvoice;
        protected global::System.Web.UI.WebControls.TextBox txtBillSearch;
        protected global::System.Web.UI.WebControls.Button btnBillSearch;
        protected global::System.Web.UI.WebControls.Repeater rptInvoices;
        protected global::System.Web.UI.WebControls.PlaceHolder phNoInvoices;
    }
}
