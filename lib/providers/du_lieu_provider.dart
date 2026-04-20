import 'dart:async';
import 'package:flutter/material.dart';
import '../models/mo_hinh.dart';
import '../services/api_service.dart';

class DuLieuProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService();
  
  List<BaiViet> _danhSachBaiViet = [];
  bool _dangTaiBaiViet = false;
  
  List<ChuyenMuc> _danhSachChuyenMuc = [];
  bool _dangTaiChuyenMuc = false;

  List<BaiViet> get danhSachBaiViet => _danhSachBaiViet;
  bool get dangTaiBaiViet => _dangTaiBaiViet;

  List<ChuyenMuc> get danhSachChuyenMuc => _danhSachChuyenMuc;
  bool get dangTaiChuyenMuc => _dangTaiChuyenMuc;

  // Mô phỏng realtime stream: Số người online
  Stream<int> luongNguoiDungTrucTuyen() async* {
    int users = 120;
    while (true) {
      await Future.delayed(const Duration(seconds: 3));
      users += (DateTime.now().millisecond % 16) - 5;
      if (users < 50) users = 50; 
      yield users;
    }
  }

  // Sử dụng ApiService để tải dữ liệu (Đúng tinh thần Week 3: Backend Design)
  Future<void> taiDanhSachBaiViet() async {
    if (_dangTaiBaiViet) return;
    
    _dangTaiBaiViet = true;
    notifyListeners();

    try {
      // Gọi API thực tế (thông qua Service)
      _danhSachBaiViet = await _apiService.getPosts();
    } catch (e) {
      debugPrint("Lỗi khi tải bài viết: $e");
    } finally {
      _dangTaiBaiViet = false;
      notifyListeners();
    }
  }

  Future<void> taiDanhSachChuyenMuc() async {
    if (_dangTaiChuyenMuc) return;
    
    _dangTaiChuyenMuc = true;
    notifyListeners();

    try {
      _danhSachChuyenMuc = await _apiService.getCategories();
    } catch (e) {
      debugPrint("Lỗi khi tải chuyên mục: $e");
    } finally {
      _dangTaiChuyenMuc = false;
      notifyListeners();
    }
  }

  // Thêm chức năng tạo bài qua API
  Future<bool> taoBaiVietMoi(String title, String content, String categoryId) async {
    final success = await _apiService.createPost({
      'title': title,
      'content': content,
      'category_id': categoryId,
    });
    
    if (success) {
      await taiDanhSachBaiViet(); // Refresh list
    }
    return success;
  }

  // Thêm bình luận qua API
  Future<bool> themBinhLuan(String postId, String content) async {
    return await _apiService.addComment(postId, content);
  }

  // Tìm kiếm bài viết qua API
  Future<List<BaiViet>> timKiemBaiViet(String keyword) async {
    return await _apiService.searchPosts(keyword);
  }
}
