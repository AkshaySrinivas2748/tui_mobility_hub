import 'package:material_ui/material_ui.dart';
import 'package:tui_mobility_hub/src/core/di/injector.dart';

import 'src/core/theme/app_theme.dart';
import 'src/features/server_health/presentation/views/health_gate_view.dart';

Future<void> main() async {
  await configureDependencies(useMock: false);
  runApp(const MobilityHubApp());
}

class MobilityHubApp extends StatelessWidget {
  const MobilityHubApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'TUI Mobility Hub',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system,
      home: const HealthGatePage(),
    );
  }
}
