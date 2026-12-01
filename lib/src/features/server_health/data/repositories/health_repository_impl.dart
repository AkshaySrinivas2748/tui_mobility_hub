import '../../../../core/app_config/app_config.dart';
import '../../domain/repositories/health_repository.dart';

import 'package:http/http.dart' as http;

class HealthRepositoryImpl implements HealthRepository {
  HealthRepositoryImpl({http.Client? client, String? baseUrl})
    : _client = client ?? http.Client(),
      _baseUrl = baseUrl ?? ApiConfig.baseUrl;

  final http.Client _client;
  final String _baseUrl;

  @override
  Future<bool> isHealthy() async {
    try {
      final baseUri = Uri.parse(_baseUrl);
      final healthUri = baseUri.resolve('/health');
      final response = await _client.get(healthUri);
      return response.statusCode == 200;
    } catch (_) {
      return false;
    }
  }
}
