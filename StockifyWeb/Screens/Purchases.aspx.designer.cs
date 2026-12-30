namespace StockifyWeb
{
    public partial class Purchases
    {
        protected global::System.Web.UI.WebControls.Label lblMessage;
        protected global::System.Web.UI.WebControls.Literal litNextPoNo;
        protected global::System.Web.UI.WebControls.DropDownList ddlSupplier;
        protected global::System.Web.UI.WebControls.TextBox txtInvoiceNumber;
        protected global::System.Web.UI.WebControls.TextBox txtPurchaseDate;
        protected global::System.Web.UI.WebControls.DropDownList ddlPaymentStatus;
        protected global::System.Web.UI.WebControls.DropDownList ddlStatus;
        protected global::System.Web.UI.WebControls.DropDownList ddlProduct;
        protected global::System.Web.UI.WebControls.TextBox txtQuantity;
        protected global::System.Web.UI.WebControls.TextBox txtCostPrice;
        protected global::System.Web.UI.WebControls.DropDownList ddlGstSlab;
        protected global::System.Web.UI.WebControls.LinkButton btnAddItem;
        protected global::System.Web.UI.WebControls.Literal litCartTotal;
        protected global::System.Web.UI.WebControls.Repeater rptPoCart;
        protected global::System.Web.UI.WebControls.PlaceHolder phEmptyPoCart;
        protected global::System.Web.UI.WebControls.LinkButton btnAddPurchaseOrder;
        protected global::System.Web.UI.WebControls.Button btnClearForm;
        protected global::System.Web.UI.WebControls.Repeater rptPurchases;
        protected global::System.Web.UI.WebControls.PlaceHolder phNoPurchases;
    }
}
