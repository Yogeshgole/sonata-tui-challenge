import 'dart:collection';
import '../entities/flight_connection.dart';
import '../entities/route_result.dart';

/// Dijkstra's algorithm: all connection prices must be non-negative.
class FindCheapestRoute {
  RouteResult? call({
    required List<FlightConnection> connections,
    required String departure,
    required String destination,
  }) {
    if (departure == destination) {
      return const RouteResult(legs: [], totalPrice: 0);
    }

    final graph = <String, List<FlightConnection>>{};
    for (final connection in connections) {
      if (connection.price < 0) {
        throw ArgumentError('Dijkstra requires non-negative prices.');
      }
      graph.putIfAbsent(connection.from, () => []).add(connection);
    }

    final distances = <String, double>{departure: 0};
    final previous = <String, FlightConnection>{};
    final visited = <String>{};
    final queue = PriorityQueue<_QueueEntry>((a, b) => a.cost.compareTo(b.cost));
    queue.add(_QueueEntry(departure, 0));

    while (queue.isNotEmpty) {
      final current = queue.removeFirst();
      if (visited.contains(current.city)) continue;
      visited.add(current.city);
      if (current.city == destination) break;

      for (final edge in graph[current.city] ?? const <FlightConnection>[]) {
        if (visited.contains(edge.to)) continue;
        final candidate = current.cost + edge.price;
        if (candidate < (distances[edge.to] ?? double.infinity)) {
          distances[edge.to] = candidate;
          previous[edge.to] = edge;
          queue.add(_QueueEntry(edge.to, candidate));
        }
      }
    }

    final total = distances[destination];
    if (total == null) return null;

    final legs = <FlightConnection>[];
    var city = destination;
    while (city != departure) {
      final edge = previous[city];
      if (edge == null) return null;
      legs.add(edge);
      city = edge.from;
    }
    return RouteResult(legs: legs.reversed.toList(), totalPrice: total);
  }
}

class _QueueEntry {
  const _QueueEntry(this.city, this.cost);
  final String city;
  final double cost;
}

class PriorityQueue<T> {
  PriorityQueue(this.compare);
  final int Function(T, T) compare;
  final List<T> _items = [];

  bool get isNotEmpty => _items.isNotEmpty;

  void add(T value) {
    _items.add(value);
    var i = _items.length - 1;
    while (i > 0) {
      final parent = (i - 1) ~/ 2;
      if (compare(_items[parent], _items[i]) <= 0) break;
      final temp = _items[parent];
      _items[parent] = _items[i];
      _items[i] = temp;
      i = parent;
    }
  }

  T removeFirst() {
    if (_items.isEmpty) throw StateError('Queue is empty');
    final result = _items.first;
    final last = _items.removeLast();
    if (_items.isNotEmpty) {
      _items[0] = last;
      var i = 0;
      while (true) {
        final left = 2 * i + 1;
        final right = left + 1;
        var smallest = i;
        if (left < _items.length && compare(_items[left], _items[smallest]) < 0) {
          smallest = left;
        }
        if (right < _items.length && compare(_items[right], _items[smallest]) < 0) {
          smallest = right;
        }
        if (smallest == i) break;
        final temp = _items[i];
        _items[i] = _items[smallest];
        _items[smallest] = temp;
        i = smallest;
      }
    }
    return result;
  }
}
