import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tui_mobility_hub/src/features/destinations/domain/entities/flight_connection.dart';
import 'package:tui_mobility_hub/src/features/route_planner/domain/entitites/trip_route.dart';
import 'package:tui_mobility_hub/src/features/route_planner/domain/usecases/find_cheapest_route.dart';
import 'package:tui_mobility_hub/src/features/route_planner/domain/usecases/get_flight_connections.dart';

enum RoutePlannerStatus {
  initial,
  loading,
  ready,
  routeFound,
  noRouteFound,
  empty,
  error,
}

class RoutePlannerState {
  const RoutePlannerState({
    this.status = RoutePlannerStatus.initial,
    this.connections = const [],
    this.availableCities = const [],
    this.departureCity = '',
    this.destinationCity = '',
    this.route,
    this.errorMessage,
  });

  final RoutePlannerStatus status;
  final List<FlightConnection> connections;
  final List<String> availableCities;
  final String departureCity;
  final String destinationCity;
  final TripRoute? route;
  final String? errorMessage;

  RoutePlannerState copyWith({
    RoutePlannerStatus? status,
    List<FlightConnection>? connections,
    List<String>? availableCities,
    String? departureCity,
    String? destinationCity,
    TripRoute? route,
    bool clearRoute = false,
    String? errorMessage,
    bool clearError = false,
  }) {
    return RoutePlannerState(
      status: status ?? this.status,
      connections: connections ?? this.connections,
      availableCities: availableCities ?? this.availableCities,
      departureCity: departureCity ?? this.departureCity,
      destinationCity: destinationCity ?? this.destinationCity,
      route: clearRoute ? null : (route ?? this.route),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

class RoutePlannerCubit extends Cubit<RoutePlannerState> {
  RoutePlannerCubit(this._getFlightConnections, this._findCheapestRoute)
    : super(const RoutePlannerState());

  final GetFlightConnections _getFlightConnections;
  final FindCheapestRoute _findCheapestRoute;

  Future<void> loadConnections() async {
    emit(state.copyWith(status: RoutePlannerStatus.loading, clearError: true));
    final result = await _getFlightConnections();
    result.fold(
      (failure) => emit(
        state.copyWith(
          status: RoutePlannerStatus.error,
          errorMessage: failure.message,
        ),
      ),
      (connections) {
        if (connections.isEmpty) {
          emit(
            state.copyWith(
              status: RoutePlannerStatus.empty,
              connections: const [],
              availableCities: const [],
              clearRoute: true,
            ),
          );
          return;
        }

        final citySet = <String>{};
        for (final conn in connections) {
          citySet.add(conn.departureCity);
          citySet.add(conn.destinationCity);
        }
        final sortedCities = citySet.toList()..sort();

        emit(
          state.copyWith(
            status: RoutePlannerStatus.ready,
            connections: connections,
            availableCities: sortedCities,
          ),
        );
      },
    );
  }

  void setDepartureCity(String city) {
    emit(state.copyWith(departureCity: city, clearRoute: true));
  }

  void setDestinationCity(String city) {
    emit(
      state.copyWith(
        destinationCity: city,
        clearRoute: true,
        status: state.connections.isEmpty
            ? state.status
            : RoutePlannerStatus.ready,
      ),
    );
  }

  void searchCheapestRoute() {
    if (state.connections.isEmpty) {
      emit(state.copyWith(status: RoutePlannerStatus.empty, clearRoute: true));
      return;
    }

    final found = _findCheapestRoute(
      departureCity: state.departureCity,
      destinationCity: state.destinationCity,
      connections: state.connections,
    );

    if (found == null) {
      emit(
        state.copyWith(
          status: RoutePlannerStatus.noRouteFound,
          clearRoute: true,
        ),
      );
      return;
    }

    emit(
      state.copyWith(
        status: RoutePlannerStatus.routeFound,
        route: found,
        clearError: true,
      ),
    );
  }
}
