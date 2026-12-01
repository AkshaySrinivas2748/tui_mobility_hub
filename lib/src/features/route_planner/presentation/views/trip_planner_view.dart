import 'package:flutter/widget_previews.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tui_mobility_hub/src/features/server_health/presentation/cubit/health_cubit.dart';

import '../../../../core/di/injector.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../destinations/domain/entities/destination_city.dart';
import '../../../destinations/presentation/cubit/destinations_cubit.dart';
import '../../domain/entitites/route_leg.dart';
import '../../domain/entitites/trip_route.dart';
import '../cubit/route_planner_cubit.dart';

@Preview(
  name: 'Connected Trip Planner - Light',
  group: 'TUI Mobility Hub',
  brightness: Brightness.light,
  size: Size(412, 915),
)
Widget connectedTripPlannerLightPreview() => MaterialApp(
  debugShowCheckedModeBanner: false,
  theme: AppTheme.lightTheme,
  home: const TripPlannerScreen(),
);

@Preview(
  name: 'Connected Trip Planner - Dark',
  group: 'TUI Mobility Hub',
  brightness: Brightness.dark,
  size: Size(412, 915),
)
Widget connectedTripPlannerDarkPreview() => MaterialApp(
  debugShowCheckedModeBanner: false,
  theme: AppTheme.darkTheme,
  home: const TripPlannerScreen(),
);

class TripPlannerScreen extends StatelessWidget {
  const TripPlannerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<DestinationsCubit>(
          create: (_) => getIt<DestinationsCubit>()..loadCities(),
        ),
        BlocProvider<RoutePlannerCubit>(
          create: (_) => getIt<RoutePlannerCubit>()..loadConnections(),
        ),
      ],
      child: const _TripPlannerView(),
    );
  }
}

