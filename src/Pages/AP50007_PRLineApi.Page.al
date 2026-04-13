page 50007 "Purchase Request Line API"
{
    PageType = API;
    APIPublisher = 'bslink';
    APIGroup = 'purchaserequest';
    APIVersion = 'v1.0';
    EntityName = 'purchaseRequestLine';
    EntitySetName = 'purchaseRequestLines';
    SourceTable = "Purchase Request Line";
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
                field(requestNo; Rec."Request No.") { Caption = 'Request No'; }
                field(lineNo; Rec."Line No.") { Caption = 'Line No'; }
                field(itemNo; Rec."Item No.") { Caption = 'Item No'; }
                field(description; Rec.Description) { Caption = 'Description'; }
                field(quantity; Rec.Quantity) { Caption = 'Quantity'; }
                field(unitCost; Rec."Unit Cost") { Caption = 'Unit Cost'; }
                field(lineAmount; Rec."Line Amount") { Caption = 'Line Amount'; }
            }
        }
    }
}