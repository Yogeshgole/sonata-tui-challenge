import 'flight_connection.dart';

class RouteResult {
  const RouteResult({required this.legs, required this.totalPrice});

  final List<FlightConnection> legs;
  final double totalPrice;
}
