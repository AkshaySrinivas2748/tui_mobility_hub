import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../../core/app_config/app_config.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/utils/either.dart';
import '../../domain/entities/destination_city.dart';
import '../../domain/repositories/destinations_repository.dart';
import '../models/destination_city_model.dart';

class DestinationsRepositoryImpl implements DestinationsRepository {
  DestinationsRepositoryImpl({http.Client? client, String? baseUrl})
    : _client = client ?? http.Client(),
      _baseUrl = baseUrl ?? ApiConfig.baseUrl;

  final http.Client _client;
  final String _baseUrl;

  @override
  Future<Either<Failure, List<DestinationCity>>> getDestinations() async {
    try {
      final uri = Uri.parse(_baseUrl).resolve('/cities');
      final response = await _client.get(uri);

      if (response.statusCode != 200) {
        return Left(
          NetworkFailure(
            message:
                'Failed to load destinations (HTTP ${response.statusCode})',
          ),
        );
      }

      final decoded = jsonDecode(response.body);
      if (decoded is! List) {
        return const Left(
          FormatFailure(message: 'Unexpected cities payload format'),
        );
      }

      final destinations = decoded
          .whereType<Map<String, dynamic>>()
          .map((item) => DestinationCityModel.fromJson(item).toEntity())
          .toList();

      return Right(destinations);
    } on FormatException catch (e) {
      return Left(
        FormatFailure(message: 'Invalid JSON in cities: ${e.message}'),
      );
    } catch (e) {
      return Left(NetworkFailure(message: 'Error fetching destinations: $e'));
    }
  }
}
