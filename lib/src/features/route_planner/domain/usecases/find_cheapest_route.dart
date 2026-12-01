import 'package:tui_mobility_hub/src/features/destinations/domain/entities/flight_connection.dart';
import 'package:tui_mobility_hub/src/features/route_planner/domain/entitites/route_leg.dart';
import 'package:tui_mobility_hub/src/features/route_planner/domain/entitites/trip_route.dart';

class FindCheapestRoute {
  const FindCheapestRoute();

  /// Evaluates direct and multi-leg flights using Dijkstra's algorithm on
  /// [connections] and returns the lowest-cost [TripRoute], or `null` when
  /// no path exists between [departureCity] and [destinationCity].
  TripRoute? call({
    required String departureCity,
    required String destinationCity,
    required List<FlightConnection> connections,
  }) {
    final origin = departureCity.trim();
    final target = destinationCity.trim();
    if (origin.isEmpty || target.isEmpty) {
      return null;
    }

    if (origin == target) {
      return TripRoute(
        departureCity: origin,
        destinationCity: target,
        legs: const [],
        totalPrice: 0,
      );
    }

    final adjacency = <String, List<FlightConnection>>{};
    for (final connection in connections) {
      if (connection.price < 0) {
        continue;
      }
      adjacency.putIfAbsent(connection.departureCity, () => []).add(connection);
    }

    if (!adjacency.containsKey(origin)) {
      return null;
    }

    final bestCost = <String, double>{origin: 0};
    final previousEdge = <String, FlightConnection>{};
    final visited = <String>{};

    while (true) {
      String? current;
      var currentCost = double.infinity;

      for (final entry in bestCost.entries) {
        if (!visited.contains(entry.key) && entry.value < currentCost) {
          currentCost = entry.value;
          current = entry.key;
        }
      }

      if (current == null || current == target) {
        break;
      }

      visited.add(current);

      final outgoing = adjacency[current] ?? const [];
      for (final edge in outgoing) {
        final next = edge.destinationCity;
        if (visited.contains(next)) {
          continue;
        }
        final candidateCost = currentCost + edge.price;
        if (candidateCost < (bestCost[next] ?? double.infinity)) {
          bestCost[next] = candidateCost;
          previousEdge[next] = edge;
        }
      }
    }

    if (!previousEdge.containsKey(target)) {
      return null;
    }

    final legs = <RouteLeg>[];
    var cursor = target;
    while (cursor != origin) {
      final edge = previousEdge[cursor];
      if (edge == null) {
        return null;
      }
      legs.add(
        RouteLeg(
          departureCity: edge.departureCity,
          destinationCity: edge.destinationCity,
          price: edge.price,
          departureCoordinates: edge.departureCoordinates,
          destinationCoordinates: edge.destinationCoordinates,
        ),
      );
      cursor = edge.departureCity;
    }

    final orderedLegs = legs.reversed.toList(growable: false);
    final total = orderedLegs.fold<double>(0, (sum, leg) => sum + leg.price);

    return TripRoute(
      departureCity: origin,
      destinationCity: target,
      legs: orderedLegs,
      totalPrice: total,
    );
  }
}
