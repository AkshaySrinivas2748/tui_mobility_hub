import '../../../../core/error/failure.dart';
import '../../../../core/models/geo_point.dart';
import '../../../../core/utils/either.dart';
import '../../domain/entities/flight_connection.dart';
import '../../domain/repositories/connections_repository.dart';

class MockConnectionsRepository implements ConnectionsRepository {
  @override
  Future<Either<Failure, List<FlightConnection>>> getConnections() async {
    return const Right([
      FlightConnection(
        departureCity: 'Berlin',
        destinationCity: 'Munich',
        price: 95.0,
        departureCoordinates: GeoPoint(latitude: 52.5200, longitude: 13.4050),
        destinationCoordinates: GeoPoint(latitude: 48.1351, longitude: 11.5820),
      ),
      FlightConnection(
        departureCity: 'Munich',
        destinationCity: 'Barcelona',
        price: 90.0,
        departureCoordinates: GeoPoint(latitude: 48.1351, longitude: 11.5820),
        destinationCoordinates: GeoPoint(latitude: 41.3874, longitude: 2.1686),
      ),
      FlightConnection(
        departureCity: 'Berlin',
        destinationCity: 'Barcelona',
        price: 240.0,
        departureCoordinates: GeoPoint(latitude: 52.5200, longitude: 13.4050),
        destinationCoordinates: GeoPoint(latitude: 41.3874, longitude: 2.1686),
      ),
      FlightConnection(
        departureCity: 'Berlin',
        destinationCity: 'Paris',
        price: 110.0,
        departureCoordinates: GeoPoint(latitude: 52.5200, longitude: 13.4050),
        destinationCoordinates: GeoPoint(latitude: 48.8566, longitude: 2.3522),
      ),
      FlightConnection(
        departureCity: 'Paris',
        destinationCity: 'Rome',
        price: 105.0,
        departureCoordinates: GeoPoint(latitude: 48.8566, longitude: 2.3522),
        destinationCoordinates: GeoPoint(latitude: 41.9028, longitude: 12.4964),
      ),
      FlightConnection(
        departureCity: 'Rome',
        destinationCity: 'Barcelona',
        price: 85.0,
        departureCoordinates: GeoPoint(latitude: 41.9028, longitude: 12.4964),
        destinationCoordinates: GeoPoint(latitude: 41.3874, longitude: 2.1686),
      ),
    ]);
  }
}
