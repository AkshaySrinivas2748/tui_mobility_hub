import 'package:tui_mobility_hub/src/core/models/geo_point.dart';

class FlightConnection {
  const FlightConnection({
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
