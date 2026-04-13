page 50002 "Purchase Request List"
{
    PageType = List;
    SourceTable = "Purchase Request Header";
    Caption = 'Purchase Requests';
    ApplicationArea = All;
    UsageCategory = Lists;
    CardPageId = "Purchase Request Card";  // Click a row → opens the Card

    layout
    {
        area(Content)
        {
            repeater(Requests)
            {
                field("No."; Rec."No.")
                {
                    ApplicationArea = All;
                    ToolTip = 'The unique number identifying this purchase request.';
                }
                field(Description; Rec.Description)
                {
                    ApplicationArea = All;
                    ToolTip = 'A brief description of the purchase request.';
                }
                field("Requester ID"; Rec."Requester ID")
                {
                    ApplicationArea = All;
                    ToolTip = 'The user who created this purchase request.';
                }
                field("Request Date"; Rec."Request Date")
                {
                    ApplicationArea = All;
                    ToolTip = 'The date this purchase request was created.';
                }
                field(Status; Rec.Status)
                {
                    ApplicationArea = All;
                    StyleExpr = StatusStyle;
                    ToolTip = 'The current approval status of this purchase request.';
                }
                field("Total Amount"; Rec."Total Amount")
                {
                    ApplicationArea = All;
                    Style = Strong;
                    ToolTip = 'The total value of all lines in this request.';
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(NewRequest)
            {
                Caption = 'New Request';
                ApplicationArea = All;
                Image = NewDocument;
                ToolTip = 'Create a new purchase request.';
                Promoted = true;
                PromotedCategory = New;

                trigger OnAction()
                begin
                    Page.Run(Page::"Purchase Request Card");
                end;
            }

            action(MyRequests)
            {
                Caption = 'My Requests';
                ApplicationArea = All;
                Image = Filter;
                ToolTip = 'Filter to show only your own purchase requests.';
                Promoted = true;
                PromotedCategory = Category4;

                trigger OnAction()
                begin
                    // Filter to show only current user's requests
                    Rec.SetRange("Requester ID", CopyStr(UserId(), 1, 50));
                    CurrPage.Update(false);
                end;
            }

            action(PendingApproval)
            {
                Caption = 'Pending Approval';
                ApplicationArea = All;
                Image = Approval;
                ToolTip = 'Filter to show only purchase requests pending approval.';
                Promoted = true;
                PromotedCategory = Category4;

                trigger OnAction()
                begin
                    // Show only submitted requests
                    Rec.SetRange(Status, Rec.Status::Submitted);
                    CurrPage.Update(false);
                end;
            }

            action(ClearFilters)
            {
                Caption = 'Clear Filters';
                ApplicationArea = All;
                Image = ClearFilter;
                ToolTip = 'Remove all filters and show all purchase requests.';

                trigger OnAction()
                begin
                    Rec.Reset();  // Remove all filters
                    CurrPage.Update(false);
                end;
            }

            action(PrintRequests)
            {
                Caption = 'Print';
                ApplicationArea = All;
                Image = Print;
                ToolTip = 'Print selected purchase request(s).';
                Promoted = true;
                PromotedCategory = Process;

                trigger OnAction()
                var
                    PRHeader: Record "Purchase Request Header";
                begin
                    CurrPage.SetSelectionFilter(PRHeader);
                    Report.Run(Report::"Purchase Request", true, false, PRHeader);
                end;
            }
        }
    }

    var
        StatusStyle: Text[50];

    trigger OnAfterGetRecord()
    begin
        case Rec.Status of
            Rec.Status::Draft:
                StatusStyle := 'Standard';
            Rec.Status::Submitted:
                StatusStyle := 'Ambiguous';
            Rec.Status::Approved:
                StatusStyle := 'Favorable';
            Rec.Status::Rejected:
                StatusStyle := 'Unfavorable';
        end;
    end;
}
