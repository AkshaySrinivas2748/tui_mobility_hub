import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tui_mobility_hub/src/core/di/injector.dart';

import '../../../route_planner/presentation/views/trip_planner_view.dart';
import '../cubit/health_cubit.dart';

class HealthGatePage extends StatelessWidget {
  const HealthGatePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => getIt<HealthCubit>()..checkHealth(),
      child: BlocBuilder<HealthCubit, HealthState>(
        builder: (context, state) {
          switch (state.status) {
            case HealthStatus.initial:
            case HealthStatus.checking:
              return const Scaffold(
                body: Center(child: CircularProgressIndicator()),
              );
            case HealthStatus.healthy:
              return const TripPlannerScreen();
            case HealthStatus.unhealthy:
              return Scaffold(
                body: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Unable to reach the mobility API server.',
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        FilledButton.icon(
                          onPressed: () =>
                              context.read<HealthCubit>().checkHealth(),
                          icon: const Icon(Icons.refresh),
                          label: const Text('Retry'),
                        ),
                      ],
                    ),
                  ),
                ),
              );
          }
        },
      ),
    );
  }
}
