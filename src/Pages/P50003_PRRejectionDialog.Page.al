page 50003 "PR Rejection Reason Dialog"
{
    PageType = StandardDialog;
    Caption = 'Reject Purchase Request';
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field(RejectReason; RejectReason)
            {
                ApplicationArea = All;
                Caption = 'Rejection Reason';
                MultiLine = true;
                ToolTip = 'Enter the reason for rejecting this purchase request.';
            }
        }
    }

    var
        RejectReason: Text[250];

    procedure GetReason(): Text[250]
    begin
        exit(RejectReason);
    end;
}
