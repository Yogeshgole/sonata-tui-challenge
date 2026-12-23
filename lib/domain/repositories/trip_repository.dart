import '../entities/city.dart';
import '../entities/flight_connection.dart';

abstract interface class TripRepository {
  Future<List<FlightConnection>> getConnections();
  Future<List<City>> getCities();
}
