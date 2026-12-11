
import 'package:get/get.dart';

import '../models/book.dart';
import '../services/favorite_service.dart';
import 'auth_controller.dart';
import 'book_controller.dart';

class SavedController extends GetxController {
  final FavoriteService service = FavoriteService();

  late final AuthController authController;

  final savedBooks = <Book>[].obs;
  final isLoading = false.obs;
  final errorMessage = ''.obs;

  String get token => authController.accessToken.value;

  @override
  void onInit() {
    super.onInit();
    authController = Get.find<AuthController>();
    loadSavedBooks();
  }

  Future<void> loadSavedBooks() async {
    if (token.isEmpty) {
      errorMessage.value = 'Please log in again.';
      return;
    }

    isLoading.value = true;
    errorMessage.value = '';

    try {
      final result = await service.getFavorites(token);
      savedBooks.assignAll(result);
    } catch (e) {
      errorMessage.value = e.toString();
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> removeBook(Book book) async {
    try {
      await service.removeFavorite(
        token: token,
        bookId: book.id,
      );

      savedBooks.removeWhere((item) => item.id == book.id);

      if (Get.isRegistered<BookController>()) {
        final homeController = Get.find<BookController>();

        for (final homeBook in homeController.books) {
          if (homeBook.id == book.id) {
            homeBook.isFavorite = false;
          }
        }

        homeController.books.refresh();
      }

      Get.snackbar('Removed', 'Book removed from saved books.');
    } catch (e) {
      Get.snackbar('Error', e.toString());
    }
  }
}
