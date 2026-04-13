page 50001 "Purchase Request Card"
{
    Caption = 'Purchase Request Card';
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = Documents;
    SourceTable = "Purchase Request Header";

    layout
    {
        area(Content)
        {
            group(General)
            {
                Caption = 'General';

                field("No."; Rec."No.")
                {
                    ApplicationArea = All;
                    ToolTip = 'Auto-generated request number.';
                }
                field(Description; Rec.Description)
                {
                    ApplicationArea = All;
                    ToolTip = 'Brief description of what you need.';
                }
                field("Request Date"; Rec."Request Date")
                {
                    ApplicationArea = All;
                    ToolTip = 'The date this purchase request was created.';
                }
                field("Requester ID"; Rec."Requester ID")
                {
                    ApplicationArea = All;
                    Editable = false;
                    ToolTip = 'The user who created this purchase request.';
                }
                field(Status; Rec.Status)
                {
                    ApplicationArea = All;
                    Editable = false;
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

            group(Approval)
            {
                Caption = 'Approval Details';
                Visible = Rec.Status <> Rec.Status::Draft;

                field("Approved By"; Rec."Approved By")
                {
                    ApplicationArea = All;
                    Editable = false;
                    ToolTip = 'The user who approved this purchase request.';
                }
                field("Approval Date"; Rec."Approval Date")
                {
                    ApplicationArea = All;
                    Editable = false;
                    ToolTip = 'The date this purchase request was approved.';
                }
                field("Rejection Reason"; Rec."Rejection Reason")
                {
                    ApplicationArea = All;
                    Editable = false;
                    Visible = Rec.Status = Rec.Status::Rejected;
                    ToolTip = 'The reason provided for rejecting this purchase request.';
                }
            }

            part(Lines; "PR Lines Subpage")
            {
                ApplicationArea = All;
                SubPageLink = "Request No." = field("No.");
                Editable = IsEditable;
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Submit)
            {
                Caption = 'Submit for Approval';
                ApplicationArea = All;
                Image = SendApprovalRequest;
                ToolTip = 'Submit this purchase request for approval.';
                Promoted = true;
                PromotedCategory = Process;
                PromotedIsBig = true;
                Enabled = Rec.Status = Rec.Status::Draft;

                trigger OnAction()
                var
                    PRMgmt: Codeunit "PR Management";
                begin
                    PRMgmt.SubmitRequest(Rec);
                    CurrPage.Update(false);
                end;
            }

            action(Approve)
            {
                Caption = 'Approve';
                ApplicationArea = All;
                Image = Approve;
                ToolTip = 'Approve this submitted purchase request.';
                Promoted = true;
                PromotedCategory = Process;
                PromotedIsBig = true;
                Enabled = Rec.Status = Rec.Status::Submitted;

                trigger OnAction()
                var
                    PRMgmt: Codeunit "PR Management";
                begin
                    if Confirm('Approve purchase request %1?', true, Rec."No.") then begin
                        PRMgmt.ApproveRequest(Rec);
                        CurrPage.Update(false);
                    end;
                end;
            }

            action(Reject)
            {
                Caption = 'Reject';
                ApplicationArea = All;
                Image = Reject;
                ToolTip = 'Reject this purchase request and provide a reason.';
                Promoted = true;
                PromotedCategory = Process;
                Enabled = Rec.Status = Rec.Status::Submitted;

                trigger OnAction()
                var
                    PRMgmt: Codeunit "PR Management";
                    RejectionDialog: Page "PR Rejection Reason Dialog";
                    RejectReason: Text[250];
                begin
                    if RejectionDialog.RunModal() <> Action::OK then
                        exit;

                    RejectReason := RejectionDialog.GetReason();
                    if RejectReason = '' then begin
                        Message('Please provide a rejection reason.');
                        exit;
                    end;

                    PRMgmt.RejectRequest(Rec, RejectReason);
                    CurrPage.Update(false);
                end;
            }

            action(ResetDraft)
            {
                Caption = 'Reset to Draft';
                ApplicationArea = All;
                Image = ReOpen;
                ToolTip = 'Reset this purchase request back to Draft status.';
                Promoted = false;
                Enabled = (Rec.Status = Rec.Status::Submitted) or (Rec.Status = Rec.Status::Rejected);

                trigger OnAction()
                var
                    PRMgmt: Codeunit "PR Management";
                begin
                    if Confirm('Reset request %1 to Draft?', true, Rec."No.") then begin
                        PRMgmt.ResetToDraft(Rec);
                        CurrPage.Update(false);
                    end;
                end;
            }

            action(PrintRequest)
            {
                Caption = 'Print';
                ApplicationArea = All;
                Image = Print;
                ToolTip = 'Print or preview this purchase request as a formatted document.';
                Promoted = true;
                PromotedCategory = Process;
                PromotedIsBig = true;

                trigger OnAction()
                var
                    PRHeader: Record "Purchase Request Header";
                begin
                    PRHeader := Rec;
                    PRHeader.SetRecFilter();
                    Report.Run(Report::"Purchase Request", true, false, PRHeader);
                end;
            }
        }
    }

    var
        IsEditable: Boolean;
        StatusStyle: Text[50];

    trigger OnAfterGetRecord()
    begin
        // Runs every time a record is loaded — update UI state
        IsEditable := Rec.Status = Rec.Status::Draft;

        // Set color based on status
        case Rec.Status of
            Rec.Status::Draft:
                StatusStyle := 'Standard';
            Rec.Status::Submitted:
                StatusStyle := 'Ambiguous';    // Yellow/orange
            Rec.Status::Approved:
                StatusStyle := 'Favorable';    // Green
            Rec.Status::Rejected:
                StatusStyle := 'Unfavorable';  // Red
        end;
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        // Pre-fill defaults when user starts a new record
        IsEditable := true;
        StatusStyle := 'Standard';
    end;

}
