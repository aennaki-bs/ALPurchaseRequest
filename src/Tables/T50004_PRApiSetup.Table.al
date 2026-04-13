table 50004 "PR API Setup"
{
    Caption = 'PR API Setup';
    DataClassification = CustomerContent;
    ObsoleteState = Removed;
    ObsoleteReason = 'Replaced by the Weather API implementation.';

    fields
    {
        field(1; "Primary Key"; Code[10]) { ObsoleteState = Removed; ObsoleteReason = 'Table removed.'; }
        field(2; "Base URL"; Text[250]) { Caption = 'Base URL'; ObsoleteState = Removed; ObsoleteReason = 'Table removed.'; }
        field(3; "API Key"; Text[250]) { Caption = 'API Key'; ObsoleteState = Removed; ObsoleteReason = 'Table removed.'; }
        field(4; "Enabled"; Boolean) { Caption = 'Enabled'; ObsoleteState = Removed; ObsoleteReason = 'Table removed.'; }
    }
    keys { key(PK; "Primary Key") { Clustered = true; } }
}
