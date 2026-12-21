
import 'package:dio/dio.dart';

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

    return Map<String, dynamic>.from(response.data);
  }

  Future<Map<String, dynamic>> updateContact(
    int id,
    Map<String, dynamic> contact,
  ) async {
    final response = await dio.put(
      '/users/$id',
      data: contact,
    );

    return Map<String, dynamic>.from(response.data);
  }

  Future<void> deleteContact(int id) async {
    await dio.delete('/users/$id');
  }
}
