import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/article.dart';

class ApiService {
  static const String apiUrl = 'https://api.rss2json.com/v1/api.json?rss_url=https://vnexpress.net/rss/tin-moi-nhat.rss';

  static Future<List<Article>> fetchArticles() async {
    try {
      final response = await http.get(Uri.parse(apiUrl));

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        final List items = data['items'];

        return items.asMap().entries.map((entry) {
          int index = entry.key;
          var item = entry.value;

          String cleanBody = item['description'].toString()
              .replaceAll(RegExp(r'<[^>]*>|&nbsp;'), '')
              .trim();

          String rawImg = item['thumbnail'] ?? '';
          String finalImageUrl = rawImg.isNotEmpty 
              ? 'https://wsrv.nl/?url=${Uri.encodeComponent(rawImg)}&output=jpg' 
              : 'https://picsum.photos/id/${index + 10}/800/400';

          // PHÂN LOẠI THEO 4 NHÓM MỚI PHÙ HỢP VỚI API THẬT
          String title = item['title'].toString().toLowerCase();
          List tags = item['categories'] ?? [];
          String category = _mapToNewCategories(title, tags, index);

          return Article(
            id: index,
            title: item['title'] ?? 'Tin tức mới',
            body: cleanBody,
            category: category,
            isHot: index < 3,
            imageUrl: finalImageUrl,
          );
        }).toList();
      } else {
        throw Exception('Lỗi kết nối API');
      }
    } catch (e) {
      throw Exception('Lỗi: $e');
    }
  }

  static String _mapToNewCategories(String title, List tags, int index) {
    String content = (title + ' ' + tags.join(' ')).toLowerCase();
    
    // 1. Kinh doanh
    if (content.contains('kinh doanh') || content.contains('tài chính') || content.contains('vàng') || content.contains('bất động sản') || content.contains('giá')) {
      return 'Kinh doanh';
    }
    // 2. Pháp luật (Tin rất nhiều trong RSS)
    if (content.contains('pháp luật') || content.contains('thời sự') || content.contains('công an') || content.contains('xét xử') || content.contains('vụ án')) {
      return 'Pháp luật';
    }
    // 3. Giải trí
    if (content.contains('giải trí') || content.contains('phim') || content.contains('ca sĩ') || content.contains('showbiz') || content.contains('thời trang')) {
      return 'Giải trí';
    }
    // 4. Thế giới
    if (content.contains('thế giới') || content.contains('quốc tế') || content.contains('mỹ') || content.contains('nga') || content.contains('israel')) {
      return 'Thế giới';
    }
    
    // Chia đều để mục nào cũng có bài
    List<String> myCats = ['Thời sự', 'Kinh doanh', 'Giải trí', 'Thế giới'];
    return myCats[index % 4];
  }
}
