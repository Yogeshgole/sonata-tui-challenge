import 'geo_point.dart';

class FlightConnection {
  const FlightConnection({
    required this.from,
    required this.to,
    required this.price,
    this.fromCoordinates,
    this.toCoordinates,
  });

  final String from;
  final String to;
  final double price;
  final GeoPoint? fromCoordinates;
  final GeoPoint? toCoordinates;
}
