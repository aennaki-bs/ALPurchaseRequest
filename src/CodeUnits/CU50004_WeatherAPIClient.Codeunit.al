codeunit 50004 "Weather API Client"
{
    // Step 1 — GetCoordinates: calls the Open-Meteo Geocoding API to resolve city name → lat/lon.
    //          Endpoint: https://geocoding-api.open-meteo.com/v1/search?name={city}&count=1
    // Step 2 — FetchWeather: calls the Open-Meteo Forecast API with those coordinates.
    //          Endpoint: https://api.open-meteo.com/v1/forecast?latitude={lat}&longitude={lon}&current_weather=true

    /// <summary>Fetches current weather for the given city by first resolving its coordinates via geocoding, then querying the Open-Meteo forecast API.</summary>
    /// <param name="WeatherData">The temporary Weather Data record to populate with the API response.</param>
    /// <param name="CityName">The city name entered by the user (e.g. "Casablanca").</param>
    procedure FetchWeather(var WeatherData: Record "Weather Data"; CityName: Text)
    var
        Client: HttpClient;
        Response: HttpResponseMessage;
        ResponseText: Text;
        JObj: JsonObject;
        CurrentWeather: JsonToken;
        JToken: JsonToken;
        Lat: Decimal;
        Lon: Decimal;
        FullCityName: Text;
        WeatherURL: Text;
    begin
        if CityName = '' then
            Error('Please enter a city name.');

        GetCoordinates(CityName, Lat, Lon, FullCityName);

        WeatherURL :=
            'https://api.open-meteo.com/v1/forecast?latitude=' + Format(Lat, 0, 9) +
            '&longitude=' + Format(Lon, 0, 9) +
            '&current_weather=true';

        if not Client.Get(WeatherURL, Response) then
            Error('Could not reach the weather API. Try later!');

        if not Response.IsSuccessStatusCode() then
            Error('Weather API returned HTTP %1.', Response.HttpStatusCode());

        Response.Content().ReadAs(ResponseText);
        JObj.ReadFrom(ResponseText);
        JObj.Get('current_weather', CurrentWeather);

        CurrentWeather.AsObject().Get('temperature', JToken);
        WeatherData.Temperature := JToken.AsValue().AsDecimal();

        CurrentWeather.AsObject().Get('windspeed', JToken);
        WeatherData."Wind Speed" := JToken.AsValue().AsDecimal();

        CurrentWeather.AsObject().Get('weathercode', JToken);
        WeatherData."Weather Description" := GetWeatherDescription(JToken.AsValue().AsInteger());

        CurrentWeather.AsObject().Get('time', JToken);
        WeatherData."Last Updated" := JToken.AsValue().AsText();

        WeatherData.City := FullCityName;
    end;

    local procedure GetCoordinates(CityName: Text; var Lat: Decimal; var Lon: Decimal; var FullCityName: Text)
    var
        Client: HttpClient;
        Response: HttpResponseMessage;
        ResponseText: Text;
        JObj: JsonObject;
        JResults: JsonToken;
        JResultsArray: JsonArray;
        JFirst: JsonToken;
        JToken: JsonToken;
        CountryToken: JsonToken;
    begin
        if not Client.Get(
            'https://geocoding-api.open-meteo.com/v1/search?name=' + CityName + '&count=1&language=en&format=json',
            Response)
        then
            Error('Could not reach the geocoding API. Check your internet connection.');

        if not Response.IsSuccessStatusCode() then
            Error('Geocoding API returned HTTP %1.', Response.HttpStatusCode());

        Response.Content().ReadAs(ResponseText);
        JObj.ReadFrom(ResponseText);

        if not JObj.Get('results', JResults) then
            Error('City "%1" was not found. Please check the spelling and try again.', CityName);

        JResultsArray := JResults.AsArray();

        if JResultsArray.Count() = 0 then
            Error('City "%1" was not found. Please check the spelling and try again.', CityName);

        JResultsArray.Get(0, JFirst);

        JFirst.AsObject().Get('latitude', JToken);
        Lat := JToken.AsValue().AsDecimal();

        JFirst.AsObject().Get('longitude', JToken);
        Lon := JToken.AsValue().AsDecimal();

        JFirst.AsObject().Get('name', JToken);
        FullCityName := JToken.AsValue().AsText();

        if JFirst.AsObject().Get('country', CountryToken) then
            FullCityName += ', ' + CountryToken.AsValue().AsText();
    end;

    local procedure GetWeatherDescription(Code: Integer): Text[100]
    begin
        case Code of
            0:
                exit('Clear sky');
            1:
                exit('Mainly clear');
            2:
                exit('Partly cloudy');
            3:
                exit('Overcast');
            45, 48:
                exit('Foggy');
            51, 53, 55:
                exit('Drizzle');
            61, 63, 65:
                exit('Rain');
            71, 73, 75:
                exit('Snow');
            80, 81, 82:
                exit('Rain showers');
            95:
                exit('Thunderstorm');
            else
                exit('Unknown (code ' + Format(Code) + ')');
        end;
    end;
}
