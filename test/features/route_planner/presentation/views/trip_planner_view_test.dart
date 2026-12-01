import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:tui_mobility_hub/src/core/di/injector.dart';
import 'package:tui_mobility_hub/src/core/models/geo_point.dart';
import 'package:tui_mobility_hub/src/features/destinations/domain/entities/destination_city.dart';
import 'package:tui_mobility_hub/src/features/destinations/presentation/cubit/destinations_cubit.dart';
import 'package:tui_mobility_hub/src/features/route_planner/domain/entitites/route_leg.dart';
import 'package:tui_mobility_hub/src/features/route_planner/domain/entitites/trip_route.dart';
import 'package:tui_mobility_hub/src/features/route_planner/presentation/cubit/route_planner_cubit.dart';
import 'package:tui_mobility_hub/src/features/route_planner/presentation/views/trip_planner_view.dart';
import 'package:tui_mobility_hub/src/features/server_health/presentation/cubit/health_cubit.dart';

class _MockDestinationsCubit extends MockCubit<DestinationsState>
    implements DestinationsCubit {}

class _MockRoutePlannerCubit extends MockCubit<RoutePlannerState>
    implements RoutePlannerCubit {}

class _MockHealthCubit extends MockCubit<HealthState> implements HealthCubit {}

void main() {
  late _MockDestinationsCubit mockDestinationsCubit;
  late _MockRoutePlannerCubit mockRoutePlannerCubit;
  late _MockHealthCubit mockHealthCubit;

  const tCities = [
    DestinationCity(name: 'New York', imageUrl: 'assets/ny.svg'),
    DestinationCity(name: 'Tokyo', imageUrl: 'assets/tokyo.svg'),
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

  // setUpAll(() {
  //   getIt.registerLazySingleton<DestinationsCubit>(() => mockDestinationsCubit);
  //   getIt.registerLazySingleton<RoutePlannerCubit>(() => mockRoutePlannerCubit);
  //   getIt.registerLazySingleton<HealthCubit>(() => mockHealthCubit);
  // });

  setUp(() {
    mockDestinationsCubit = _MockDestinationsCubit();
    mockRoutePlannerCubit = _MockRoutePlannerCubit();
    mockHealthCubit = _MockHealthCubit();
    getIt.registerLazySingleton<DestinationsCubit>(() => mockDestinationsCubit);
    getIt.registerLazySingleton<RoutePlannerCubit>(() => mockRoutePlannerCubit);
    getIt.registerLazySingleton<HealthCubit>(() => mockHealthCubit);

    when(() => mockDestinationsCubit.state).thenReturn(
      const DestinationsState(
        status: DestinationsStatus.loaded,
        cities: tCities,
      ),
    );
    when(() => mockRoutePlannerCubit.state).thenReturn(
      const RoutePlannerState(
        status: RoutePlannerStatus.ready,
        availableCities: ['New York', 'Tokyo'],
      ),
    );
    when(() => mockHealthCubit.state)
        .thenReturn(const HealthState(status: HealthStatus.healthy));
    when(() => mockDestinationsCubit.loadCities()).thenAnswer((_) async {});
    when(() => mockRoutePlannerCubit.loadConnections())
        .thenAnswer((_) async {});
    when(() => mockHealthCubit.checkHealth()).thenAnswer((_) async {});
  });

  tearDown((){
    getIt.reset();
  });

  Widget buildSubject({
    RoutePlannerState? routeState,
    DestinationsState? destinationsState,
    HealthState? healthState,
  }) {
    if (destinationsState != null) {
      when(() => mockDestinationsCubit.state).thenReturn(destinationsState);
    }
    if (routeState != null) {
      when(() => mockRoutePlannerCubit.state).thenReturn(routeState);
    }
    if (healthState != null) {
      when(() => mockHealthCubit.state).thenReturn(healthState);
    }

    return MaterialApp(home: const TripPlannerScreen());
  }

  testWidgets('shows loading indicator while route planner is loading', (
    tester,
  ) async {
    await tester.pumpWidget(
      buildSubject(
        routeState: const RoutePlannerState(status: RoutePlannerStatus.loading),
      ),
    );

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('shows error state and retries when Retry is tapped', (
    tester,
  ) async {
    await tester.pumpWidget(
      buildSubject(
        routeState: const RoutePlannerState(
          status: RoutePlannerStatus.error,
          errorMessage: 'Failed to load route data.',
        ),
      ),
    );

    expect(find.textContaining('Failed to load route data.'), findsOneWidget);
    verify(() => mockRoutePlannerCubit.loadConnections()).called(1);
    await tester.tap(find.widgetWithText(FilledButton, 'Retry'));
    verify(() => mockRoutePlannerCubit.loadConnections()).called(1);
  });

  testWidgets(
    'renders cities, selects departure/destination, and searches route',
    (tester) async {
      await tester.pumpWidget(buildSubject());

      expect(find.text('Popular Destinations'), findsOneWidget);
      expect(find.text('Plan Your Journey'), findsOneWidget);

      // Select Departure City
      await tester.tap(find.byKey(const ValueKey('dep_')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('New York').last);
      await tester.pumpAndSettle();
      verify(() => mockRoutePlannerCubit.setDepartureCity('New York'))
          .called(1);

      // Select Destination City
      await tester.tap(find.byKey(const ValueKey('dest_')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Tokyo').last);
      await tester.pumpAndSettle();
      verify(() => mockRoutePlannerCubit.setDestinationCity('Tokyo')).called(1);
      verify(() => mockDestinationsCubit.selectDestination(tCities.last))
          .called(1);

      // Tap Find Cheapest Route
      await tester.tap(
        find.widgetWithText(FilledButton, 'Find Cheapest Route'),
      );
      verify(() => mockRoutePlannerCubit.searchCheapestRoute()).called(1);
    },
  );

  testWidgets('renders total price and route leg when routeFound', (
    tester,
  ) async {
    await tester.pumpWidget(
      buildSubject(
        routeState: RoutePlannerState(
          status: RoutePlannerStatus.routeFound,
          availableCities: const ['New York', 'Tokyo'],
          departureCity: 'New York',
          destinationCity: 'Tokyo',
          route: tRoute,
        ),
      ),
    );

    expect(find.text('\$840'), findsNWidgets(2));
    expect(find.text('Leg 1: New York → Tokyo'), findsOneWidget);
    expect(find.byType(CustomPaint), findsWidgets);
  });

  testWidgets('shows no route message when status is noRouteFound', (
    tester,
  ) async {
    await tester.pumpWidget(
      buildSubject(
        routeState: const RoutePlannerState(
          status: RoutePlannerStatus.noRouteFound,
          availableCities: ['New York', 'Tokyo'],
          departureCity: 'New York',
          destinationCity: 'Tokyo',
        ),
      ),
    );

    expect(
      find.text('No route found between New York and Tokyo.'),
      findsOneWidget,
    );
  });
}
