import 'package:flutter/material.dart';
import '../models/article.dart';
import '../services/api_service.dart';

class ArticleProvider extends ChangeNotifier {
  List<Article> articles = [];
  List<Article> favorites = [];
  bool isLoading = false;

  Future<void> fetchArticles() async {
    try {
      isLoading = true;
      notifyListeners();

      articles = await ApiService.fetchArticles();

      isLoading = false;
      notifyListeners();
    } catch (e) {
      isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  // Cập nhật bài viết trong danh sách
  void updateArticle(int id, String newTitle, String newBody) {
    // Cập nhật trong danh sách chính
    final index = articles.indexWhere((element) => element.id == id);
    if (index != -1) {
      articles[index] = Article(
        id: id,
        title: newTitle,
        body: newBody,
      );
    }

    // Cập nhật trong danh sách yêu thích (nếu có)
    final favIndex = favorites.indexWhere((element) => element.id == id);
    if (favIndex != -1) {
      favorites[favIndex] = Article(
        id: id,
        title: newTitle,
        body: newBody,
      );
    }
    
    notifyListeners();
  }

  void toggleFavorite(Article article) {
    // So sánh theo ID để chính xác hơn khi bài viết bị sửa
    final index = favorites.indexWhere((e) => e.id == article.id);
    if (index != -1) {
      favorites.removeAt(index);
    } else {
      favorites.add(article);
    }
    notifyListeners();
  }

  bool isFavorite(Article article) {
    return favorites.any((e) => e.id == article.id);
  }
}
