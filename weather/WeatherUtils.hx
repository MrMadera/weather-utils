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
}

class WeatherUtils
{
    public static function fetch(latitude:Float, longitude:Float, requestParameters:Array<WeatherParameters>):Map<String, Dynamic>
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
            }
            if(num != requestParameters.length-1) urlParameters += ',';
        }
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
                }
            }
            trace(requestMap);
            return requestMap;
        }
        http.onError = function(error)
        {
            trace('Request error: $error');
        }
        http.request(false);
        return null;
    }
}