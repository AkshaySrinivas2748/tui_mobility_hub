import '../repositories/health_repository.dart';

class CheckServerHealth {
  const CheckServerHealth(this._repository);

  final HealthRepository _repository;

  Future<bool> call() => _repository.isHealthy();
}
