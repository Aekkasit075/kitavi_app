import 'dart:convert';
import 'dart:io';

import '../models/recipe.dart';

/// หาลิงก์รูปอาหารจริงของแต่ละเมนู
/// 1) ดึงรูปนำของบทความ Wikipedia ตาม [Recipe.wikiTitles] (รูปจริงบน upload.wikimedia.org)
/// 2) ถ้าไม่มี/โหลดไม่ได้ ใช้ [Recipe.imageUrl]
/// ผลลัพธ์ถูกจำไว้ในหน่วยความจำ (ไม่เรียก API ซ้ำ) และตัวรูปแคชลงเครื่องโดย cached_network_image
class RecipePhotoService {
  RecipePhotoService._();

  static final Map<String, Future<String?>> _wikiCache = {};

  /// รายการลิงก์ที่จะลองตามลำดับ
  static Future<List<String>> urlsFor(Recipe recipe) async {
    final urls = <String>[];
    if (recipe.wikiTitles.isNotEmpty) {
      final wiki = await _wikiCache.putIfAbsent(recipe.id, () => _resolve(recipe.wikiTitles));
      if (wiki != null) urls.add(wiki);
    }
    urls.add(recipe.imageUrl);
    return urls;
  }

  static Future<String?> _resolve(List<String> titles) async {
    for (final title in titles) {
      final url = await _summaryImage(title);
      if (url != null) return url;
    }
    return null;
  }

  static Future<String?> _summaryImage(String title) async {
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 6);
    try {
      final uri = Uri.parse(
        'https://en.wikipedia.org/api/rest_v1/page/summary/${Uri.encodeComponent(title)}',
      );
      final request = await client.getUrl(uri);
      request.headers.set(HttpHeaders.userAgentHeader, 'KitaviApp/1.0 (student project)');
      request.headers.set(HttpHeaders.acceptHeader, 'application/json');
      final response = await request.close().timeout(const Duration(seconds: 8));
      if (response.statusCode != 200) {
        await response.drain<void>();
        return null;
      }
      final body = await response.transform(utf8.decoder).join();
      final data = jsonDecode(body);
      if (data is! Map) return null;

      final thumb = data['thumbnail'];
      final original = data['originalimage'];
      if (thumb is! Map || thumb['source'] is! String) return null;
      var url = thumb['source'] as String;

      // ขอขนาด 500px ถ้ารูปต้นฉบับกว้างพอ (ไม่งั้นใช้ขนาดที่ API ให้มา)
      final originalWidth = original is Map ? original['width'] : null;
      if (originalWidth is int && originalWidth >= 500) {
        url = url.replaceFirst(RegExp(r'/\d+px-'), '/500px-');
      }
      return url;
    } catch (_) {
      return null;
    } finally {
      client.close(force: true);
    }
  }
}
