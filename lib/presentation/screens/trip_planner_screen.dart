import 'package:material_ui/material_ui.dart';
import '../../data/datasources/trip_remote_data_source.dart';
import '../../data/repositories/trip_repository_impl.dart';
import '../../domain/entities/city.dart';
import '../../domain/entities/flight_connection.dart';
import '../../domain/entities/route_result.dart';
import '../../domain/usecases/find_cheapest_route.dart';
import '../widgets/destination_carousel.dart';
import '../widgets/route_map.dart';

class TripPlannerScreen extends StatefulWidget {
  const TripPlannerScreen({super.key});
  @override
  State<TripPlannerScreen> createState() => _TripPlannerScreenState();
}

class _TripPlannerScreenState extends State<TripPlannerScreen> {
  late final TripRemoteDataSource _remote;
  late final TripRepositoryImpl _repository;
  final _routeFinder = FindCheapestRoute();
  List<City> _cities = [];
  List<FlightConnection> _connections = [];
  String? _departure;
  String? _destination;
  RouteResult? _route;
  bool _loading = true;
  bool _searching = false;
  String? _error;
  bool _searched = false;

  @override
  void initState() {
    super.initState();
    _remote = TripRemoteDataSource();
    _repository = TripRepositoryImpl(_remote);
    _load();
  }

