import 'dart:convert';
import 'package:http/http.dart' as http;
import 'dart:io';
import 'dart:async';

class ApiService {
  static const int timeoutSeconds = 15;

  Future<dynamic> get(String url) async {
    try {
      final response = await http.get(Uri.parse(url)).timeout(const Duration(seconds: timeoutSeconds));
      return _processResponse(response);
    } on SocketException {
      throw Exception('No internet connection. Please check your network.');
    } on TimeoutException {
      throw Exception('Server connection timed out. Is your Node.js server running?');
    } catch (e) {
      throw Exception('An error occurred: $e');
    }
  }

  Future<dynamic> post(String url, Map<String, dynamic> body) async {
    try {
      final response = await http.post(
        Uri.parse(url),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(body),
      ).timeout(const Duration(seconds: timeoutSeconds));
      return _processResponse(response);
    } on SocketException {
      throw Exception('No internet connection. Please check your network.');
    } on TimeoutException {
      throw Exception('Server connection timed out. Is your Node.js server running?');
    } catch (e) {
      throw Exception('An error occurred: $e');
    }
  }

  Future<dynamic> put(String url, Map<String, dynamic> body) async {
    try {
      final response = await http.put(
        Uri.parse(url),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(body),
      ).timeout(const Duration(seconds: timeoutSeconds));
      return _processResponse(response);
    } on SocketException {
      throw Exception('No internet connection. Please check your network.');
    } on TimeoutException {
      throw Exception('Server connection timed out. Is your Node.js server running?');
    } catch (e) {
      throw Exception('An error occurred: $e');
    }
  }

  dynamic _processResponse(http.Response response) {
    switch (response.statusCode) {
      case 200:
      case 201:
        return jsonDecode(response.body);
      case 400:
        final error = jsonDecode(response.body)['error'] ?? 'Bad Request';
        throw Exception(error);
      case 401:
        throw Exception('Unauthorized. Please login again.');
      case 404:
        throw Exception('Resource not found on server.');
      case 500:
        throw Exception('Server error. Please try again later.');
      default:
        throw Exception('Unexpected error (Code: ${response.statusCode})');
    }
  }
}
