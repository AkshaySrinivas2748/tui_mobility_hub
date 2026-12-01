import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:tui_mobility_hub/src/core/error/failure.dart';
import 'package:tui_mobility_hub/src/core/models/geo_point.dart';
import 'package:tui_mobility_hub/src/core/utils/either.dart';
import 'package:tui_mobility_hub/src/features/destinations/domain/entities/flight_connection.dart';
import 'package:tui_mobility_hub/src/features/destinations/domain/repositories/connections_repository.dart';
import 'package:tui_mobility_hub/src/features/route_planner/domain/usecases/get_flight_connections.dart';

class _MockConnectionsRepository extends Mock implements ConnectionsRepository {}

void main() {
  late _MockConnectionsRepository mockRepository;
  late GetFlightConnections useCase;

  setUp(() {
    mockRepository = _MockConnectionsRepository();
    useCase = GetFlightConnections(mockRepository);
  });

  final tConnections = [
    FlightConnection(
      departureCity: 'New York',
      destinationCity: 'Tokyo',
      price: 840.0,
      departureCoordinates: GeoPoint(latitude: 40.7128, longitude: -74.006),
      destinationCoordinates: GeoPoint(latitude: 35.6762, longitude: 139.6503),
    ),
    FlightConnection(
      departureCity: 'Tokyo',
      destinationCity: 'New York',
      price: 865.0,
      departureCoordinates: GeoPoint(latitude: 35.6762, longitude: 139.6503),
      destinationCoordinates: GeoPoint(latitude: 40.7128, longitude: -74.006),
    ),
  ];

  test(
    'returns Right(List<FlightConnection>) when repository succeeds',
        () async {
      when(() => mockRepository.getConnections())
          .thenAnswer((_) async => Right(tConnections));

      final result = await useCase();

      expect(result.isRight, isTrue);
      result.fold(
            (_) => fail('Expected Right list of FlightConnection'),
            (connections) => expect(connections, tConnections),
      );
      verify(() => mockRepository.getConnections()).called(1);
      verifyNoMoreInteractions(mockRepository);
    },
  );

  test(
    'returns Right with empty list when repository has no connections',
        () async {
      when(() => mockRepository.getConnections())
          .thenAnswer((_) async => const Right(<FlightConnection>[]));

      final result = await useCase();

      expect(result.isRight, isTrue);
      result.fold(
            (_) => fail('Expected Right empty list'),
            (connections) => expect(connections, isEmpty),
      );
      verify(() => mockRepository.getConnections()).called(1);
      verifyNoMoreInteractions(mockRepository);
    },
  );

  test(
    'returns Left(Failure) when repository fails',
        () async {
      const tFailure = NetworkFailure(message: 'Failed to fetch connections');
      when(() => mockRepository.getConnections())
          .thenAnswer((_) async => const Left(tFailure));

      final result = await useCase();

      expect(result.isLeft, isTrue);
      result.fold(
            (failure) => expect(failure, tFailure),
            (_) => fail('Expected Left Failure'),
      );
      verify(() => mockRepository.getConnections()).called(1);
      verifyNoMoreInteractions(mockRepository);
    },
  );
}