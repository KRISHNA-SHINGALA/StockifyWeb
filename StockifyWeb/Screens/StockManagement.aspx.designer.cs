namespace StockifyWeb
{
    public partial class StockManagement
    {
        protected global::System.Web.UI.WebControls.Label lblMessage;
        protected global::System.Web.UI.WebControls.Repeater rptLowStock;
        protected global::System.Web.UI.WebControls.PlaceHolder phNoLow;
        protected global::System.Web.UI.WebControls.DropDownList ddlFilterType;
        protected global::System.Web.UI.WebControls.Repeater rptHistory;
        protected global::System.Web.UI.WebControls.PlaceHolder phNoHistory;
        protected global::System.Web.UI.WebControls.DropDownList ddlProduct;
        protected global::System.Web.UI.WebControls.Literal litCurrentStock;
        protected global::System.Web.UI.WebControls.DropDownList ddlTxType;
        protected global::System.Web.UI.WebControls.TextBox txtQty;
        protected global::System.Web.UI.WebControls.TextBox txtRemarks;
        protected global::System.Web.UI.WebControls.LinkButton btnUpdateStock;
    }
}
