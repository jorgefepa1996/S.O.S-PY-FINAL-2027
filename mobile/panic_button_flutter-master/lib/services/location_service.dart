import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart' as geo;

class LocationService {
  static final LocationService _instance = LocationService._internal();
  factory LocationService() => _instance;
  LocationService._internal();

  /// Determina la posición actual solicitando permisos si es necesario.
  Future<Position> determinePosition() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return Future.error('Los servicios de ubicación están desactivados.');
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return Future.error('Los permisos de ubicación fueron denegados.');
      }
    }

    if (permission == LocationPermission.deniedForever) {
      return Future.error(
        'Los permisos de ubicación están permanentemente denegados.',
      );
    }

    return await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.bestForNavigation,
      ),
    );
  }

  /// Obtiene una dirección aproximada mediante el geocodificador del sistema.
  Future<Map<String, String>> getEnrichedAddress(Position position) async {
    String street = "Identificando calle...";
    String city = "Identificando ciudad...";
    String neighborhood = "Identificando barrio...";
    String reference = "Ubicación en proceso...";

    try {
      final placemarks = await geo.placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );
      if (placemarks.isNotEmpty) {
        final p = placemarks.first;
        street = p.thoroughfare ?? "";
        final subThoroughfare = p.subThoroughfare ?? "";
        final name = p.name ?? "";

        city = p.locality ?? p.subAdministrativeArea ?? "Ciudad no identificada";
        neighborhood = p.subLocality ?? "Barrio no identificado";

        if (street.isNotEmpty) {
          reference = street;
          if (name.isNotEmpty && name != street && name != subThoroughfare) {
            reference = "$reference, $name";
          }
          if (subThoroughfare.isNotEmpty &&
              subThoroughfare != street &&
              subThoroughfare != name) {
            reference += " $subThoroughfare";
          }
        } else {
          reference = name.isNotEmpty ? name : "Calle no identificada";
        }

        if (street.isEmpty) street = reference;


      }
    } catch (e) {
      print('❌ No se pudo obtener la dirección mediante el geocodificador del sistema.');
    }

    return {
      'street': street,
      'city': city,
      'neighborhood': neighborhood,
      'referencePoint': reference,
    };
  }

}
