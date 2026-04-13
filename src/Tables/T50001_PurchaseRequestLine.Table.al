table 50001 "Purchase Request Line"
{
    Caption = 'Purchase Request Line';
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Request No."; Code[20])
        {
            Caption = 'Request No.';
            DataClassification = CustomerContent;
            TableRelation = "Purchase Request Header";
        }
        field(2; "Line No."; Integer)
        {
            Caption = 'Line No.';
            DataClassification = CustomerContent;
        }
        field(3; "Item No."; Code[20])
        {
            Caption = 'Item No.';
            DataClassification = CustomerContent;
            TableRelation = Item."No.";
            trigger OnValidate()
            var
                Item: Record Item;
            begin
                if Item.Get("Item No.") then begin
                    Description := Item.Description;
                    "Unit Cost" := Item."Unit Cost";
                    CalcLineAmount();
                end;
            end;
        }
        field(4; "Description"; Text[100])
        {
            Caption = 'Description';
            DataClassification = CustomerContent;
        }
        field(5; "Quantity"; Decimal)
        {
            Caption = 'Quantity';
            DataClassification = CustomerContent;
            MinValue = 0;
            trigger OnValidate()
            begin
                CalcLineAmount();
            end;
        }
        field(6; "Unit Cost"; Decimal)
        {
            Caption = 'Unit Cost';
            DataClassification = CustomerContent;
            MinValue = 0;
            trigger OnValidate()
            begin
                CalcLineAmount();
            end;
        }
        field(7; "Line Amount"; Decimal)
        {
            Caption = 'Line Amount';
            DataClassification = CustomerContent;
            Editable = false;
            BlankZero = true;
        }
    }

    keys
    {
        key(PK; "Request No.", "Line No.")
        {
            Clustered = true;
        }
        key(AmountKey; "Request No.", "Line Amount")
        {
            SumIndexFields = "Line Amount";
        }
    }

    trigger OnInsert()
    var
        PRHeader: Record "Purchase Request Header";
    begin
        if "Line No." = 0 then
            "Line No." := GetNextLineNo();
        if PRHeader.Get("Request No.") then begin
            PRHeader."Total Amount" += "Line Amount";
            PRHeader.Modify();
        end;
    end;

    trigger OnModify()
    var
        PRHeader: Record "Purchase Request Header";
    begin
        if PRHeader.Get("Request No.") then begin
            PRHeader."Total Amount" += "Line Amount" - xRec."Line Amount";
            PRHeader.Modify();
        end;
    end;

    trigger OnDelete()
    var
        PRHeader: Record "Purchase Request Header";
    begin
        if PRHeader.Get("Request No.") then begin
            PRHeader."Total Amount" -= "Line Amount";
            PRHeader.Modify();
        end;
    end;

    local procedure CalcLineAmount()
    begin
        "Line Amount" := Quantity * "Unit Cost";
    end;

    local procedure GetNextLineNo(): Integer
    var
        PRLine: Record "Purchase Request Line";
    begin
        PRLine.SetRange("Request No.", "Request No.");
        if PRLine.FindLast() then
            exit(PRLine."Line No." + 10000)
        else
            exit(10000)
    end;
}