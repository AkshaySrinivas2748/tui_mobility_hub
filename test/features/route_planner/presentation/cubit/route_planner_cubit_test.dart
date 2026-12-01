import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:tui_mobility_hub/src/core/error/failure.dart';
import 'package:tui_mobility_hub/src/core/models/geo_point.dart';
import 'package:tui_mobility_hub/src/core/utils/either.dart';
import 'package:tui_mobility_hub/src/features/destinations/domain/entities/flight_connection.dart';
import 'package:tui_mobility_hub/src/features/route_planner/domain/entitites/route_leg.dart';
import 'package:tui_mobility_hub/src/features/route_planner/domain/entitites/trip_route.dart';
import 'package:tui_mobility_hub/src/features/route_planner/domain/usecases/find_cheapest_route.dart';
import 'package:tui_mobility_hub/src/features/route_planner/domain/usecases/get_flight_connections.dart';
import 'package:tui_mobility_hub/src/features/route_planner/presentation/cubit/route_planner_cubit.dart';

class _MockGetFlightConnections extends Mock implements GetFlightConnections {}

class _MockFindCheapestRoute extends Mock implements FindCheapestRoute {}

Matcher _hasState({
  required RoutePlannerStatus status,
  Object? connections = anything,
  Object? availableCities = anything,
  Object? departureCity = anything,
  Object? destinationCity = anything,
  Object? route = anything,
  Object? errorMessage = anything,
}) {
  return isA<RoutePlannerState>()
      .having((s) => s.status, 'status', status)
      .having((s) => s.connections, 'connections', connections)
      .having((s) => s.availableCities, 'availableCities', availableCities)
      .having((s) => s.departureCity, 'departureCity', departureCity)
      .having((s) => s.destinationCity, 'destinationCity', destinationCity)
      .having((s) => s.route, 'route', route)
      .having((s) => s.errorMessage, 'errorMessage', errorMessage);
}

