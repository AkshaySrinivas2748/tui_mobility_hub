import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:tui_mobility_hub/src/core/error/failure.dart';
import 'package:tui_mobility_hub/src/core/utils/either.dart';
import 'package:tui_mobility_hub/src/features/destinations/domain/entities/destination_city.dart';
import 'package:tui_mobility_hub/src/features/destinations/domain/usecases/get_destination_cities.dart';
import 'package:tui_mobility_hub/src/features/destinations/presentation/cubit/destinations_cubit.dart';

class _MockGetDestinationCities extends Mock implements GetDestinationCities {}

Matcher _hasState({
  required DestinationsStatus status,
  List<DestinationCity>? cities,
  Object? selectedCity = anything,
  Object? errorMessage = anything,
}) {
  return isA<DestinationsState>()
      .having((s) => s.status, 'status', status)
      .having((s) => s.cities, 'cities', cities ?? anything)
      .having((s) => s.selectedCity, 'selectedCity', selectedCity)
      .having((s) => s.errorMessage, 'errorMessage', errorMessage);
}

void main() {
  late _MockGetDestinationCities mockGetDestinationCities;

  setUp(() {
    mockGetDestinationCities = _MockGetDestinationCities();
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

  test('initial state has DestinationsStatus.initial and empty fields', () {
    final cubit = DestinationsCubit(mockGetDestinationCities);

    expect(cubit.state.status, DestinationsStatus.initial);
    expect(cubit.state.cities, isEmpty);
    expect(cubit.state.selectedCity, isNull);
    expect(cubit.state.errorMessage, isNull);

    cubit.close();
  });

  blocTest<DestinationsCubit, DestinationsState>(
    'emits [loading, loaded] with cities when use case succeeds',
    build: () {
      when(() => mockGetDestinationCities())
          .thenAnswer((_) async => const Right(tCities));
      return DestinationsCubit(mockGetDestinationCities);
    },
    act: (cubit) => cubit.loadCities(),
    expect: () => [
      _hasState(
        status: DestinationsStatus.loading,
        errorMessage: isNull,
      ),
      _hasState(
        status: DestinationsStatus.loaded,
        cities: tCities,
        errorMessage: isNull,
      ),
    ],
    verify: (_) {
      verify(() => mockGetDestinationCities()).called(1);
    },
  );

  blocTest<DestinationsCubit, DestinationsState>(
    'emits [loading, error] with errorMessage when use case fails',
    build: () {
      when(() => mockGetDestinationCities()).thenAnswer(
            (_) async => const Left(NetworkFailure(message: 'Failed to load destinations')),
      );
      return DestinationsCubit(mockGetDestinationCities);
    },
    act: (cubit) => cubit.loadCities(),
    expect: () => [
      _hasState(
        status: DestinationsStatus.loading,
        errorMessage: isNull,
      ),
      _hasState(
        status: DestinationsStatus.error,
        errorMessage: 'Failed to load destinations',
      ),
    ],
    verify: (_) {
      verify(() => mockGetDestinationCities()).called(1);
    },
  );

  blocTest<DestinationsCubit, DestinationsState>(
    'updates and clears selectedCity cleanly',
    build: () => DestinationsCubit(mockGetDestinationCities),
    seed: () => const DestinationsState(
      status: DestinationsStatus.loaded,
      cities: tCities,
    ),
    act: (cubit) {
      cubit.selectDestination(tCities.first);
      cubit.clearSelection();
    },
    expect: () => [
      _hasState(
        status: DestinationsStatus.loaded,
        cities: tCities,
        selectedCity: tCities.first,
      ),
      _hasState(
        status: DestinationsStatus.loaded,
        cities: tCities,
        selectedCity: isNull,
      ),
    ],
  );
}