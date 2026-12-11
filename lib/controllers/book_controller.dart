
import 'dart:async';

import 'package:get/get.dart';

import '../models/book.dart';
import '../services/book_service.dart';
import 'auth_controller.dart';

class BookController extends GetxController {
  final BookService service = BookService();

  late final AuthController authController;

  final books = <Book>[].obs;
  final isLoading = false.obs;
  final isLoadingMore = false.obs;
  final errorMessage = ''.obs;
  final searchController = ''.obs;

  int currentPage = 1;
  bool hasNextPage = true;

  Timer? debounceTimer;
  int requestNumber = 0;

  String get token => authController.accessToken.value;

  @override
  void onInit() {
    super.onInit();
    authController = Get.find<AuthController>();
    loadBooks(refresh: true);
  }

  Future<void> loadBooks({bool refresh = false}) async {
    if (token.isEmpty) {
      errorMessage.value = 'Please log in again.';
      return;
    }

    if (isLoading.value || isLoadingMore.value) return;

    if (refresh) {
      currentPage = 1;
      hasNextPage = true;
    }

    isLoading.value = refresh || books.isEmpty;
    isLoadingMore.value = !isLoading.value;
    errorMessage.value = '';

    final requestId = ++requestNumber;
    final page = refresh ? 1 : currentPage + 1;

    try {
      final data = await service.getBooks(
        token: token,
        page: page,
        search: searchController.value,
      );

      if (requestId != requestNumber) return;

      final newBooks = (data['books'] as List)
          .map((item) => Book.fromJson(item))
          .toList();

      if (refresh) {
        books.assignAll(newBooks);
      } else {
        books.addAll(newBooks);
      }

      currentPage = page;
      hasNextPage = data['pagination']['hasNextPage'] ?? false;
    } catch (e) {
      if (requestId == requestNumber) {
        errorMessage.value = e.toString();
      }
    } finally {
      if (requestId == requestNumber) {
        isLoading.value = false;
        isLoadingMore.value = false;
      }
    }
  }

  void searchBooks(String value) {
    searchController.value = value;
    debounceTimer?.cancel();

    debounceTimer = Timer(
      const Duration(milliseconds: 500),
      () {
        requestNumber++;
        books.clear();
        currentPage = 1;
        hasNextPage = true;
        loadBooks(refresh: true);
      },
    );
  }

  void loadNextPage() {
    if (!hasNextPage || isLoading.value || isLoadingMore.value) return;
    loadBooks();
  }

  Future<void> toggleFavorite(Book book) async {
    final oldValue = book.isFavorite;

    book.isFavorite = !oldValue;
    books.refresh();

    try {
      await service.toggleFavorite(
        token: token,
        bookId: book.id,
        isFavorite: oldValue,
      );
    } catch (e) {
      book.isFavorite = oldValue;
      books.refresh();

      Get.snackbar('Error', e.toString());
    }
  }

  @override
  void onClose() {
    debounceTimer?.cancel();
    super.onClose();
  }
}
