namespace StockifyWeb
{
    public partial class Payments
    {
        protected global::System.Web.UI.WebControls.Label lblMessage;
        protected global::System.Web.UI.WebControls.Literal litTotalCollected;
        protected global::System.Web.UI.WebControls.Literal litTotalDue;
        protected global::System.Web.UI.WebControls.Literal litPendingCount;
        protected global::System.Web.UI.WebControls.TextBox txtSearch;
        protected global::System.Web.UI.WebControls.Button btnSearch;
        protected global::System.Web.UI.WebControls.Repeater rptPending;
        protected global::System.Web.UI.WebControls.PlaceHolder phNoPending;
        protected global::System.Web.UI.WebControls.DropDownList ddlPendingInvoice;
        protected global::System.Web.UI.WebControls.Literal litSelTotal;
        protected global::System.Web.UI.WebControls.Literal litSelPaid;
        protected global::System.Web.UI.WebControls.Literal litSelDue;
        protected global::System.Web.UI.WebControls.TextBox txtAmount;
        protected global::System.Web.UI.WebControls.DropDownList ddlMethod;
        protected global::System.Web.UI.WebControls.TextBox txtReference;
        protected global::System.Web.UI.WebControls.TextBox txtNotes;
        protected global::System.Web.UI.WebControls.LinkButton btnRecordPayment;
        protected global::System.Web.UI.WebControls.Repeater rptHistory;
        protected global::System.Web.UI.WebControls.PlaceHolder phNoHistory;
    }
}
