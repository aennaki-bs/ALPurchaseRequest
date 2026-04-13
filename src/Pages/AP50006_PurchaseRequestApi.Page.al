page 50006 "Purchase Request API"
{
    PageType = API;
    APIPublisher = 'bslink';
    APIGroup = 'purchaserequest';
    APIVersion = 'v1.0';
    EntityName = 'purchaseRequest';
    EntitySetName = 'purchaseRequests';
    SourceTable = "Purchase Request Header";
    ODataKeyFields = SystemId;
    DelayedInsert = true;
    Extensible = false;

    layout
    {
        area(Content)
        {
            repeater(Group)
            {
                field(id; Rec.SystemId) { Caption = 'Id'; }
                field(no; Rec."No.") { Caption = 'No'; }
                field(description; Rec.Description) { Caption = 'Description'; }
                field(requesterId; Rec."Requester ID") { Caption = 'Requester ID'; }
                field(requestDate; Rec."Request Date") { Caption = 'Request Date'; }
                field(status; Rec.Status) { Caption = 'Status'; }
                field(totalAmount; Rec."Total Amount") { Caption = 'Total Amount'; }
                field(approvedBy; Rec."Approved By") { Caption = 'Approved By'; }
                field(approvalDate; Rec."Approval Date") { Caption = 'Approval Date'; }
                field(rejectionReason; Rec."Rejection Reason") { Caption = 'Rejection Reason'; }

                part(purchaseRequestLines; "Purchase Request Line API") // page 50007
                {
                    Caption = 'Lines';
                    EntityName = 'purchaseRequestLine';
                    EntitySetName = 'purchaseRequestLines';
                    SubPageLink = "Request No." = field("No.");
                }
            }
        }
    }

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    var
        PRLogic: Codeunit "PR Read Write Logic";
    begin
        PRLogic.ValidateInsert(Rec);
        exit(true);
    end;

    trigger OnDeleteRecord(): Boolean
    var
        PRLogic: Codeunit "PR Read Write Logic";
    begin
        PRLogic.ValidateDelete(Rec);
        exit(true);
    end;
}