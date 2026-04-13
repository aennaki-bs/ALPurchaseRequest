table 50000 "Purchase Request Header"
{
    Caption = 'Purchase Request Header';
    DataClassification = CustomerContent;

    fields
    {
        field(1; "No."; Code[20])
        {
            Caption = 'No.';
            DataClassification = CustomerContent;
            Editable = false;
        }
        field(2; Description; Text[100])
        {
            Caption = 'Description';
            DataClassification = CustomerContent;
        }
        field(3; "Requester ID"; Code[50])
        {
            Caption = 'Requester ID';
            DataClassification = CustomerContent;
            TableRelation = User."User Name";
        }
        field(4; "Request Date"; Date)
        {
            Caption = 'Request Date';
            DataClassification = CustomerContent;
        }
        field(5; "Status"; Enum "PR Status")
        {
            Caption = 'Status';
            DataClassification = CustomerContent;
            Editable = false;
        }
        field(6; "Total Amount"; Decimal)
        {
            Caption = 'Total Amount';
            DataClassification = CustomerContent;
            Editable = false;
            BlankZero = true;
        }
        field(7; "Approved By"; Code[50])
        {
            Caption = 'Approved By';
            DataClassification = CustomerContent;
            Editable = false;
            TableRelation = User."User Name";
        }
        field(8; "Approval Date"; Date)
        {
            Caption = 'Approved Date';
            DataClassification = CustomerContent;
        }
        field(9; "Rejection Reason"; Text[250])
        {
            Caption = 'Rejection Reason';
            DataClassification = CustomerContent;
        }
    }

    keys
    {
        key(PK; "No.")
        {
            Clustered = true;
        }
        key(SatatusKey; Status)
        {
            // Secondary index — helps when filtering by Status
        }
    }
    trigger OnInsert()
    begin
        if "No." = '' then
            "No." := GetNextNo();

        if "Request Date" = 0D then
            "Request Date" := Today();

        if "Requester ID" = '' then
            "Requester ID" := CopyStr(UserId(), 1, 50);

        Status := Status::Draft;
    end;

    trigger OnDelete()
    var
        PRLine: Record "Purchase Request Line";
    begin
        PRLine.SetRange("Request No.", "No.");
        PRLine.DeleteAll(false);
    end;

    local procedure GetNextNo(): Code[20]
    var
        PRHeader: Record "Purchase Request Header";
        LastNo: Integer;
        NewNo: Code[20];
    begin
        PRHeader.SetCurrentKey("No.");
        if PRHeader.FindLast() then begin
            Evaluate(LastNo, CopyStr(PRHeader."No.", 4));
            LastNo += 1;
        end else
            LastNo := 1;
        NewNo := 'PR-' + PadStr('', 4 - StrLen(Format(LastNo)), '0') + Format(LastNo);
        exit(NewNo);
    end;

    procedure CalcTotalAmount()
    var
        PRLine: Record "Purchase Request Line";
    begin
        PRLine.SetRange("Request No.", "No.");
        PRLine.CalcSums("Line Amount");
        "Total Amount" := PRLine."Line Amount";
        Modify();
    end;
}