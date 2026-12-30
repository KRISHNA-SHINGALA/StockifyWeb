using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Web.Optimization;
using System.Web.Routing;
using System.Web.Security;
using System.Web.SessionState;

namespace StockifyWeb
{
    public class Global : HttpApplication
    {
        void Application_Start(object sender, EventArgs e)
        {
            // Code that runs on application startup
            RouteConfig.RegisterRoutes(RouteTable.Routes);
            BundleConfig.RegisterBundles(BundleTable.Bundles);
        }

        void Application_BeginRequest(object sender, EventArgs e)
        {
            string appPath = Request.AppRelativeCurrentExecutionFilePath;
            if (string.Equals(appPath, "~/", StringComparison.OrdinalIgnoreCase) ||
                string.Equals(appPath, "~/Default.aspx", StringComparison.OrdinalIgnoreCase))
            {
                Response.Redirect("~/Screens/Default.aspx", false);
                Context.ApplicationInstance.CompleteRequest();
            }
        }
    }
}