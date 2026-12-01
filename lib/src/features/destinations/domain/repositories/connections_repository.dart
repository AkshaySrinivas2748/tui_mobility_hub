import 'package:tui_mobility_hub/src/core/error/failure.dart';
import 'package:tui_mobility_hub/src/features/destinations/domain/entities/flight_connection.dart';

import '../../../../core/utils/either.dart';

abstract interface class ConnectionsRepository {
  Future<Either<Failure, List<FlightConnection>>> getConnections();
}
