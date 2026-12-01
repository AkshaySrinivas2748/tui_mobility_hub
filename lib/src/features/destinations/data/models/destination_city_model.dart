import '../../domain/entities/destination_city.dart';

class DestinationCityModel {
  const DestinationCityModel({required this.name, required this.imageUrl});

  final String name;
  final String imageUrl;

  factory DestinationCityModel.fromJson(Map<String, dynamic> json) {
    return DestinationCityModel(
      name: json['name'] as String,
      imageUrl: (json['imageUrl'] ?? json['image_url']) as String,
    );
  }

  DestinationCity toEntity() {
    return DestinationCity(name: name, imageUrl: imageUrl);
  }
}
