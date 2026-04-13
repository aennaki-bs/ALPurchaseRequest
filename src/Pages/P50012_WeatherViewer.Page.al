/// <summary>Displays current weather for any city by calling the Open-Meteo API. Enter a city name and click Get Weather.</summary>
page 50012 "Weather Viewer"
{
    PageType = Card;
    Caption = 'Weather Viewer';
    SourceTable = "Weather Data";
    SourceTableTemporary = true;
    UsageCategory = Tasks;
    ApplicationArea = All;
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            field("Primary Key"; Rec."Primary Key")
            {
                ApplicationArea = All;
                Visible = false;
            }
            group(Search)
            {
                Caption = 'Search';
                ShowCaption = false;

                field(CityInput; CityInput)
                {
                    Caption = 'City';
                    ApplicationArea = All;
                    ToolTip = 'Enter the name of the city you want weather for, then click Get Weather.';
                }
            }
            group(CurrentWeather)
            {
                Caption = 'Current Weather';

                field(City; Rec.City)
                {
                    ApplicationArea = All;
                    Editable = false;
                    ToolTip = 'The resolved city name returned by the API.';
                }
                field(Temperature; Rec.Temperature)
                {
                    ApplicationArea = All;
                    Editable = false;
                    ToolTip = 'Current temperature in degrees Celsius.';
                }
                field("Wind Speed"; Rec."Wind Speed")
                {
                    ApplicationArea = All;
                    Editable = false;
                    ToolTip = 'Current wind speed in km/h.';
                }
                field("Weather Description"; Rec."Weather Description")
                {
                    ApplicationArea = All;
                    Editable = false;
                    ToolTip = 'A short description of the current weather conditions.';
                }
                field("Last Updated"; Rec."Last Updated")
                {
                    ApplicationArea = All;
                    Editable = false;
                    ToolTip = 'The date and time of the weather reading (UTC).';
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(GetWeather)
            {
                Caption = 'Get Weather';
                ApplicationArea = All;
                Image = Refresh;
                ToolTip = 'Fetch the latest weather for the entered city.';

                trigger OnAction()
                var
                    WeatherClient: Codeunit "Weather API Client";
                begin
                    WeatherClient.FetchWeather(Rec, CityInput);
                    Rec.Modify();
                    CurrPage.Update(false);
                end;
            }
        }
    }

    var
        CityInput: Text[100];

    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec."Primary Key" := '';
        Rec.Insert();
        CityInput := 'Casablanca';
    end;
}
