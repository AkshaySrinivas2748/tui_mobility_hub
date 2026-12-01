import '../../../../core/models/geo_point.dart';
import '../../domain/entities/flight_connection.dart';

class FlightConnectionModel {
  const FlightConnectionModel({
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

  factory FlightConnectionModel.fromJson(Map<String, dynamic> json) {
    final depCoords = json['departureCoordinates'] as Map<String, dynamic>;
    final destCoords = json['destinationCoordinates'] as Map<String, dynamic>;

    return FlightConnectionModel(
      departureCity: json['departureCity'] as String,
      destinationCity: json['destinationCity'] as String,
      price: (json['price'] as num).toDouble(),
      departureCoordinates: GeoPoint(
        latitude: (depCoords['latitude'] as num).toDouble(),
        longitude: (depCoords['longitude'] as num).toDouble(),
      ),
      destinationCoordinates: GeoPoint(
        latitude: (destCoords['latitude'] as num).toDouble(),
        longitude: (destCoords['longitude'] as num).toDouble(),
      ),
    );
  }

  FlightConnection toEntity() {
    return FlightConnection(
      departureCity: departureCity,
      destinationCity: destinationCity,
      price: price,
      departureCoordinates: departureCoordinates,
      destinationCoordinates: destinationCoordinates,
    );
  }
}
