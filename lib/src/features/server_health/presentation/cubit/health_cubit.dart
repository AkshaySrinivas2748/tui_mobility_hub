import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/usecases/check_server_health.dart';

enum HealthStatus { initial, checking, healthy, unhealthy }

class HealthState {
  const HealthState({this.status = HealthStatus.initial});

  final HealthStatus status;

  HealthState copyWith({HealthStatus? status}) {
    return HealthState(status: status ?? this.status);
  }
}

class HealthCubit extends Cubit<HealthState> {
  HealthCubit(this._checkServerHealth) : super(const HealthState());

  final CheckServerHealth _checkServerHealth;

  Future<void> checkHealth() async {
    emit(state.copyWith(status: HealthStatus.checking));
    final isHealthy = await _checkServerHealth();
    emit(
      state.copyWith(
        status: isHealthy ? HealthStatus.healthy : HealthStatus.unhealthy,
      ),
    );
  }
}
