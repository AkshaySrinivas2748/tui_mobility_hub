import 'route_leg.dart';

class TripRoute {
  const TripRoute({
    required this.departureCity,
    required this.destinationCity,
    required this.legs,
    required this.totalPrice,
  });

  final String departureCity;
  final String destinationCity;
  final List<RouteLeg> legs;
  final double totalPrice;
}
