import 'package:tui_mobility_hub/src/core/error/failure.dart';
import 'package:tui_mobility_hub/src/core/utils/either.dart';
import 'package:tui_mobility_hub/src/features/destinations/domain/entities/flight_connection.dart';
import 'package:tui_mobility_hub/src/features/destinations/domain/repositories/connections_repository.dart';

class GetFlightConnections {
  const GetFlightConnections(this._repository);

  final ConnectionsRepository _repository;

  Future<Either<Failure, List<FlightConnection>>> call() =>
      _repository.getConnections();
}
