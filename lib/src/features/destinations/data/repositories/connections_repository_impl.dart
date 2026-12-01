import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:tui_mobility_hub/src/features/destinations/data/models/flight_connection_model.dart';

import '../../../../core/app_config/app_config.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/utils/either.dart';
import '../../domain/entities/flight_connection.dart';
import '../../domain/repositories/connections_repository.dart';

class ConnectionsRepositoryImpl implements ConnectionsRepository {
  ConnectionsRepositoryImpl({http.Client? client, String? baseUrl})
    : _client = client ?? http.Client(),
      _baseUrl = baseUrl ?? ApiConfig.baseUrl;

  final http.Client _client;
  final String _baseUrl;

  @override
  Future<Either<Failure, List<FlightConnection>>> getConnections() async {
    try {
      final uri = Uri.parse(_baseUrl).resolve('/connections');
      final response = await _client.get(uri);

      if (response.statusCode != 200) {
        return Left(
          NetworkFailure(
            message: 'Failed to load connections (HTTP ${response.statusCode})',
          ),
        );
      }

      final decoded = jsonDecode(response.body);
      if (decoded is! List) {
        return const Left(
          FormatFailure(message: 'Unexpected connections payload format'),
        );
      }

      final connections = decoded
          .whereType<Map<String, dynamic>>()
          .map(_mapConnection)
          .toList();

      return Right(connections);
    } on FormatException catch (e) {
      return Left(
        FormatFailure(message: 'Invalid JSON in connections: ${e.message}'),
      );
    } catch (e) {
      return Left(NetworkFailure(message: 'Error fetching connections: $e'));
    }
  }

  FlightConnection _mapConnection(Map<String, dynamic> json) {
    return FlightConnectionModel.fromJson(json).toEntity();
  }
}
