import 'dart:convert';
import 'package:flutter/foundation.dart' hide Category;
import 'package:http/http.dart' as http;
import '../config/constants.dart';
import '../models/post_model.dart';
import '../models/category_model.dart';

class WordPressService {
  Future<List<Post>> fetchPosts({int page = 1, int? categoryId}) async {
    String url = '${AppConstants.postsEndpoint}?_embed&page=$page';
    if (categoryId != null) {
      url += '&categories=$categoryId';
    }

    try {
      debugPrint('Fetching: $url');
      final response = await http.get(
        Uri.parse(url),
        headers: {
          'User-Agent': 'Mozilla/5.0 (Linux; Android 10; K) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/114.0.0.0 Mobile Safari/537.36',
        },
      );
      debugPrint('Response Status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((json) => Post.fromJson(json)).toList();
      } else {
        debugPrint('Response Body: ${response.body}');
        throw Exception('Failed to load posts: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('Exception in fetchPosts: $e');
      throw Exception('Error fetching posts: $e');
    }
  }

  Future<List<Category>> fetchCategories() async {
    try {
      debugPrint('Fetching Categories: ${AppConstants.categoriesEndpoint}');
      final response = await http.get(
        Uri.parse(AppConstants.categoriesEndpoint),
        headers: {
          'User-Agent': 'curl/7.64.1',
          'Accept': '*/*',
        },
      );
      debugPrint('Cat Status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((json) => Category.fromJson(json)).toList();
      } else {
         debugPrint('Cat Body: ${response.body}');
        throw Exception('Failed to load categories: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching categories: $e');
    }
  }

  Future<Post> fetchPostBySlug(String slug) async {
     String url = '${AppConstants.postsEndpoint}?_embed&slug=$slug';
     try {
      final response = await http.get(
        Uri.parse(url),
        headers: {
          'User-Agent': 'curl/7.64.1',
          'Accept': '*/*',
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        if(data.isNotEmpty){
             return Post.fromJson(data[0]);
        }
        throw Exception('Post not found');
      } else {
        throw Exception('Failed to load post');
      }
    } catch (e) {
      throw Exception('Error fetching post: $e');
    }
  }
  Future<Post> fetchPostById(int id) async {
    String url = '${AppConstants.postsEndpoint}/$id?_embed';
    try {
      final response = await http.get(
        Uri.parse(url),
        headers: {
          'User-Agent': 'curl/7.64.1',
          'Accept': '*/*',
        },
      );

      if (response.statusCode == 200) {
        return Post.fromJson(json.decode(response.body));
      } else {
        throw Exception('Failed to load post by ID: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching post by ID: $e');
    }
  }
}
