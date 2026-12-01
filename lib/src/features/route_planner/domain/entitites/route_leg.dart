import '../../../../core/models/geo_point.dart';

class RouteLeg {
  const RouteLeg({
    required this.departureCity,
    required this.destinationCity,
    required this.price,
    required this.departureCoordinates,
    required this.destinationCoordinates,
  });

  final String departureCity;
  final String destinationCity;
  final double price;
  final GeoPoint departureCoordinates;
  final GeoPoint destinationCoordinates;
}
