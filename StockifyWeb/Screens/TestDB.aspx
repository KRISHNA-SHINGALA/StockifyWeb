<%@ Page Language="C#" AutoEventWireup="true"
    CodeBehind="TestDB.aspx.cs"
    Inherits="StockifyWeb.TestDB" %>

<!DOCTYPE html>
<html>
<head runat="server">
    <title>Database Connection Test</title>
</head>
<body>
    <form id="form1" runat="server">
        <h2>Stockify Database Test</h2>

        <asp:Label ID="lblStatus"
            runat="server"
            Font-Size="Large">
        </asp:Label>

    </form>
</body>
</html>