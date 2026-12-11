import 'dart:convert';
import 'package:http/http.dart' as http;

import '../constants/api_endpoints.dart';
import '../models/book.dart';

class FavoriteService {
  Future<List<Book>> getFavorites(String token) async {
    final response = await http.get(
      Uri.parse('${ApiEndpoints.baseUrl}/favorites'),
      headers: {
        'Authorization': 'Bearer $token',
      },
    );

    final result = jsonDecode(response.body);

    if (response.statusCode != 200) {
      throw Exception(result['message'] ?? 'Unable to load saved books');
    }

    final List books = result['data']['books'];

    return books.map((book) => Book.fromJson(book)).toList();
  }

  Future<void> removeFavorite({
    required String token,
    required int bookId,
  }) async {
    final response = await http.delete(
      Uri.parse('${ApiEndpoints.baseUrl}/favorites/$bookId'),
      headers: {
        'Authorization': 'Bearer $token',
      },
    );

    final result = jsonDecode(response.body);

    if (response.statusCode != 200) {
      throw Exception(result['message'] ?? 'Unable to remove book');
    }
  }
}