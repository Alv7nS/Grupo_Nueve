import 'dart:async';

import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/misc_models.dart';

/// Motivo pelo qual não foi possível obter a localização.
enum LocationProblem { serviceOff, denied, deniedForever, unavailable }

class LocationException implements Exception {
  final LocationProblem problem;
  final String message;

  const LocationException(this.problem, this.message);

  /// Há um ecrã de definições que resolve o problema?
  bool get canOpenSettings =>
      problem == LocationProblem.serviceOff || problem == LocationProblem.deniedForever;

  @override
  String toString() => message;
}

/// GPS do telemóvel (geolocator) + distâncias + navegação no Google Maps.
class LocationService {
  LocationService._();

  /// Última posição conhecida nesta sessão (evita pedir o GPS a cada ecrã).
  static LatLng? lastPosition;

  /// Pede autorização (se for preciso) e devolve a posição atual.
  static Future<LatLng> currentPosition() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      throw const LocationException(
        LocationProblem.serviceOff,
        'A localização do telemóvel está desligada. Ligue-a para ver os pontos mais perto.',
      );
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied) {
      throw const LocationException(
        LocationProblem.denied,
        'Sem autorização para usar a localização. Pode pesquisar os pontos pelo nome ou zona.',
      );
    }
    if (permission == LocationPermission.deniedForever) {
      throw const LocationException(
        LocationProblem.deniedForever,
        'A localização foi bloqueada para esta app. Autorize-a nas definições do telemóvel.',
      );
    }

    try {
      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 15),
        ),
      );
      return lastPosition = LatLng(pos.latitude, pos.longitude);
    } on TimeoutException {
      final last = await _lastKnown();
      if (last != null) return lastPosition = last;
      throw const LocationException(
        LocationProblem.unavailable,
        'Não foi possível obter a localização a tempo. Tente de novo junto a uma janela.',
      );
    } catch (_) {
      final last = await _lastKnown();
      if (last != null) return lastPosition = last;
      throw const LocationException(
        LocationProblem.unavailable,
        'Não foi possível obter a localização.',
      );
    }
  }

  /// Só devolve a posição se a app já tiver autorização (não mostra pedidos).
  static Future<LatLng?> positionIfAllowed() async {
    try {
      if (lastPosition != null) return lastPosition;
      final permission = await Geolocator.checkPermission();
      if (permission != LocationPermission.always &&
          permission != LocationPermission.whileInUse) {
        return null;
      }
      return await currentPosition();
    } catch (_) {
      return null;
    }
  }

  static Future<LatLng?> _lastKnown() async {
    try {
      final p = await Geolocator.getLastKnownPosition(); // não existe na web
      return p == null ? null : LatLng(p.latitude, p.longitude);
    } catch (_) {
      return null;
    }
  }

  static Future<void> openSettings(LocationProblem problem) async {
    if (problem == LocationProblem.serviceOff) {
      await Geolocator.openLocationSettings();
    } else {
      await Geolocator.openAppSettings();
    }
  }

  // ------------------------------------------------------------ distâncias

  static const _distance = Distance();

  static double metersTo(LatLng from, CollectionPoint p) =>
      _distance.as(LengthUnit.Meter, from, LatLng(p.lat, p.lng));

  /// «850 m» ou «2,4 km».
  static String formatMeters(double meters) {
    if (meters < 1000) return '${(meters / 10).round() * 10} m';
    final km = meters / 1000;
    final text = km < 10 ? km.toStringAsFixed(1) : km.toStringAsFixed(0);
    return '${text.replaceAll('.', ',')} km';
  }

  /// Pontos ordenados do mais perto para o mais longe, com a distância preenchida.
  static List<CollectionPoint> sortByDistance(LatLng from, List<CollectionPoint> points) {
    final withMeters = [
      for (final p in points) (p, metersTo(from, p)),
    ]..sort((a, b) => a.$2.compareTo(b.$2));
    return [for (final (p, m) in withMeters) p.withDistance(formatMeters(m))];
  }

  // ------------------------------------------------------------ navegação

  /// Abre o Google Maps (app ou browser) com o caminho até ao ponto.
  static Future<bool> openDirections(CollectionPoint p, {String mode = 'transit'}) async {
    final uri = Uri.https('www.google.com', '/maps/dir/', {
      'api': '1',
      'destination': '${p.lat},${p.lng}',
      'travelmode': mode,
    });
    try {
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      return false;
    }
  }
}
