/// <summary>Temporary in-memory buffer holding current weather data fetched from the Open-Meteo API.</summary>
table 50005 "Weather Data"
{
    Caption = 'Weather Data';
    TableType = Temporary;
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Primary Key"; Code[10]) { }
        field(2; City; Text[100])
        {
            Caption = 'City';
        }
        field(3; Temperature; Decimal)
        {
            Caption = 'Temperature (°C)';
            DecimalPlaces = 1 : 1;
        }
        field(4; "Wind Speed"; Decimal)
        {
            Caption = 'Wind Speed (km/h)';
            DecimalPlaces = 1 : 1;
        }
        field(5; "Weather Description"; Text[100])
        {
            Caption = 'Conditions';
        }
        field(6; "Last Updated"; Text[50])
        {
            Caption = 'Last Updated';
        }
    }

    keys
    {
        key(PK; "Primary Key") { Clustered = true; }
    }
}
