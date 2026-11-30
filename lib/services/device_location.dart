import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

import 'guide_api.dart';

// Confiro se o GPS está ligado, peço permissão de uso e leio a posição atual.
Future<LatLng> currentLocation() async {
  if (!await Geolocator.isLocationServiceEnabled()) {
    throw const GuideException('Ative a localização do dispositivo.');
  }
  var permission = await Geolocator.checkPermission();
  if (permission == LocationPermission.denied) {
    permission = await Geolocator.requestPermission();
  }
  if (permission == LocationPermission.deniedForever) {
    throw const GuideException(
      'Autorize a localização nas configurações do app.',
    );
  }
  if (permission == LocationPermission.denied) {
    throw const GuideException('Permissão de localização recusada.');
  }
  final position = await Geolocator.getCurrentPosition(
    locationSettings: const LocationSettings(timeLimit: Duration(seconds: 15)),
  );
  return LatLng(position.latitude, position.longitude);
}