class _TripPlannerView extends StatelessWidget {
  const _TripPlannerView();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return BlocListener<DestinationsCubit, DestinationsState>(
      listenWhen: (prev, curr) => prev.selectedCity != curr.selectedCity,
      listener: (context, state) {
        final selected = state.selectedCity;
        if (selected != null) {
          context.read<RoutePlannerCubit>().setDestinationCity(selected.name);
        }
      },
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            onPressed: () {},
            icon: const Icon(Icons.account_circle_outlined),
          ),
          title: Text(
            'TUI Mobility Hub',
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          actions: [
            IconButton(
              onPressed: () {
                context.read<HealthCubit>().checkHealth();
                if (context.read<HealthCubit>().state.status ==
                    HealthStatus.healthy) {
                  context.read<DestinationsCubit>().loadCities();
                  context.read<RoutePlannerCubit>().loadConnections();
                }
              },
              icon: const Icon(Icons.refresh_rounded),
            ),
          ],
        ),
        body: BlocBuilder<RoutePlannerCubit, RoutePlannerState>(
          builder: (context, routeState) {
            if (routeState.status == RoutePlannerStatus.initial ||
                routeState.status == RoutePlannerStatus.loading) {
              return const Center(child: CircularProgressIndicator());
            }

            if (routeState.status == RoutePlannerStatus.error) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        // routeState.errorMessage ??
                        'Failed to load route data.',
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 12),
                      FilledButton(
                        onPressed: () =>
                            context.read<RoutePlannerCubit>().loadConnections(),
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                ),
              );
            }

            if (routeState.status == RoutePlannerStatus.empty) {
              return const Center(
                child: Text('No flight connections available.'),
              );
            }

            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              children: [
                Text(
                  'Popular Destinations',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 12),
                const _ConnectedDestinationsCarousel(),
                const SizedBox(height: 20),
                Text(
                  'Plan Your Journey',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 12),
                _JourneySearchSection(routeState: routeState),
                const SizedBox(height: 20),
                Text(
                  'Route Results',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 12),
                _RouteResultsSection(routeState: routeState),
                const SizedBox(height: 16),
                _RouteMapCard(route: routeState.route),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _ConnectedDestinationsCarousel extends StatelessWidget {
  const _ConnectedDestinationsCarousel();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return BlocBuilder<DestinationsCubit, DestinationsState>(
      builder: (context, state) {
        if (state.status == DestinationsStatus.loading) {
          return const SizedBox(
            height: 126,
            child: Center(child: CircularProgressIndicator()),
          );
        }

        if (state.status == DestinationsStatus.error) {
          return Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Text(
                state.errorMessage ?? 'Unable to load destinations.',
                style: theme.textTheme.bodyMedium,
              ),
            ),
          );
        }

        if (state.cities.isEmpty) {
          return Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Text(
                'No popular destinations available.',
                style: theme.textTheme.bodyMedium,
              ),
            ),
          );
        }

        return SizedBox(
          height: 126,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: state.cities.length,
            separatorBuilder: (_, _) => const SizedBox(width: 10),
            itemBuilder: (context, index) {
              final DestinationCity city = state.cities[index];
              final isSelected = state.selectedCity?.name == city.name;

              return InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: () =>
                    context.read<DestinationsCubit>().selectDestination(city),
                child: Container(
                  width: 108,
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: colors.surface,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: isSelected ? colors.primary : theme.dividerColor,
                      width: isSelected ? 2 : 1,
                    ),
                  ),
                  child: Column(
                    children: [
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: _CityArtwork(source: city.imageUrl),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        city.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.labelMedium?.copyWith(
                          fontWeight: isSelected
                              ? FontWeight.w700
                              : FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}

class _CityArtwork extends StatelessWidget {
  const _CityArtwork({required this.source});

  final String source;

  @override
  Widget build(BuildContext context) {
    if (source.startsWith('http://') || source.startsWith('https://')) {
      return SvgPicture.network(
        source,
        fit: BoxFit.cover,
        width: double.infinity,
      );
    }
    return SvgPicture.string(source, fit: BoxFit.cover, width: double.infinity);
  }
}

class _JourneySearchSection extends StatelessWidget {
  const _JourneySearchSection({required this.routeState});

  final RoutePlannerState routeState;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<RoutePlannerCubit>();
    final cities = routeState.availableCities;

    final departureValue = cities.contains(routeState.departureCity)
        ? routeState.departureCity
        : null;
    final destinationValue = cities.contains(routeState.destinationCity)
        ? routeState.destinationCity
        : null;

    return Column(
      children: [
        DropdownButtonFormField<String>(
          key: ValueKey('dep_${departureValue ?? ''}'),
          initialValue: departureValue,
          decoration: const InputDecoration(
            labelText: 'Departure City',
            prefixIcon: Icon(Icons.near_me_outlined),
          ),
          items: cities
              .map(
                (city) =>
                    DropdownMenuItem<String>(value: city, child: Text(city)),
              )
              .toList(),
          onChanged: (value) {
            if (value != null) {
              cubit.setDepartureCity(value);
            }
          },
        ),
        const SizedBox(height: 10),
        DropdownButtonFormField<String>(
          key: ValueKey('dest_${destinationValue ?? ''}'),
          initialValue: destinationValue,
          decoration: const InputDecoration(
            labelText: 'Destination City',
            prefixIcon: Icon(Icons.location_on_outlined),
          ),
          items: cities
              .map(
                (city) =>
                    DropdownMenuItem<String>(value: city, child: Text(city)),
              )
              .toList(),
          onChanged: (value) {
            if (value != null) {
              cubit.setDestinationCity(value);
              final matchingCity = context
                  .read<DestinationsCubit>()
                  .state
                  .cities
                  .where((c) => c.name == value)
                  .firstOrNull;
              if (matchingCity != null) {
                context.read<DestinationsCubit>().selectDestination(
                  matchingCity,
                );
              }
            }
          },
        ),
        const SizedBox(height: 12),
        FilledButton(
          onPressed: cubit.searchCheapestRoute,
          child: const Text('Find Cheapest Route'),
        ),
      ],
    );
  }
}

class _RouteResultsSection extends StatelessWidget {
  const _RouteResultsSection({required this.routeState});

  final RoutePlannerState routeState;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    if (routeState.status == RoutePlannerStatus.noRouteFound) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            'No route found between ${routeState.departureCity.isEmpty ? "origin" : routeState.departureCity} '
            'and ${routeState.destinationCity.isEmpty ? "destination" : routeState.destinationCity}.',
            style: theme.textTheme.bodyMedium,
          ),
        ),
      );
    }

    final TripRoute? route = routeState.route;
    if (route == null) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            'Select departure and destination cities, then tap Find Cheapest Route.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
        ),
      );
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          children: [
            Text(
              '\$${route.totalPrice.toStringAsFixed(0)}',
              style: theme.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w800,
                color: colors.onSurface,
              ),
            ),
            Text(
              'Total Price',
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
            const Divider(height: 22),
            if (route.legs.isEmpty)
              Text(
                'Already at ${route.destinationCity}.',
                style: theme.textTheme.bodyMedium,
              )
            else
              for (var i = 0; i < route.legs.length; i++) ...[
                if (i > 0)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 4),
                    child: Icon(Icons.flight_rounded, size: 18),
                  ),
                _RouteLegTile(legIndex: i + 1, leg: route.legs[i]),
              ],
          ],
        ),
      ),
    );
  }
}

