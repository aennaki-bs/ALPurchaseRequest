report 50000 "Purchase Request"
{
    Caption = 'Purchase Request';
    UsageCategory = ReportsAndAnalysis;
    ApplicationArea = All;
    DefaultRenderingLayout = RdlcLayout;

    dataset
    {
        dataitem(PRHeader; "Purchase Request Header")
        {
            column(No_; "No.") { }
            column(Description; Description) { }
            column(RequesterID; "Requester ID") { }
            column(RequestDate; "Request Date") { }
            column(StatusText; Format(Status)) { }
            column(TotalAmount; "Total Amount") { }
            column(ApprovedBy; "Approved By") { }
            column(ApprovalDate; "Approval Date") { }
            column(RejectionReason; "Rejection Reason") { }

            column(CompanyName; CompanyName) { }
            column(CompanyAddress; CompanyAddress) { }
            column(CompanyCity; CompanyCity) { }
            column(CompanyPhone; CompanyPhone) { }
            column(CompanyEmail; CompanyEmail) { }

            dataitem(PRLine; "Purchase Request Line")
            {
                DataItemLink = "Request No." = field("No.");
                DataItemTableView = sorting("Request No.", "Line No.");

                column(LineNo_; "Line No.") { }
                column(ItemNo_; "Item No.") { }
                column(LineDescription; Description) { }
                column(Quantity; Quantity) { }
                column(UnitCost; "Unit Cost") { }
                column(LineAmount; "Line Amount") { }
            }
        }
    }

    requestpage
    {
        layout
        {
            area(Content)
            {
                group(Options)
                {
                    Caption = 'Options';
                    field(ShowApprovalDetails; ShowApprovalDetails)
                    {
                        ApplicationArea = All;
                        Caption = 'Show Approval Details';
                        ToolTip = 'Show approval or rejection details on the printed report.';
                    }
                }
            }
        }
    }

    rendering
    {
        layout(RdlcLayout)
        {
            Type = RDLC;
            LayoutFile = 'src/Reports/Layouts/PurchaseRequest.rdlc';
            Caption = 'Purchase Request (RDLC)';
        }
    }

    var
        CompanyInfo: Record "Company Information";
        CompanyName: Text[100];
        CompanyAddress: Text[100];
        CompanyCity: Text[50];
        CompanyPhone: Text[30];
        CompanyEmail: Text[80];
        ShowApprovalDetails: Boolean;

    trigger OnInitReport()
    begin
        if CompanyInfo.Get() then begin
            CompanyName := CompanyInfo.Name;
            CompanyAddress := CompanyInfo.Address;
            CompanyCity := CompanyInfo.City;
            CompanyPhone := CompanyInfo."Phone No.";
            CompanyEmail := CompanyInfo."E-Mail";
        end;
        ShowApprovalDetails := true;
    end;
}
