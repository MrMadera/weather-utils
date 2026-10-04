package weather;

import haxe.Json;
import haxe.Http;

enum WeatherParameters
{
    TEMPERATURE;
    RAIN;
    SNOW;
}

class WeatherUtils
{
    public static function fetch(latitude:Float, longitude:Float, requestParameters:Array<WeatherParameters>)
    {
        var apiUrl:String = 'https://api.open-meteo.com/v1/forecast?latitude=$latitude&longitude=$longitude&current=';
        var urlParameters:String = '';
        for(num => parameter in requestParameters)
        {
            switch(parameter)
            {
                case TEMPERATURE: urlParameters += 'temperature';
                case RAIN: urlParameters += 'rain';
                case SNOW: urlParameters += 'snowfall';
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
                    case TEMPERATURE: requestMap.set('temperature', jsonData.current.temperature);
                    case RAIN: requestMap.set('rain', jsonData.current.rain);
                    case SNOW: requestMap.set('snowfall', jsonData.current.snowfall);
                }
            }
            trace(requestMap);
        }
        http.onError = function(error)
        {
            trace('Request error: $error');
        }
        http.request(false);
    }
}