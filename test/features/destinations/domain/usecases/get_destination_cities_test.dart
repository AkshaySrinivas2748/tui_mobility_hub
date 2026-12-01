import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:tui_mobility_hub/src/core/error/failure.dart';
import 'package:tui_mobility_hub/src/core/utils/either.dart';
import 'package:tui_mobility_hub/src/features/destinations/domain/entities/destination_city.dart';
import 'package:tui_mobility_hub/src/features/destinations/domain/repositories/destinations_repository.dart';
import 'package:tui_mobility_hub/src/features/destinations/domain/usecases/get_destination_cities.dart';

class _MockDestinationsRepository extends Mock
    implements DestinationsRepository {}

void main() {
  late _MockDestinationsRepository mockRepository;
  late GetDestinationCities useCase;

  setUp(() {
    mockRepository = _MockDestinationsRepository();
    useCase = GetDestinationCities(mockRepository);
  });

  const tCities = [
    DestinationCity(
      name: 'New York',
      imageUrl: 'http://192.168.8.201:8000/assets/cities/new_york.svg',
    ),
    DestinationCity(
      name: 'Tokyo',
      imageUrl: 'http://192.168.8.201:8000/assets/cities/tokyo.svg',
    ),
  ];

  test(
    'returns Right(List<DestinationCity>) when repository succeeds',
    () async {
      when(() => mockRepository.getDestinations())
          .thenAnswer((_) async => const Right(tCities));

      final result = await useCase();

      expect(result, const Right<Failure, List<DestinationCity>>(tCities));
      verify(() => mockRepository.getDestinations()).called(1);
      verifyNoMoreInteractions(mockRepository);
    },
  );

  test(
    'returns Right with empty list when repository returns no cities',
    () async {
      when(() => mockRepository.getDestinations())
          .thenAnswer((_) async => const Right(<DestinationCity>[]));

      final result = await useCase();

      expect(result, const Right<Failure, List<DestinationCity>>([]));
      verify(() => mockRepository.getDestinations()).called(1);
      verifyNoMoreInteractions(mockRepository);
    },
  );

  test('returns Left(Failure) when repository fails', () async {
    const tFailure = NetworkFailure(message: 'Failed to load destinations');
    when(() => mockRepository.getDestinations())
        .thenAnswer((_) async => const Left(tFailure));

    final result = await useCase();

    expect(result, const Left<Failure, List<DestinationCity>>(tFailure));
    verify(() => mockRepository.getDestinations()).called(1);
    verifyNoMoreInteractions(mockRepository);
  });
}