class _RouteLegTile extends StatelessWidget {
  const _RouteLegTile({required this.legIndex, required this.leg});

  final int legIndex;
  final RouteLeg leg;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colors.surfaceContainerHighest.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: theme.dividerColor),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 16,
            backgroundColor: colors.primaryContainer,
            child: Text(
              '$legIndex',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: colors.onPrimaryContainer,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Leg $legIndex: ${leg.departureCity} → ${leg.destinationCity}',
                  style: theme.textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '(${leg.departureCoordinates.latitude.toStringAsFixed(2)}, '
                  '${leg.departureCoordinates.longitude.toStringAsFixed(2)}) → '
                  '(${leg.destinationCoordinates.latitude.toStringAsFixed(2)}, '
                  '${leg.destinationCoordinates.longitude.toStringAsFixed(2)})',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                'Price',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
              Text(
                '\$${leg.price.toStringAsFixed(0)}',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RouteMapCard extends StatelessWidget {
  const _RouteMapCard({required this.route});

  final TripRoute? route;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: SizedBox(
        height: 150,
        child: CustomPaint(
          painter: _RouteLegsPainter(route: route, colors: colors),
          child: const SizedBox.expand(),
        ),
      ),
    );
  }
}

class _RouteLegsPainter extends CustomPainter {
  _RouteLegsPainter({required this.route, required this.colors});

  final TripRoute? route;
  final ColorScheme colors;

  @override
  void paint(Canvas canvas, Size size) {
    final bgPaint = Paint()
      ..color = colors.surfaceContainerHighest.withValues(alpha: 0.55);
    canvas.drawRect(Offset.zero & size, bgPaint);

    final gridPaint = Paint()
      ..color = colors.outlineVariant.withValues(alpha: 0.35)
      ..strokeWidth = 1;
    for (var i = 1; i < 4; i++) {
      final y = size.height * (i / 4);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
      final x = size.width * (i / 4);
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
    }

    final legs = route?.legs ?? const <RouteLeg>[];
    if (legs.isEmpty) {
      return;
    }

    final points = <Offset>[
      _toCanvasOffset(legs.first.departureCoordinates, size),
      for (final leg in legs) _toCanvasOffset(leg.destinationCoordinates, size),
    ];

    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (var i = 1; i < points.length; i++) {
      path.lineTo(points[i].dx, points[i].dy);
    }

    final routePaint = Paint()
      ..color = colors.primary
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke;
    canvas.drawPath(path, routePaint);

    final dotPaint = Paint()..color = colors.primary;
    for (final pt in points) {
      canvas.drawCircle(pt, 5, dotPaint);
    }
  }

  Offset _toCanvasOffset(dynamic geo, Size size) {
    final lat = (geo.latitude as double).clamp(-90.0, 90.0);
    final lng = (geo.longitude as double).clamp(-180.0, 180.0);
    final nx = (lng + 180.0) / 360.0;
    final ny = 1.0 - ((lat + 90.0) / 180.0);
    const padX = 24.0;
    const padY = 20.0;
    return Offset(
      padX + nx * (size.width - padX * 2),
      padY + ny * (size.height - padY * 2),
    );
  }

  @override
  bool shouldRepaint(covariant _RouteLegsPainter oldDelegate) =>
      oldDelegate.route != route || oldDelegate.colors != colors;
}