void main() {
  late _MockGetFlightConnections mockGetFlightConnections;
  late _MockFindCheapestRoute mockFindCheapestRoute;

  setUpAll(() {
    registerFallbackValue(<FlightConnection>[]);
  });

  setUp(() {
    mockGetFlightConnections = _MockGetFlightConnections();
    mockFindCheapestRoute = _MockFindCheapestRoute();
  });

  final tConnections = [
    FlightConnection(
      departureCity: 'Tokyo',
      destinationCity: 'New York',
      price: 865.0,
      departureCoordinates: GeoPoint(latitude: 35.6762, longitude: 139.6503),
      destinationCoordinates: GeoPoint(latitude: 40.7128, longitude: -74.006),
    ),
    FlightConnection(
      departureCity: 'New York',
      destinationCity: 'Tokyo',
      price: 840.0,
      departureCoordinates: GeoPoint(latitude: 40.7128, longitude: -74.006),
      destinationCoordinates: GeoPoint(latitude: 35.6762, longitude: 139.6503),
    ),
  ];

  final tRoute = TripRoute(
    departureCity: 'New York',
    destinationCity: 'Tokyo',
    legs: [
      RouteLeg(
        departureCity: 'New York',
        destinationCity: 'Tokyo',
        price: 840.0,
        departureCoordinates: GeoPoint(latitude: 40.7128, longitude: -74.006),
        destinationCoordinates: GeoPoint(
          latitude: 35.6762,
          longitude: 139.6503,
        ),
      ),
    ],
    totalPrice: 840.0,
  );

  test('initial state has RoutePlannerStatus.initial and empty defaults', () {
    final cubit = RoutePlannerCubit(
      mockGetFlightConnections,
      mockFindCheapestRoute,
    );

    expect(cubit.state.status, RoutePlannerStatus.initial);
    expect(cubit.state.connections, isEmpty);
    expect(cubit.state.availableCities, isEmpty);
    expect(cubit.state.departureCity, isEmpty);
    expect(cubit.state.destinationCity, isEmpty);
    expect(cubit.state.route, isNull);
    expect(cubit.state.errorMessage, isNull);

    cubit.close();
  });

  blocTest<RoutePlannerCubit, RoutePlannerState>(
    'loadConnections emits [loading, ready] with sorted unique cities',
    build: () {
      when(() => mockGetFlightConnections())
          .thenAnswer((_) async => Right(tConnections));
      return RoutePlannerCubit(mockGetFlightConnections, mockFindCheapestRoute);
    },
    act: (cubit) => cubit.loadConnections(),
    expect: () => [
      _hasState(status: RoutePlannerStatus.loading, errorMessage: isNull),
      _hasState(
        status: RoutePlannerStatus.ready,
        connections: tConnections,
        availableCities: const ['New York', 'Tokyo'],
        errorMessage: isNull,
      ),
    ],
  );

  blocTest<RoutePlannerCubit, RoutePlannerState>(
    'loadConnections emits [loading, empty] when connections list is empty',
    build: () {
      when(() => mockGetFlightConnections())
          .thenAnswer((_) async => const Right(<FlightConnection>[]));
      return RoutePlannerCubit(mockGetFlightConnections, mockFindCheapestRoute);
    },
    act: (cubit) => cubit.loadConnections(),
    expect: () => [
      _hasState(status: RoutePlannerStatus.loading, errorMessage: isNull),
      _hasState(
        status: RoutePlannerStatus.empty,
        connections: isEmpty,
        availableCities: isEmpty,
        route: isNull,
      ),
    ],
  );

  blocTest<RoutePlannerCubit, RoutePlannerState>(
    'loadConnections emits [loading, error] when use case returns Left',
    build: () {
      when(() => mockGetFlightConnections()).thenAnswer(
        (_) async => const Left(NetworkFailure(message: 'Server unreachable')),
      );
      return RoutePlannerCubit(mockGetFlightConnections, mockFindCheapestRoute);
    },
    act: (cubit) => cubit.loadConnections(),
    expect: () => [
      _hasState(status: RoutePlannerStatus.loading, errorMessage: isNull),
      _hasState(
        status: RoutePlannerStatus.error,
        errorMessage: 'Server unreachable',
      ),
    ],
  );

  blocTest<RoutePlannerCubit, RoutePlannerState>(
    'setDepartureCity and setDestinationCity update cities and clear existing route',
    build: () =>
        RoutePlannerCubit(mockGetFlightConnections, mockFindCheapestRoute),
    seed: () => RoutePlannerState(
      status: RoutePlannerStatus.routeFound,
      connections: tConnections,
      availableCities: const ['New York', 'Tokyo'],
      departureCity: 'New York',
      destinationCity: 'Tokyo',
      route: tRoute,
    ),
    act: (cubit) {
      cubit.setDepartureCity('Tokyo');
      cubit.setDestinationCity('New York');
    },
    expect: () => [
      _hasState(
        departureCity: 'Tokyo',
        route: isNull,
        status: RoutePlannerStatus.routeFound,
      ),
      _hasState(
        status: RoutePlannerStatus.ready,
        departureCity: 'Tokyo',
        destinationCity: 'New York',
        route: isNull,
      ),
    ],
  );

  blocTest<RoutePlannerCubit, RoutePlannerState>(
    'searchCheapestRoute emits routeFound when a route exists',
    build: () {
      when(
        () => mockFindCheapestRoute(
          departureCity: 'New York',
          destinationCity: 'Tokyo',
          connections: tConnections,
        ),
      ).thenReturn(tRoute);
      return RoutePlannerCubit(mockGetFlightConnections, mockFindCheapestRoute);
    },
    seed: () => RoutePlannerState(
      status: RoutePlannerStatus.ready,
      connections: tConnections,
      availableCities: const ['New York', 'Tokyo'],
      departureCity: 'New York',
      destinationCity: 'Tokyo',
    ),
    act: (cubit) => cubit.searchCheapestRoute(),
    expect: () => [
      _hasState(
        status: RoutePlannerStatus.routeFound,
        route: tRoute,
        errorMessage: isNull,
      ),
    ],
  );

  blocTest<RoutePlannerCubit, RoutePlannerState>(
    'searchCheapestRoute emits noRouteFound when FindCheapestRoute returns null',
    build: () {
      when(
        () => mockFindCheapestRoute(
          departureCity: any(named: 'departureCity'),
          destinationCity: any(named: 'destinationCity'),
          connections: any(named: 'connections'),
        ),
      ).thenReturn(null);
      return RoutePlannerCubit(mockGetFlightConnections, mockFindCheapestRoute);
    },
    seed: () => RoutePlannerState(
      status: RoutePlannerStatus.ready,
      connections: tConnections,
      availableCities: const ['New York', 'Tokyo'],
      departureCity: 'Tokyo',
      destinationCity: 'Berlin',
    ),
    act: (cubit) => cubit.searchCheapestRoute(),
    expect: () => [
      _hasState(status: RoutePlannerStatus.noRouteFound, route: isNull),
    ],
  );

  blocTest<RoutePlannerCubit, RoutePlannerState>(
    'searchCheapestRoute emits empty when connections are empty',
    build: () =>
        RoutePlannerCubit(mockGetFlightConnections, mockFindCheapestRoute),
    seed: () => const RoutePlannerState(
      status: RoutePlannerStatus.ready,
      connections: [],
    ),
    act: (cubit) => cubit.searchCheapestRoute(),
    expect: () => [_hasState(status: RoutePlannerStatus.empty, route: isNull)],
    verify: (_) {
      verifyNever(
        () => mockFindCheapestRoute(
          departureCity: any(named: 'departureCity'),
          destinationCity: any(named: 'destinationCity'),
          connections: any(named: 'connections'),
        ),
      );
    },
  );
}
