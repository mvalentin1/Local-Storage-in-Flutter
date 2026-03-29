import 'dart:ui';

import '../models/post.dart';
import '../database/database_helper.dart';

class PostProvider {
  final DatabaseHelper _dbHelper = DatabaseHelper();
  List<Post> _posts = [];
  bool _isLoading = false;
  String _searchQuery = '';
  
  VoidCallback? _notifyCallback;

  List<Post> get posts => _posts;
  bool get isLoading => _isLoading;

  void setNotifyListener(VoidCallback callback) {
    _notifyCallback = callback;
  }

  void _notify() {
    _notifyCallback?.call();
  }

  Future<void> loadPosts() async {
    _isLoading = true;
    _notify();
    
    try {
      print('📊 Loading posts from database...');
      if (_searchQuery.isEmpty) {
        _posts = await _dbHelper.getAllPosts();
      } else {
        _posts = await _dbHelper.searchPosts(_searchQuery);
      }
      print('✅ Loaded ${_posts.length} posts');
      for (var post in _posts) {
        print('   - ${post.title} (${post.author})');
      }
    } catch (e) {
      print('❌ Error loading posts: $e');
    } finally {
      _isLoading = false;
      _notify();
    }
  }

  Future<bool> addPost(Post post) async {
    print('🔵 addPost called with: ${post.title}');
    _isLoading = true;
    _notify();
    
    try {
      print('📝 Inserting post into database...');
      int id = await _dbHelper.insertPost(post);
      print('📝 Insert result ID: $id');
      
      if (id > 0) {
        print('✅ Post inserted successfully with ID: $id');
        await loadPosts(); // Refresh the list
        return true;
      } else {
        print('❌ Insert failed - returned ID: $id');
        return false;
      }
    } catch (e) {
      print('❌ Error adding post: $e');
      print('❌ Stack trace: ${StackTrace.current}');
      return false;
    } finally {
      _isLoading = false;
      _notify();
    }
  }

  Future<bool> updatePost(Post post) async {
    _isLoading = true;
    _notify();
    
    try {
      int rowsAffected = await _dbHelper.updatePost(post);
      if (rowsAffected > 0) {
        await loadPosts();
        return true;
      }
      return false;
    } catch (e) {
      print('Error updating post: $e');
      return false;
    } finally {
      _isLoading = false;
      _notify();
    }
  }

  Future<bool> deletePost(int id) async {
    _isLoading = true;
    _notify();
    
    try {
      int rowsAffected = await _dbHelper.deletePost(id);
      if (rowsAffected > 0) {
        await loadPosts();
        return true;
      }
      return false;
    } catch (e) {
      print('Error deleting post: $e');
      return false;
    } finally {
      _isLoading = false;
      _notify();
    }
  }

  void searchPosts(String query) {
    _searchQuery = query;
    loadPosts();
  }

  void clearSearch() {
    _searchQuery = '';
    loadPosts();
  }
}