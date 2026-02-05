import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/article.dart';

class NewsService {
  static const String apiKey = 'your APi';
  static const String baseUrl = 'https://newsapi.org/v2/top-headlines';

  Future<NewsResponse> fetchArticles({int page = 1, bool forceRefresh = false}) async {
    final prefs = await SharedPreferences.getInstance();
    final cacheKey = 'cached_articles_page_$page';
    final cachedData = prefs.getString(cacheKey);
    final cacheTime = prefs.getInt('${cacheKey}_time') ?? 0;
    final now = DateTime.now().millisecondsSinceEpoch;

    // Cache check
    if (!forceRefresh && cachedData != null && (now - cacheTime) < 30 * 60 * 1000) {
      try {
        return NewsResponse.fromJson(jsonDecode(cachedData));
      } catch (e) {
        // Ignore corrupted cache
      }
    }

    // API Call
    final url = Uri.parse(
        '$baseUrl?country=us&category=technology&page=$page&pageSize=20&apiKey=$apiKey');

    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final newsResponse = NewsResponse.fromJson(data);

        // Save to cache
        await prefs.setString(cacheKey, response.body);
        await prefs.setInt('${cacheKey}_time', now);

        return newsResponse;
      } else {
        if (cachedData != null) {
          return NewsResponse.fromJson(jsonDecode(cachedData));
        }
        throw Exception('API Error: ${response.statusCode}');
      }
    } catch (e) {
      if (cachedData != null) {
        return NewsResponse.fromJson(jsonDecode(cachedData));
      }
      rethrow;
    }
  }
}