page 50004 "PR Activities Cue Part"
{
    PageType = CardPart;
    SourceTable = "PR Activities";
    Caption = 'Purchase Requests';
    RefreshOnActivate = true;

    layout
    {
        area(Content)
        {
            cuegroup(PRStatusCues)
            {
                Caption = 'PR Status Overview';

                field("Draft Count"; Rec."Draft Count")
                {
                    ApplicationArea = All;
                    ToolTip = 'Number of purchase requests in Draft status. Click to view them.';
                    DrillDownPageId = "Purchase Request List";

                    trigger OnDrillDown()
                    var
                        PRHeader: Record "Purchase Request Header";
                    begin
                        PRHeader.SetRange(Status, "PR Status"::Draft);
                        Page.Run(Page::"Purchase Request List", PRHeader);
                    end;
                }
                field("Submitted Count"; Rec."Submitted Count")
                {
                    ApplicationArea = All;
                    ToolTip = 'Number of purchase requests awaiting approval. Click to view them.';
                    DrillDownPageId = "Purchase Request List";

                    trigger OnDrillDown()
                    var
                        PRHeader: Record "Purchase Request Header";
                    begin
                        PRHeader.SetRange(Status, "PR Status"::Submitted);
                        Page.Run(Page::"Purchase Request List", PRHeader);
                    end;
                }
                field("Approved Count"; Rec."Approved Count")
                {
                    ApplicationArea = All;
                    ToolTip = 'Number of approved purchase requests. Click to view them.';
                    DrillDownPageId = "Purchase Request List";

                    trigger OnDrillDown()
                    var
                        PRHeader: Record "Purchase Request Header";
                    begin
                        PRHeader.SetRange(Status, "PR Status"::Approved);
                        Page.Run(Page::"Purchase Request List", PRHeader);
                    end;
                }
                field("Rejected Count"; Rec."Rejected Count")
                {
                    ApplicationArea = All;
                    ToolTip = 'Number of rejected purchase requests. Click to view them.';
                    DrillDownPageId = "Purchase Request List";

                    trigger OnDrillDown()
                    var
                        PRHeader: Record "Purchase Request Header";
                    begin
                        PRHeader.SetRange(Status, "PR Status"::Rejected);
                        Page.Run(Page::"Purchase Request List", PRHeader);
                    end;
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(NewPR)
            {
                Caption = 'New Purchase Request';
                ApplicationArea = All;
                Image = NewDocument;
                ToolTip = 'Create a new purchase request.';
                RunObject = page "Purchase Request Card";
                RunPageMode = Create;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.Reset();
        if not Rec.Get() then begin
            Rec.Init();
            Rec.Insert();
        end;
        Rec.CalcFields(
            "Draft Count",
            "Submitted Count",
            "Approved Count",
            "Rejected Count"
        );
    end;
}
