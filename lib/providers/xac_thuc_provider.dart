import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/mo_hinh.dart';
import '../services/api_service.dart';

class XacThucProvider extends ChangeNotifier {
  bool _daDangNhap = false;
  NguoiDung? _nguoiDungHienTai;
  bool _isLoading = false;

  bool get daDangNhap => _daDangNhap;
  NguoiDung? get nguoiDungHienTai => _nguoiDungHienTai;
  bool get isLoading => _isLoading;

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    notifyListeners();

    try {
      final result = await ApiService().login(email, password);
      
      if (result['success'] == true && result['user'] != null) {
        _daDangNhap = true;
        _nguoiDungHienTai = result['user'];
        _isLoading = false;
        notifyListeners();
        return true;
      }
    } catch (e) {
      debugPrint('Lỗi kết nối Supabase: $e');
    }

    _daDangNhap = false;
    _isLoading = false;
    notifyListeners();
    return _daDangNhap;
  }

  // Trả về null nếu thành công, hoặc chuỗi báo lỗi nếu thất bại
  Future<String?> register(String email, String password, String name) async {
    _isLoading = true;
    notifyListeners();

    try {
      final result = await ApiService().register(email, password, name);
      if (result['success'] == true) {
        // Sau khi đăng ký thành công, thử thực hiện đăng nhập để lấy Session & UserData
        final loginOk = await login(email, password);
        if (loginOk) {
          _isLoading = false;
          notifyListeners();
          return null; // Thành công hoàn toàn
        } else {
          _isLoading = false;
          notifyListeners();
          return 'Đăng ký thành công, nhưng không thể tự động đăng nhập. Tính năng xác nhận Email có thể đang bật.';
        }
      } else {
        _daDangNhap = false;
        _isLoading = false;
        notifyListeners();
        return result['message']; // Trả về lỗi chi tiết từ ApiService
      }
    } catch (e) {
      _daDangNhap = false;
      _isLoading = false;
      notifyListeners();
      return 'Lỗi kết nối Supabase lúc đăng ký: $e';
    }
  }

  void logout() async {
    try {
      await Supabase.instance.client.auth.signOut();
    } catch (e) {
      debugPrint('Sign out error: $e');
    }
    _daDangNhap = false;
    _nguoiDungHienTai = null;
    notifyListeners();
  }

  Future<bool> capNhatThongTin(String name, String bio, {String? avatarUrl}) async {
    final success = await ApiService().updateUserInfo(name, bio, avatarUrl: avatarUrl);
    if (success) {
      // Cập nhật lại model trong Provider
      _nguoiDungHienTai = _nguoiDungHienTai?.copyWith(name: name, bio: bio, avatarUrl: avatarUrl);
      notifyListeners();
    }
    return success;
  }
}