  @override
  void dispose() {
    _remote.close();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final results = await Future.wait([
        _repository.getCities(),
        _repository.getConnections(),
      ]);
      if (!mounted) return;
      setState(() {
        _cities = results[0] as List<City>;
        _connections = results[1] as List<FlightConnection>;
        if (_cities.isNotEmpty) {
          _departure ??= _cities.first.name;
          _destination ??= _cities.length > 1 ? _cities[1].name : _cities.first.name;
        }
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = e.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  void _search() {
    if (_departure == null || _destination == null) return;
    if (_departure == _destination) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Choose two different cities.')),
      );
      return;
    }
    setState(() {
      _searching = true;
      _searched = true;
    });
    // Yield one frame so the progress indicator can render.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final result = _routeFinder(
        connections: _connections,
        departure: _departure!,
        destination: _destination!,
      );
      setState(() {
        _route = result;
        _searching = false;
      });
    });
  }

  String _price(double value) {
    final whole = value == value.roundToDouble();
    return whole ? value.toStringAsFixed(0) : value.toStringAsFixed(2);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7F6),
      appBar: AppBar(
        title: const Text('TUI Mobility Hub', style: TextStyle(fontWeight: FontWeight.w800)),
        actions: [
          IconButton(onPressed: _load, tooltip: 'Refresh', icon: const Icon(Icons.refresh)),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? _errorView()
              : RefreshIndicator(
                  onRefresh: _load,
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(18, 12, 18, 28),
                    children: [
                      Text('Plan your next journey',
                          style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
                      const SizedBox(height: 6),
                      Text('Find the lowest-price route between our destinations.',
                          style: theme.textTheme.bodyMedium?.copyWith(color: Colors.black54)),
                      const SizedBox(height: 22),
                      _sectionTitle('YOUR ROUTE'),
                      const SizedBox(height: 10),
                      _citySelector('From', _departure, (value) {
                        setState(() { _departure = value; _searched = false; _route = null; });
                      }),
                      const SizedBox(height: 10),
                      _citySelector('To', _destination, (value) {
                        setState(() { _destination = value; _searched = false; _route = null; });
                      }),
                      const SizedBox(height: 14),
                      SizedBox(
                        height: 52,
                        child: FilledButton.icon(
                          onPressed: _searching ? null : _search,
                          icon: _searching
                              ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                              : const Icon(Icons.search),
                          label: const Text('Find cheapest route'),
                        ),
                      ),
                      const SizedBox(height: 26),
                      _sectionTitle('EXPLORE DESTINATIONS'),
                      const SizedBox(height: 10),
                      DestinationCarousel(
                        cities: _cities,
                        selectedCity: _destination,
                        onSelected: (value) => setState(() {
                          _destination = value;
                          _searched = false;
                          _route = null;
                        }),
                      ),
                      if (_searched && !_searching) ...[
                        const SizedBox(height: 26),
                        if (_route == null)
                          _noRoute()
                        else
                          _resultCard(_route!),
                      ],
                    ],
                  ),
                ),
    );
  }

  Widget _sectionTitle(String value) => Text(
        value,
        style: const TextStyle(fontSize: 12, letterSpacing: 1.3, fontWeight: FontWeight.w800, color: Color(0xFF66736F)),
      );

  Widget _citySelector(String label, String? selected, ValueChanged<String> onChanged) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
      child: DropdownButtonFormField<String>(
        initialValue: selected,
        isExpanded: true,
        decoration: InputDecoration(labelText: label, border: InputBorder.none),
        items: _cities.map((city) => DropdownMenuItem(value: city.name, child: Text(city.name))).toList(),
        onChanged: (value) { if (value != null) onChanged(value); },
      ),
    );
  }

  Widget _noRoute() => Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)),
        child: const Column(
          children: [
            Icon(Icons.alt_route, size: 38, color: Colors.orange),
            SizedBox(height: 8),
            Text('No route found', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            Text('There is no available connection between these cities. Try another destination.',
                textAlign: TextAlign.center, style: TextStyle(color: Colors.black54)),
          ],
        ),
      );

  Widget _resultCard(RouteResult route) {
    final directFlights = _connections
        .where((connection) =>
            connection.from == _departure && connection.to == _destination)
        .toList();
    final directFlight = directFlights.isEmpty ? null : directFlights.first;
    final routeIsDirect = route.legs.length == 1 &&
        route.legs.first.from == _departure &&
        route.legs.first.to == _destination;

    return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: const Color(0xFF073F36),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('CHEAPEST AVAILABLE ROUTE',
                    style: TextStyle(color: Colors.white70, fontSize: 11, letterSpacing: 1.1)),
                const SizedBox(height: 8),
                Text(_price(route.totalPrice),
                    style: const TextStyle(color: Colors.white, fontSize: 34, fontWeight: FontWeight.w800)),
                const Text('Total price (API price units)', style: TextStyle(color: Colors.white70)),
                const SizedBox(height: 12),
                Text('${_departure ?? ''}  →  ${_destination ?? ''}',
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                Text(
                  routeIsDirect
                      ? 'Direct flight'
                      : '${route.legs.length} flight leg(s)',
                  style: const TextStyle(color: Colors.white70),
                ),
              ],
            ),
          ),
          if (directFlight != null) ...[
            const SizedBox(height: 14),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFB8DED3)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.flight_takeoff, color: Color(0xFF087F68)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('DIRECT FLIGHT',
                            style: TextStyle(fontSize: 11, letterSpacing: 1, fontWeight: FontWeight.w800, color: Color(0xFF087F68))),
                        const SizedBox(height: 3),
                        Text('${directFlight.from} → ${directFlight.to}',
                            style: const TextStyle(fontWeight: FontWeight.w600)),
                      ],
                    ),
                  ),
                  Text(_price(directFlight.price),
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                ],
              ),
            ),
          ],
          if (!routeIsDirect) ...[
            const SizedBox(height: 18),
            _sectionTitle('JOURNEY DETAILS'),
            const SizedBox(height: 10),
            ...route.legs.asMap().entries.map((entry) {
            final index = entry.key;
            final leg = entry.value;
            return Container(
              margin: const EdgeInsets.only(bottom: 9),
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(15)),
              child: Row(
                children: [
                  CircleAvatar(
                    backgroundColor: const Color(0xFFE6F3EF),
                    foregroundColor: const Color(0xFF087F68),
                    child: Text('${index + 1}'),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('${leg.from} → ${leg.to}', style: const TextStyle(fontWeight: FontWeight.w700)),
                        Text('Flight connection ${index + 1}', style: const TextStyle(color: Colors.black54, fontSize: 12)),
                      ],
                    ),
                  ),
                  Text(_price(leg.price), style: const TextStyle(fontWeight: FontWeight.w800)),
                ],
              ),
            );
            }),
          ],
          const SizedBox(height: 10),
          _sectionTitle('ROUTE MAP'),
          const SizedBox(height: 10),
          RouteMap(route: route, directFlight: directFlight),
          const SizedBox(height: 6),
          const Text('Map tiles © OpenStreetMap contributors',
              style: TextStyle(fontSize: 10, color: Colors.black54)),
        ],
      );
  }

  Widget _errorView() => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.cloud_off, size: 48, color: Colors.redAccent),
              const SizedBox(height: 12),
              const Text('Unable to load trip data', style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Text(_error!, textAlign: TextAlign.center),
              const SizedBox(height: 16),
              FilledButton.icon(onPressed: _load, icon: const Icon(Icons.refresh), label: const Text('Retry')),
              const SizedBox(height: 8),
              const Text('Check that the company API is running on port 8000.',
                  textAlign: TextAlign.center, style: TextStyle(color: Colors.black54, fontSize: 12)),
            ],
          ),
        ),
      );
}
