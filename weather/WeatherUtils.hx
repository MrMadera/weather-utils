package weather;

import haxe.Json;
import haxe.Http;

enum WeatherParameters
{
    TEMPERATURE;
    RAIN;
    SHOWERS;
    SNOW;
    WIND_SPEED;
    VISIBILITY;
    CLOUD_COVER;
    WEATHER_CODE;
}

enum CurrentWeather
{
    CLEAR;
    PARTIAL_CLOUDY;
    FOGGY;
    SHOWERS;
    RAINY;
    SNOWY;
    STORMY;
    SUPER_STORMY;
}

class WeatherUtils
{
    public static function fetch(latitude:Float, longitude:Float, requestParameters:Array<WeatherParameters>, onComplete:(data:Map<String, Dynamic>)->Void)
    {
        var apiUrl:String = 'https://api.open-meteo.com/v1/forecast?latitude=$latitude&longitude=$longitude&current=';
        var urlParameters:String = '';
        for(num => parameter in requestParameters)
        {
            switch(parameter)
            {
                case TEMPERATURE: urlParameters += 'temperature_2m';
                case RAIN: urlParameters += 'rain';
                case SNOW: urlParameters += 'snowfall';
                case SHOWERS: urlParameters += 'showers';
                case WIND_SPEED: urlParameters += 'wind_speed_10m';
                case VISIBILITY: urlParameters += 'visibility';
                case CLOUD_COVER: urlParameters += 'cloud_cover';
                case WEATHER_CODE: urlParameters += 'weather_code';
            }
            if(num != requestParameters.length-1) urlParameters += ',';
        }
        urlParameters += '&timezone=auto';
        var requestUrl:String = apiUrl + urlParameters;
        var http = new Http(requestUrl);
        http.onData = function(data)
        {
            var jsonData = Json.parse(data);
            var requestMap:Map<String, Dynamic> = new Map<String, Dynamic>();
            for(parameter in requestParameters)
            {
                switch(parameter)
                {
                    case TEMPERATURE: requestMap.set('temperature', jsonData.current.temperature_2m);
                    case RAIN: requestMap.set('rain', jsonData.current.rain);
                    case SNOW: requestMap.set('snowfall', jsonData.current.snowfall);
                    case SHOWERS: requestMap.set('showers', jsonData.current.showers);
                    case WIND_SPEED: requestMap.set('wind_speed', jsonData.current.wind_speed_10m);
                    case VISIBILITY: requestMap.set('visibility', jsonData.current.visibility);
                    case CLOUD_COVER: requestMap.set('cloud_cover', jsonData.current.cloud_cover);
                    case WEATHER_CODE: requestMap.set('weather_code', jsonData.current.weather_code);
                }
            }
            trace(requestMap);
            onComplete(requestMap);
        }
        http.onError = function(error)
        {
            trace('Request error: $error');
        }
        http.request(false);
    }

    public static function weatherCodeToString(code:Int):CurrentWeather
    {
        if(code == 0) return CLEAR;
        if(code >= 1 && code <= 3) return PARTIAL_CLOUDY;
        if(code >= 45 && code <= 48) return FOGGY;
        if(code >= 51 && code <= 57) return SHOWERS;
        if(code >= 61 && code <= 67) return RAINY;
        if(code >= 71 && code <= 77) return SNOWY;
        if(code >= 80 && code <= 82) return SHOWERS;
        if(code == 95) return STORMY;
        if(code >= 96 && code <= 99) return SUPER_STORMY;
        return null;
    }
}