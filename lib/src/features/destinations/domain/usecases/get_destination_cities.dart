import '../../../../core/error/failure.dart';
import '../../../../core/utils/either.dart';
import '../entities/destination_city.dart';
import '../repositories/destinations_repository.dart';

class GetDestinationCities {
  const GetDestinationCities(this._repository);

  final DestinationsRepository _repository;

  Future<Either<Failure, List<DestinationCity>>> call() =>
      _repository.getDestinations();
}
