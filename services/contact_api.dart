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
}