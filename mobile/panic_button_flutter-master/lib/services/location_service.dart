import 'dart:convert';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart' as geo;
import 'package:http/http.dart' as http;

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

  /// Obtiene información de geocodificación enriquecida (estándar + Nominatim).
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

        // Refinamiento con Nominatim
        try {
          final nominatimData = await _getNeighborhoodFromNominatim(
            position.latitude,
            position.longitude,
          );
          if (nominatimData != null) {
            final nNeighborhood = nominatimData['neighborhood'] ??
                nominatimData['suburb'] ??
                nominatimData['hamlet'] ??
                nominatimData['village'];
            if (nNeighborhood != null && nNeighborhood.toString().isNotEmpty) {
              neighborhood = nNeighborhood.toString();
            }

            final nRoad = nominatimData['road'];
            if (nRoad != null &&
                (street.contains('Identificando') || street.isEmpty)) {
              street = nRoad.toString();
              reference = nRoad.toString();
            }
          }
        } catch (ne) {
          print('⚠️ Error consultando Nominatim: $ne');
        }
      }
    } catch (e) {
      print('❌ Error in geocoding: $e');
    }

    return {
      'street': street,
      'city': city,
      'neighborhood': neighborhood,
      'referencePoint': reference,
    };
  }

  Future<Map<String, dynamic>?> _getNeighborhoodFromNominatim(
    double lat,
    double lon,
  ) async {
    try {
      final url = Uri.parse(
        'https://nominatim.openstreetmap.org/reverse?format=json&lat=$lat&lon=$lon&zoom=18&addressdetails=1',
      );
      final response = await http.get(
        url,
        headers: {
          'User-Agent': 'PanicButtonApp/1.0 (Emergency Dashboard Project)',
        },
      ).timeout(const Duration(seconds: 5));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['address'] as Map<String, dynamic>?;
      }
    } catch (e) {
      print('❌ Nominatim fetch error: $e');
    }
    return null;
  }
}
