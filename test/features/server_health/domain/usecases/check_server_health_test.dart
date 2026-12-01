import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:tui_mobility_hub/src/features/server_health/domain/repositories/health_repository.dart';
import 'package:tui_mobility_hub/src/features/server_health/domain/usecases/check_server_health.dart';

class _MockHealthRepository extends Mock implements HealthRepository {}

void main() {
  late _MockHealthRepository mockRepository;
  late CheckServerHealth useCase;

  setUp(() {
    mockRepository = _MockHealthRepository();
    useCase = CheckServerHealth(mockRepository);
  });

  test('returns true when repository reports server is healthy', () async {
    when(() => mockRepository.isHealthy()).thenAnswer((_) async => true);

    final result = await useCase();

    expect(result, isTrue);
    verify(() => mockRepository.isHealthy()).called(1);
    verifyNoMoreInteractions(mockRepository);
  });

  test('returns false when repository reports server is unhealthy', () async {
    when(() => mockRepository.isHealthy()).thenAnswer((_) async => false);

    final result = await useCase();

    expect(result, isFalse);
    verify(() => mockRepository.isHealthy()).called(1);
    verifyNoMoreInteractions(mockRepository);
  });

  test('propagates exception when repository throws unexpectedly', () async {
    when(() => mockRepository.isHealthy())
        .thenThrow(Exception('Connection refused'));

    expect(() => useCase(), throwsA(isA<Exception>()));
    verify(() => mockRepository.isHealthy()).called(1);
    verifyNoMoreInteractions(mockRepository);
  });
}