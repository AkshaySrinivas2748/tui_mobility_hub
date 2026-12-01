import 'package:get_it/get_it.dart';
import 'package:tui_mobility_hub/src/features/destinations/data/repositories/connections_repository_impl.dart';
import 'package:tui_mobility_hub/src/features/destinations/data/repositories/destinations_repository_impl.dart';
import 'package:tui_mobility_hub/src/features/server_health/data/repositories/health_repository_impl.dart';
import 'package:tui_mobility_hub/src/features/server_health/domain/usecases/check_server_health.dart';
import 'package:tui_mobility_hub/src/features/server_health/presentation/cubit/health_cubit.dart';

import '../../features/destinations/data/repositories/mock_connections_repository.dart';
import '../../features/destinations/data/repositories/mock_destinations_repository.dart';
import '../../features/server_health/data/repositories/mock_health_repository.dart';
import '../../features/destinations/domain/repositories/connections_repository.dart';
import '../../features/destinations/domain/repositories/destinations_repository.dart';
import '../../features/server_health/domain/repositories/health_repository.dart';
import '../../features/destinations/domain/usecases/get_destination_cities.dart';
import '../../features/destinations/presentation/cubit/destinations_cubit.dart';
import '../../features/route_planner/domain/usecases/find_cheapest_route.dart';
import '../../features/route_planner/domain/usecases/get_flight_connections.dart';
import '../../features/route_planner/presentation/cubit/route_planner_cubit.dart';

final GetIt getIt = GetIt.instance;

Future<void> configureDependencies({bool useMock = true}) async {
  if (getIt.isRegistered<DestinationsRepository>() ||
      getIt.isRegistered<ConnectionsRepository>() ||
      getIt.isRegistered<HealthRepository>() ||
      getIt.isRegistered<DestinationsCubit>() ||
      getIt.isRegistered<RoutePlannerCubit>()) {
    await getIt.reset();
  }

  if (useMock) {
    getIt.registerLazySingleton<DestinationsRepository>(
      () => MockDestinationsRepository(),
    );
    getIt.registerLazySingleton<ConnectionsRepository>(
      () => MockConnectionsRepository(),
    );
    getIt.registerLazySingleton<HealthRepository>(() => MockHealthRepository());
  } else {
    getIt.registerLazySingleton<DestinationsRepository>(
      () => DestinationsRepositoryImpl(),
    );
    getIt.registerLazySingleton<ConnectionsRepository>(
      () => ConnectionsRepositoryImpl(),
    );
    getIt.registerLazySingleton<HealthRepository>(() => HealthRepositoryImpl());
  }

  getIt.registerLazySingleton<GetDestinationCities>(
    () => GetDestinationCities(getIt<DestinationsRepository>()),
  );
  getIt.registerLazySingleton<GetFlightConnections>(
    () => GetFlightConnections(getIt<ConnectionsRepository>()),
  );
  getIt.registerLazySingleton<FindCheapestRoute>(
    () => const FindCheapestRoute(),
  );

  getIt.registerLazySingleton<CheckServerHealth>(
    () => CheckServerHealth(getIt<HealthRepository>()),
  );

  getIt.registerFactory<DestinationsCubit>(
    () => DestinationsCubit(getIt<GetDestinationCities>()),
  );
  getIt.registerFactory<RoutePlannerCubit>(
    () => RoutePlannerCubit(
      getIt<GetFlightConnections>(),
      getIt<FindCheapestRoute>(),
    ),
  );
  getIt.registerFactory<HealthCubit>(
    () => HealthCubit(getIt<CheckServerHealth>()),
  );
}
