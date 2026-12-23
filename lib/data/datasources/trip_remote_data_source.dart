import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../core/config/app_config.dart';
import '../models/city_model.dart';
import '../models/connection_model.dart';

class TripRemoteDataSource {
  TripRemoteDataSource({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;
  final String _baseUrl = AppConfig.apiBaseUrl;

  Future<List<ConnectionModel>> fetchConnections() async {
    final response = await _client
        .get(Uri.parse('$_baseUrl/connections'))
        .timeout(const Duration(seconds: 20));
    if (response.statusCode != 200) {
      throw Exception('Connections API failed (${response.statusCode}).');
    }
    final decoded = jsonDecode(response.body);
    if (decoded is! Map<String, dynamic> || decoded['connections'] is! List) {
      throw const FormatException('Unexpected /connections response.');
    }
    return (decoded['connections'] as List)
        .map((item) => ConnectionModel.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<List<CityModel>> fetchCities() async {
    final response = await _client
        .get(Uri.parse('$_baseUrl/cities'))
        .timeout(const Duration(seconds: 20));
    if (response.statusCode != 200) {
      throw Exception('Cities API failed (${response.statusCode}).');
    }
    final decoded = jsonDecode(response.body);
    if (decoded is! Map<String, dynamic> || decoded['cities'] is! List) {
      throw const FormatException('Unexpected /cities response.');
    }
    return (decoded['cities'] as List)
        .map((item) => CityModel.fromJson(item as Map<String, dynamic>, _baseUrl))
        .toList();
  }

  void close() => _client.close();
}
