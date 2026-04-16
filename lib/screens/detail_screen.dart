import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/article.dart';
import '../providers/article_provider.dart';
import 'edit_screen.dart';

class DetailScreen extends StatelessWidget {
  final Article article;

  const DetailScreen({super.key, required this.article});

  @override
  Widget build(BuildContext context) {
    var provider = Provider.of<ArticleProvider>(context);
    
    // Tìm bài viết mới nhất từ provider (để cập nhật giao diện khi vừa sửa xong)
    final currentArticle = provider.articles.firstWhere(
      (e) => e.id == article.id,
      orElse: () => article,
    );
    
    bool isFav = provider.isFavorite(currentArticle);
    String imageUrl = 'https://picsum.photos/800/400?random=${currentArticle.id}';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Chi tiết bài viết'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => EditScreen(article: currentArticle),
                ),
              );
            },
            tooltip: 'Sửa bài viết',
          ),
          IconButton(
            icon: Icon(
              isFav ? Icons.favorite : Icons.favorite_border,
              color: isFav ? Colors.red : Colors.white,
            ),
            onPressed: () => provider.toggleFavorite(currentArticle),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Ảnh bìa
            Image.network(
              imageUrl,
              width: double.infinity,
              height: 250,
              fit: BoxFit.cover,
            ),
            
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Tiêu đề
                  Text(
                    currentArticle.title,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      height: 1.3,
                    ),
                  ),
                  
                  const SizedBox(height: 12),
                  
                  // Ngày tháng & Tác giả giả định
                  Row(
                    children: [
                      const Icon(Icons.access_time, size: 16, color: Colors.grey),
                      const SizedBox(width: 4),
                      const Text(
                        '12/04/2024',
                        style: TextStyle(color: Colors.grey),
                      ),
                      const SizedBox(width: 20),
                      const Icon(Icons.person, size: 16, color: Colors.grey),
                      const SizedBox(width: 4),
                      const Text(
                        'Tác giả: Admin',
                        style: TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),
                  
                  const Divider(height: 40),
                  
                  // Nội dung
                  Text(
                    currentArticle.body,
                    style: const TextStyle(
                      fontSize: 16,
                      height: 1.6,
                      color: Colors.black87,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          provider.toggleFavorite(currentArticle);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(isFav ? 'Đã xóa khỏi yêu thích' : 'Đã thêm vào yêu thích'),
              duration: const Duration(seconds: 1),
            ),
          );
        },
        label: Text(isFav ? 'Bỏ yêu thích' : 'Yêu thích'),
        icon: Icon(isFav ? Icons.favorite : Icons.favorite_border),
        backgroundColor: Colors.blueAccent,
      ),
    );
  }
}
