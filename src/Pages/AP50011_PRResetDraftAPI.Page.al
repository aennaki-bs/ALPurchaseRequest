page 50011 "PR Reset to Draft API"
{
    PageType = API;
    APIPublisher = 'bslink';
    APIGroup = 'purchaserequest';
    APIVersion = 'v1.0';
    EntityName = 'resetDraftRequest';
    EntitySetName = 'resetDraftRequests';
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
            }
        }
    }

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    var
        PRStatusLogic: Codeunit "PR Status Logic";
    begin
        PRStatusLogic.ResetToDraft(Rec);
        exit(true);
    end;
}