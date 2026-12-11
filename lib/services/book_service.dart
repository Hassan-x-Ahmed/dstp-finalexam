import 'dart:convert';
import 'package:http/http.dart' as http;

import '../constants/api_endpoints.dart';
import '../models/book.dart';

class BookService {
  Future<Map<String, dynamic>> getBooks({
    required String token,
    required int page,
    String search = '',
  }) async {
    final uri = Uri.parse('${ApiEndpoints.baseUrl}/books').replace(
      queryParameters: {
        'page': page.toString(),
        'limit': '10',
        if (search.isNotEmpty) 'search': search,
      },
    );

    final response = await http.get(
      uri,
      headers: {
        'Authorization': 'Bearer $token',
      },
    );

    final result = jsonDecode(response.body);

    if (response.statusCode != 200) {
      throw Exception(result['message'] ?? 'Unable to load books');
    }

    return result['data'];
  }

  Future<void> toggleFavorite({
    required String token,
    required int bookId,
    required bool isFavorite,
  }) async {
    final url = Uri.parse(
      '${ApiEndpoints.baseUrl}/favorites${isFavorite ? '/$bookId' : ''}',
    );

    final response = isFavorite
        ? await http.delete(
            url,
            headers: {'Authorization': 'Bearer $token'},
          )
        : await http.post(
            url,
            headers: {
              'Authorization': 'Bearer $token',
              'Content-Type': 'application/json',
            },
            body: jsonEncode({'bookId': bookId}),
          );

    final result = jsonDecode(response.body);

    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception(result['message'] ?? 'Unable to update saved book');
    }
  }
}