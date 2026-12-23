import '../../domain/entities/city.dart';
import '../../domain/entities/flight_connection.dart';
import '../../domain/repositories/trip_repository.dart';
import '../datasources/trip_remote_data_source.dart';

class TripRepositoryImpl implements TripRepository {
  TripRepositoryImpl(this._remote);
  final TripRemoteDataSource _remote;

  @override
  Future<List<FlightConnection>> getConnections() => _remote.fetchConnections();

  @override
  Future<List<City>> getCities() => _remote.fetchCities();
}
