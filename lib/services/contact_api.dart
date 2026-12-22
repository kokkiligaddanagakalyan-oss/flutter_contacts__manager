
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

class ContactApi {
  final Dio dio = Dio(
    BaseOptions(
      baseUrl: 'https://dummyjson.com',
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
    ),
  );

  Future<List<dynamic>> fetchContacts({
    int limit = 20,
    int skip = 0,
  }) async {
    final response = await dio.get(
      '/users',
      queryParameters: {
        'limit': limit,
        'skip': skip,
      },
    );

    return response.data['users'] as List<dynamic>;
  }

  Future<List<dynamic>> searchContacts(String query) async {
    final response = await dio.get(
      '/users/search',
      queryParameters: {'q': query},
    );

    return response.data['users'] as List<dynamic>;
  }

  Future<Map<String, dynamic>> createContact(
    Map<String, dynamic> contact,
  ) async {
    final response = await dio.post(
      '/users/add',
      data: contact,
    );

    debugPrint('CREATE API STATUS: ${response.statusCode}');
    debugPrint('CREATE API RESPONSE: ${response.data}');

    return Map<String, dynamic>.from(response.data);
  }

  Future<Map<String, dynamic>> updateContact(
    int id,
    Map<String, dynamic> contact,
  ) async {
    try {
      final response = await dio.put(
        '/users/$id',
        data: contact,
      );

      debugPrint('UPDATE API STATUS: ${response.statusCode}');
      debugPrint('UPDATE API RESPONSE: ${response.data}');

      return Map<String, dynamic>.from(response.data);
    } on DioException catch (e) {
      debugPrint('UPDATE API ERROR: ${e.message}');
      debugPrint('UPDATE API STATUS: ${e.response?.statusCode}');
      debugPrint('UPDATE API RESPONSE: ${e.response?.data}');
      rethrow;
    }
  }

  Future<void> deleteContact(int id) async {
    final response = await dio.delete('/users/$id');

    debugPrint('DELETE API STATUS: ${response.statusCode}');
  }
}
