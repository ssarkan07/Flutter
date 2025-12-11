import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/object_model.dart';

class ApiService {
  // Replace with your FastAPI endpoint
  static const String baseUrl = 'https://api.restful-api.dev';

  Future<List<ObjectModel>> getObjects({int page = 1, int limit = 20}) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/objects?page=$page&limit=$limit'),
        headers: {'Content-Type': 'application/json'},
      ).timeout(Duration(seconds: 30));

      if (response.statusCode == 200) {
        final List<dynamic> jsonList = json.decode(response.body);
        return jsonList.map((json) => ObjectModel.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load objects: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  Future<ObjectModel> getObjectById(String id) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/objects/$id'),
        headers: {'Content-Type': 'application/json'},
      ).timeout(Duration(seconds: 30));

      if (response.statusCode == 200) {
        return ObjectModel.fromJson(json.decode(response.body));
      } else {
        throw Exception('Failed to load object: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  Future<ObjectModel> createObject(ObjectModel object) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/objects'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(object.toJson()),
      ).timeout(Duration(seconds: 30));

      if (response.statusCode == 200 || response.statusCode == 201) {
        return ObjectModel.fromJson(json.decode(response.body));
      } else {
        throw Exception('Failed to create object: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  Future<ObjectModel> updateObject(String id, ObjectModel object) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/objects/$id'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(object.toJson()),
      ).timeout(Duration(seconds: 30));

      if (response.statusCode == 200) {
        return ObjectModel.fromJson(json.decode(response.body));
      } else {
        throw Exception('Failed to update object: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  Future<void> deleteObject(String id) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/objects/$id'),
        headers: {'Content-Type': 'application/json'},
      ).timeout(Duration(seconds: 30));

      if (response.statusCode != 200 && response.statusCode != 204) {
        throw Exception('Failed to delete object: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }
}