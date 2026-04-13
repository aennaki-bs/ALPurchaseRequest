table 50002 "PR Activities"
{
    Caption = 'PR Activities';
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Primary Key"; Code[10])
        {
            Caption = 'Primary Key';
            DataClassification = CustomerContent;
        }
        field(2; "Draft Count"; Integer)
        {
            Caption = 'Draft';
            FieldClass = FlowField;
            CalcFormula = count("Purchase Request Header" where(Status = const(Draft)));
            Editable = false;
        }
        field(3; "Submitted Count"; Integer)
        {
            Caption = 'Submitted';
            FieldClass = FlowField;
            CalcFormula = count("Purchase Request Header" where(Status = const(Submitted)));
            Editable = false;
        }
        field(4; "Approved Count"; Integer)
        {
            Caption = 'Approved';
            FieldClass = FlowField;
            CalcFormula = count("Purchase Request Header" where(Status = const(Approved)));
            Editable = false;
        }
        field(5; "Rejected Count"; Integer)
        {
            Caption = 'Rejected';
            FieldClass = FlowField;
            CalcFormula = count("Purchase Request Header" where(Status = const(Rejected)));
            Editable = false;
        }
    }

    keys
    {
        key(PK; "Primary Key")
        {
            Clustered = true;
        }
    }
}
