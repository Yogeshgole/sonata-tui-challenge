import 'package:material_ui/material_ui.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../../domain/entities/flight_connection.dart';
import '../../domain/entities/route_result.dart';

class RouteMap extends StatelessWidget {
  const RouteMap({super.key, required this.route, this.directFlight});
  final RouteResult route;
  final FlightConnection? directFlight;

  @override
  Widget build(BuildContext context) {
    final points = <LatLng>[];
    for (final leg in route.legs) {
      final from = leg.fromCoordinates;
      final to = leg.toCoordinates;
      if (from != null) points.add(LatLng(from.latitude, from.longitude));
      if (to != null) points.add(LatLng(to.latitude, to.longitude));
    }
    final directFrom = directFlight?.fromCoordinates;
    final directTo = directFlight?.toCoordinates;
    if (directFrom != null) points.add(LatLng(directFrom.latitude, directFrom.longitude));
    if (directTo != null) points.add(LatLng(directTo.latitude, directTo.longitude));
    final unique = <String, LatLng>{};
    for (final point in points) {
      unique['${point.latitude},${point.longitude}'] = point;
    }
    final locations = unique.values.toList();
    if (locations.isEmpty) {
      return const SizedBox(
        height: 180,
        child: Center(child: Text('Coordinates are not available for this route.')),
      );
    }

    final center = LatLng(
      locations.map((p) => p.latitude).reduce((a, b) => a + b) / locations.length,
      locations.map((p) => p.longitude).reduce((a, b) => a + b) / locations.length,
    );

    return SizedBox(
      height: 250,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: FlutterMap(
          options: MapOptions(initialCenter: center, initialZoom: 2),
          children: [
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'com.yogesh.tui_mobility_hub',
            ),
            PolylineLayer(
              polylines: route.legs.map((leg) {
                final a = leg.fromCoordinates;
                final b = leg.toCoordinates;
                if (a == null || b == null) return null;
                return Polyline(
                  points: [
                    LatLng(a.latitude, a.longitude),
                    LatLng(b.latitude, b.longitude),
                  ],
                  strokeWidth: 4,
                  color: const Color(0xFF087F68),
                );
              }).whereType<Polyline>().toList(),
            ),
            if (directFrom != null && directTo != null)
              PolylineLayer(
                polylines: [
                  Polyline(
                    points: [
                      LatLng(directFrom.latitude, directFrom.longitude),
                      LatLng(directTo.latitude, directTo.longitude),
                    ],
                    strokeWidth: 5,
                    color: Colors.orange,
                  ),
                ],
              ),
            MarkerLayer(
              markers: locations.map((point) {
                final isDirectEndpoint = directFrom != null && directTo != null &&
                    (point == LatLng(directFrom.latitude, directFrom.longitude) ||
                        point == LatLng(directTo.latitude, directTo.longitude));
                return Marker(
                  point: point,
                  width: 34,
                  height: 34,
                  child: Icon(
                    Icons.location_on,
                    color: isDirectEndpoint ? Colors.orange : const Color(0xFF087F68),
                    size: 32,
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }
}
