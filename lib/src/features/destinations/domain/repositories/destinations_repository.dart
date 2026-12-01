import 'package:tui_mobility_hub/src/features/destinations/domain/entities/destination_city.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/utils/either.dart';

abstract interface class DestinationsRepository {
  Future<Either<Failure, List<DestinationCity>>> getDestinations();
}
