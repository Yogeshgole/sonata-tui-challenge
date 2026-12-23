import '../../domain/entities/flight_connection.dart';
import '../../domain/entities/geo_point.dart';

class ConnectionModel extends FlightConnection {
  const ConnectionModel({
    required super.from,
    required super.to,
    required super.price,
    super.fromCoordinates,
    super.toCoordinates,
  });

  factory ConnectionModel.fromJson(Map<String, dynamic> json) {
    final coordinates = json['coordinates'] as Map<String, dynamic>?;
    final from = coordinates?['from'] as Map<String, dynamic>?;
    final to = coordinates?['to'] as Map<String, dynamic>?;

    GeoPoint? point(Map<String, dynamic>? value) {
      if (value == null) return null;
      final lat = value['lat'];
      final lng = value['long'];
      if (lat is! num || lng is! num) return null;
      return GeoPoint(latitude: lat.toDouble(), longitude: lng.toDouble());
    }

    final price = json['price'];
    if (json['from'] is! String || json['to'] is! String || price is! num) {
      throw const FormatException('Invalid connection record: from, to and numeric price are required.');
    }

    return ConnectionModel(
      from: json['from'] as String,
      to: json['to'] as String,
      price: price.toDouble(),
      fromCoordinates: point(from),
      toCoordinates: point(to),
    );
  }
}
