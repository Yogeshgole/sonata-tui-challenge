import '../../domain/entities/city.dart';

class CityModel extends City {
  const CityModel({required super.name, required super.imageUrl});

  factory CityModel.fromJson(Map<String, dynamic> json, String baseUrl) {
    final name = json['name'];
    final image = json['imageUrl'];
    if (name is! String || image is! String) {
      throw const FormatException('Invalid city record: name and imageUrl are required.');
    }
    final resolved = image.startsWith('http')
        ? image
        : '$baseUrl${image.startsWith('/') ? '' : '/'}$image';
    return CityModel(name: name, imageUrl: resolved);
  }
}
