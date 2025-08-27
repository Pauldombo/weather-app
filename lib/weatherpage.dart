import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:intl/intl.dart';
import 'package:weather/services/weather_services.dart';
import 'package:weather/widget/weather_data_tile.dart';

class Weatherpage extends StatefulWidget {
  const Weatherpage({super.key});

  @override
  State<Weatherpage> createState() => _WeatherpageState();
}

class _WeatherpageState extends State<Weatherpage> {
  final TextEditingController _controller = TextEditingController();
  String _bgImg = 'assets/images/Clear.png';
  String _iconImg = 'assets/icons/Clear.png';
  String _cityName = "";
  String _temperature = '';
  String _tempMax = '';
  String _tempMin = '';
  String _sunrise = '';
  String _sunset = "";
  String _main = '';
  String _windSpeed = '';
  String _visibility = '';
  String _presure = '';
  String _humidity = '';

  getData(String cityName) async {
    final weatherServices = WeatherServices();
    Map<String, dynamic> weatherData;

    if (cityName.isNotEmpty) {
      // Fetch weather for the entered city name
      weatherData = await weatherServices.getWeather(cityName);
    } else {
      // Fetch weather for the current location
      weatherData = await weatherServices.fetchWeatherForLocation();
    }

    debugPrint(weatherData.toString());
    setState(() {
      _cityName = weatherData['name'];
      _temperature = weatherData['main']['temp'].toStringAsFixed(1);
      _main = weatherData['weather'][0]['main'];
      _tempMax = weatherData['main']['temp_max'].toStringAsFixed(1);
      _tempMin = weatherData['main']['temp_min'].toStringAsFixed(1);
      _sunrise = DateFormat('hh:mma').format(
          DateTime.fromMillisecondsSinceEpoch(
              weatherData['sys']['sunrise'] * 1000));
      _sunset = DateFormat('hh:mma').format(DateTime.fromMillisecondsSinceEpoch(
          weatherData['sys']['sunset'] * 1000));
      _presure = weatherData['main']['pressure'].toString();
      _humidity = weatherData['main']['humidity'].toString();
      _visibility = weatherData['visibility'].toString();
      _windSpeed = weatherData['wind']['speed'].toString();

      if (_main == 'Clear') {
        _bgImg = 'assets/images/clear.jpg';
        _iconImg = 'assets/icons/Clear.png';
      } else if (_main == 'Clouds') {
        _bgImg = 'assets/images/clouds.jpg';
        _iconImg = 'assets/icons/Clouds.png';
      } else if (_main == 'Rain') {
        _bgImg = 'assets/images/rain.jpg';
        _iconImg = 'assets/icons/Rain.png';
      } else if (_main == 'Fog') {
        _bgImg = 'assets/images/fog.jpg';
        _iconImg = 'assets/icons/Haze.png';
      } else if (_main == 'Thunderstorm') {
        _bgImg = 'assets/images/thunderstorm.jpg';
        _iconImg = 'assets/icons/Thunderstorm.png';
      } else {
        _bgImg = 'assets/images/haze.jpg';
        _iconImg = 'assets/icons/Haze.png';
      }
    });
  }

  Future<bool> _checkLocationPermission() async {
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return false;
      }
      getData('');
    }
    getData('');
    return true;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Image.asset(
            _bgImg,
            fit: BoxFit.cover,
            width: double.infinity,
            height: double.infinity,
          ),
          Padding(
            padding: const EdgeInsets.all(15),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(
                    height: 40,
                  ),
                  TextField(
                    style: const TextStyle(color: Colors.white),
                    controller: _controller,
                    onChanged: (value) {
                      getData(value);
                    },
                    decoration: const InputDecoration(
                      filled: true,
                      suffixIcon: Icon(Icons.search),
                      fillColor: Color.fromARGB(66, 0, 0, 0),
                      hintText: "Enter City Name",
                      suffixIconColor: Colors.white,
                      hintStyle: TextStyle(color: Colors.white),
                      focusColor: Colors.white,
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.all(Radius.circular(20)),
                          borderSide: BorderSide(color: Colors.white)),
                    ),
                  ),
                  const SizedBox(
                    height: 15,
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.location_on),
                      Text(
                        _cityName,
                        style: const TextStyle(
                            fontWeight: FontWeight.w500, fontSize: 20),
                      )
                    ],
                  ),
                  const SizedBox(
                    height: 50,
                  ),
                  Text(
                    "$_temperature°C",
                    style: TextStyle(
                        fontSize: 90,
                        color: Color.fromARGB(255, 19, 19, 19),
                        fontWeight: FontWeight.bold),
                  ),
                  Row(
                    children: [
                      Text(
                        _main,
                        style: TextStyle(
                            fontSize: 40, fontWeight: FontWeight.w500),
                      ),
                      Image.asset(
                        _iconImg,
                        height: 80,
                      )
                    ],
                  ),
                  const SizedBox(
                    height: 25,
                  ),
                  Row(
                    children: [
                      Icon(Icons.arrow_upward),
                      Text(
                        "$_tempMax°C",
                        style: TextStyle(
                            fontSize: 22, fontStyle: FontStyle.italic),
                      ),
                      Icon(Icons.arrow_downward),
                      Text(
                        "$_tempMin°C",
                        style: TextStyle(
                            fontSize: 22, fontStyle: FontStyle.italic),
                      ),
                    ],
                  ),
                  const SizedBox(
                    height: 25,
                  ),
                  Card(
                    elevation: 10,
                    color: Colors.transparent,
                    child: Padding(
                      padding: EdgeInsets.all(15),
                      child: Column(
                        children: [
                          WeatherDataTile(
                              index1: "Sunrise",
                              index2: "Sunset",
                              value1: _sunrise,
                              value2: _sunset),
                          SizedBox(
                            height: 15,
                          ),
                          WeatherDataTile(
                              index1: "Humidity",
                              index2: "Visibility",
                              value1: _humidity,
                              value2: _visibility),
                          SizedBox(
                            height: 15,
                          ),
                          WeatherDataTile(
                              index1: "Presure",
                              index2: "Wind Speed",
                              value1: _presure,
                              value2: _windSpeed),
                          SizedBox(
                            height: 15,
                          )
                        ],
                      ),
                    ),
                  )
                ],
              ),
            ),
          )
        ],
      ),
    );
  }
}
