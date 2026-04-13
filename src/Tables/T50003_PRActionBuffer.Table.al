table 50003 "PR Action Buffer"
{
    TableType = Temporary;
    DataClassification = CustomerContent;

    fields
    {
        field(1; Id; Guid) { DataClassification = SystemMetadata; }
        field(2; "Request No."; Code[20]) { }
        field(3; "Rejection Reason"; Text[250]) { }
        field(4; "Result Message"; Text[500]) { Editable = false; }
    }
    keys { key(PK; Id) { Clustered = true; } }

    trigger OnInsert()
    begin
        if IsNullGuid(Id) then
            Id := CreateGuid();
    end;
}