import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:tui_mobility_hub/src/features/server_health/domain/usecases/check_server_health.dart';
import 'package:tui_mobility_hub/src/features/server_health/presentation/cubit/health_cubit.dart';

class _MockCheckServerHealth extends Mock implements CheckServerHealth {}

void main() {
  late _MockCheckServerHealth mockCheckServerHealth;

  setUp(() {
    mockCheckServerHealth = _MockCheckServerHealth();
  });

  test('initial state has HealthStatus.initial', () {
    final cubit = HealthCubit(mockCheckServerHealth);
    expect(cubit.state.status, HealthStatus.initial);
    cubit.close();
  });

  blocTest<HealthCubit, HealthState>(
    'emits [checking, healthy] when CheckServerHealth returns true',
    build: () {
      when(() => mockCheckServerHealth()).thenAnswer((_) async => true);
      return HealthCubit(mockCheckServerHealth);
    },
    act: (cubit) => cubit.checkHealth(),
    expect: () => [
      isA<HealthState>().having((s) => s.status, 'status', HealthStatus.checking),
      isA<HealthState>().having((s) => s.status, 'status', HealthStatus.healthy),
    ],
    verify: (_) {
      verify(() => mockCheckServerHealth()).called(1);
    },
  );

  blocTest<HealthCubit, HealthState>(
    'emits [checking, unhealthy] when CheckServerHealth returns false',
    build: () {
      when(() => mockCheckServerHealth()).thenAnswer((_) async => false);
      return HealthCubit(mockCheckServerHealth);
    },
    act: (cubit) => cubit.checkHealth(),
    expect: () => [
      isA<HealthState>().having((s) => s.status, 'status', HealthStatus.checking),
      isA<HealthState>().having(
            (s) => s.status,
        'status',
        HealthStatus.unhealthy,
      ),
    ],
    verify: (_) {
      verify(() => mockCheckServerHealth()).called(1);
    },
  );
}