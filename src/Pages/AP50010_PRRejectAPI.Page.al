page 50010 "PR Reject API"
{
    PageType = API;
    APIPublisher = 'bslink';
    APIGroup = 'purchaserequest';
    APIVersion = 'v1.0';
    EntityName = 'rejectRequest';
    EntitySetName = 'rejectRequests';
    SourceTable = "PR Action Buffer";
    ODataKeyFields = Id;
    DelayedInsert = true;
    InsertAllowed = true;
    ModifyAllowed = false;
    DeleteAllowed = false;
    Extensible = false;

    layout
    {
        area(Content)
        {
            repeater(Group)
            {
                field(id; Rec.Id) { }
                field(requestNo; Rec."Request No.") { }
                field(resultMessage; Rec."Result Message") { }
                field(rejectionReason; Rec."Rejection Reason") { }
            }
        }
    }

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    var
        PRStatusLogic: Codeunit "PR Status Logic";
    begin
        PRStatusLogic.Reject(Rec);
        exit(true);
    end;
}