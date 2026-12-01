import 'package:tui_mobility_hub/src/features/server_health/domain/repositories/health_repository.dart';

class MockHealthRepository implements HealthRepository {
  @override
  Future<bool> isHealthy() async {
    return true;
  }
}
