import 'package:flutter_test/flutter_test.dart';
import 'package:tui_mobility_hub/src/core/models/geo_point.dart';
import 'package:tui_mobility_hub/src/features/destinations/domain/entities/flight_connection.dart';
import 'package:tui_mobility_hub/src/features/route_planner/domain/entitites/route_leg.dart';
import 'package:tui_mobility_hub/src/features/route_planner/domain/entitites/trip_route.dart';
import 'package:tui_mobility_hub/src/features/route_planner/domain/usecases/find_cheapest_route.dart';

void main() {
  late FindCheapestRoute useCase;

  setUp(() {
    useCase = const FindCheapestRoute();
  });

  const nyLat = 40.7128;
  const nyLng = -74.006;
  const berlinLat = 52.52;
  const berlinLng = 13.405;
  const tokyoLat = 35.6762;
  const tokyoLng = 139.6503;

  final nyToBerlin = FlightConnection(
    departureCity: 'New York',
    destinationCity: 'Berlin',
    price: 350.0,
    departureCoordinates: GeoPoint(latitude: nyLat, longitude: nyLng),
    destinationCoordinates: GeoPoint(latitude: berlinLat, longitude: berlinLng),
  );

  final berlinToTokyo = FlightConnection(
    departureCity: 'Berlin',
    destinationCity: 'Tokyo',
    price: 420.0,
    departureCoordinates: GeoPoint(latitude: berlinLat, longitude: berlinLng),
    destinationCoordinates: GeoPoint(latitude: tokyoLat, longitude: tokyoLng),
  );

  final directNyToTokyo = FlightConnection(
    departureCity: 'New York',
    destinationCity: 'Tokyo',
    price: 950.0,
    departureCoordinates: GeoPoint(latitude: nyLat, longitude: nyLng),
    destinationCoordinates: GeoPoint(latitude: tokyoLat, longitude: tokyoLng),
  );

  final tokyoToNy = FlightConnection(
    departureCity: 'Tokyo',
    destinationCity: 'New York',
    price: 600.0,
    departureCoordinates: GeoPoint(latitude: tokyoLat, longitude: tokyoLng),
    destinationCoordinates: GeoPoint(latitude: nyLat, longitude: nyLng),
  );

  test('returns null when departureCity or destinationCity is blank', () {
    final connections = [nyToBerlin, berlinToTokyo];

    expect(
      useCase(
        departureCity: '   ',
        destinationCity: 'Tokyo',
        connections: connections,
      ),
      isNull,
    );
    expect(
      useCase(
        departureCity: 'New York',
        destinationCity: '  ',
        connections: connections,
      ),
      isNull,
    );
  });

  test('returns zero-cost empty-leg TripRoute when origin equals target', () {
    final result = useCase(
      departureCity: '  Tokyo ',
      destinationCity: 'Tokyo',
      connections: [nyToBerlin, berlinToTokyo],
    );

    expect(result, isA<TripRoute>());
    expect(result!.departureCity, 'Tokyo');
    expect(result.destinationCity, 'Tokyo');
    expect(result.legs, isEmpty);
    expect(result.totalPrice, 0);
  });

  test('picks multi-leg route when cheaper than direct flight', () {
    final result = useCase(
      departureCity: 'New York',
      destinationCity: 'Tokyo',
      connections: [directNyToTokyo, nyToBerlin, berlinToTokyo],
    );

    expect(result, isNotNull);
    expect(result!.departureCity, 'New York');
    expect(result.destinationCity, 'Tokyo');
    expect(result.totalPrice, 770.0);
    expect(result.legs, hasLength(2));
    expect(
      result.legs,
      equals([
        isA<RouteLeg>()
            .having((l) => l.departureCity, 'departureCity', 'New York')
            .having((l) => l.destinationCity, 'destinationCity', 'Berlin')
            .having((l) => l.price, 'price', 350.0),
        isA<RouteLeg>()
            .having((l) => l.departureCity, 'departureCity', 'Berlin')
            .having((l) => l.destinationCity, 'destinationCity', 'Tokyo')
            .having((l) => l.price, 'price', 420.0),
      ]),
    );
  });

  test('handles cycles in connections without looping', () {
    final result = useCase(
      departureCity: 'New York',
      destinationCity: 'Tokyo',
      connections: [nyToBerlin, berlinToTokyo, tokyoToNy, directNyToTokyo],
    );

    expect(result, isNotNull);
    expect(result!.totalPrice, 770.0);
    expect(result.legs.map((l) => l.destinationCity).toList(), [
      'Berlin',
      'Tokyo',
    ]);
  });

  test('ignores negative-priced connections and returns null if unreachable', () {
    final negativeEdge = FlightConnection(
      departureCity: 'New York',
      destinationCity: 'Tokyo',
      price: -100.0,
      departureCoordinates: GeoPoint(latitude: nyLat, longitude: nyLng),
      destinationCoordinates: GeoPoint(latitude: tokyoLat, longitude: tokyoLng),
    );

    final result = useCase(
      departureCity: 'New York',
      destinationCity: 'Tokyo',
      connections: [negativeEdge],
    );

    expect(result, isNull);
  });
}