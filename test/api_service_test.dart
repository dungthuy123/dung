/// Unit Test cho các API/Function - Tuần 4
/// Kiểm thử logic của tầng Service (ApiService)
///
/// Vì ApiService phụ thuộc trực tiếp vào Supabase SDK,
/// ta kiểm thử logic xử lý dữ liệu bằng cách test các Model (fromJson)
/// và kiểm tra cấu trúc dữ liệu đúng kỳ vọng.

import 'package:flutter_test/flutter_test.dart';
import 'package:diendan/models/mo_hinh.dart';

void main() {
  // ============================================================
  // NHÓM 1: Kiểm thử Model NguoiDung (phục vụ API Đăng nhập/Đăng ký)
  // ============================================================
  group('API Đăng nhập - Kiểm thử Model NguoiDung', () {
    test('TC-01: Parse NguoiDung từ JSON hợp lệ', () {
      final json = {
        'id': 'user-001',
        'name': 'Nguyễn Văn A',
        'email': 'nguyenvana@gmail.com',
        'role': 'thanh_vien',
        'is_banned': false,
        'avatar_url': null,
        'bio': 'Tôi là lập trình viên',
        'join_date': '2026-01-15T10:00:00Z',
        'reputation': 100,
        'followers': 10,
        'following': 5,
      };

      final user = NguoiDung.fromJson(json);

      expect(user.id, 'user-001');
      expect(user.name, 'Nguyễn Văn A');
      expect(user.email, 'nguyenvana@gmail.com');
      expect(user.role, 'thanh_vien');
      expect(user.isBanned, false);
      expect(user.bio, 'Tôi là lập trình viên');
      expect(user.reputation, 100);
    });

    test('TC-02: Role badge hiển thị đúng cho Admin', () {
      final json = {
        'id': 'admin-001',
        'name': 'Admin',
        'email': 'admin@gmail.com',
        'role': 'quan_tri',
        'join_date': '2026-01-01T00:00:00Z',
      };

      final user = NguoiDung.fromJson(json);
      expect(user.roleBadge, 'Admin');
    });

    test('TC-03: Role badge rỗng cho thành viên thường', () {
      final json = {
        'id': 'user-002',
        'name': 'Thành viên',
        'email': 'user@gmail.com',
        'role': 'thanh_vien',
        'join_date': '2026-01-01T00:00:00Z',
      };

      final user = NguoiDung.fromJson(json);
      expect(user.roleBadge, '');
    });

    test('TC-04: Giá trị mặc định khi JSON thiếu trường', () {
      final json = {
        'id': 'user-003',
        'name': 'Tester',
        'email': 'test@gmail.com',
        'role': 'thanh_vien',
        'join_date': '2026-01-01T00:00:00Z',
        // Không có: is_banned, avatar_url, bio, reputation, followers, following
      };

      final user = NguoiDung.fromJson(json);
      expect(user.isBanned, false);
      expect(user.avatarUrl, null);
      expect(user.reputation, 0);
      expect(user.followers, 0);
      expect(user.following, 0);
    });
  });

  // ============================================================
  // NHÓM 2: Kiểm thử Model BaiViet (phục vụ API getPosts, getPostDetail)
  // ============================================================
  group('API Bài viết - Kiểm thử Model BaiViet', () {
    test('TC-05: Parse BaiViet từ JSON đầy đủ', () {
      final json = {
        'id': 'post-001',
        'title': 'Hướng dẫn Flutter cơ bản',
        'content': '<p>Nội dung bài viết...</p>',
        'tac_gia': {
          'id': 'user-001',
          'name': 'Tác giả',
          'email': 'tacgia@gmail.com',
          'role': 'thanh_vien',
          'join_date': '2026-01-01T00:00:00Z',
        },
        'chuyen_muc': {
          'id': 'cat-001',
          'name': 'Flutter',
          'color': '#6366F1',
          'so_bai_viet': 15,
        },
        'tags': [],
        'luot_xem': 250,
        'luot_binh_luan': 12,
        'ngay_tao': '2026-04-10T08:00:00Z',
        'da_ghim': true,
        'da_khoa': false,
        'da_giai_quyet': false,
        'upvotes': 20,
        'downvotes': 2,
      };

      final post = BaiViet.fromJson(json);

      expect(post.id, 'post-001');
      expect(post.title, 'Hướng dẫn Flutter cơ bản');
      expect(post.tacGia.name, 'Tác giả');
      expect(post.chuyenMuc?.name, 'Flutter');
      expect(post.luotXem, 250);
      expect(post.luotBinhLuan, 12);
      expect(post.daGhim, true);
      expect(post.score, 18); // 20 - 2
    });

    test('TC-06: BaiViet không có chuyên mục (null)', () {
      final json = {
        'id': 'post-002',
        'title': 'Bài viết tự do',
        'content': 'Nội dung...',
        'tac_gia': {
          'id': 'user-001',
          'name': 'Test',
          'email': 'test@gmail.com',
          'role': 'thanh_vien',
          'join_date': '2026-01-01T00:00:00Z',
        },
        'chuyen_muc': null,
        'ngay_tao': '2026-04-10T08:00:00Z',
      };

      final post = BaiViet.fromJson(json);
      expect(post.chuyenMuc, isNull);
      expect(post.luotXem, 0); // Giá trị mặc định
    });

    test('TC-07: Tính điểm score đúng (upvotes - downvotes)', () {
      final json = {
        'id': 'post-003',
        'title': 'Test score',
        'content': 'x',
        'tac_gia': {
          'id': 'u1',
          'name': 'A',
          'email': 'a@b.com',
          'role': 'thanh_vien',
          'join_date': '2026-01-01T00:00:00Z',
        },
        'ngay_tao': '2026-04-10T08:00:00Z',
        'upvotes': 50,
        'downvotes': 15,
      };
      final post = BaiViet.fromJson(json);
      expect(post.score, 35);
    });
  });

  // ============================================================
  // NHÓM 3: Kiểm thử Model ChuyenMuc (phục vụ API getCategories)
  // ============================================================
  group('API Chuyên mục - Kiểm thử Model ChuyenMuc', () {
    test('TC-08: Parse ChuyenMuc từ JSON', () {
      final json = {
        'id': 'cat-001',
        'name': 'Lập trình Web',
        'color': '#10B981',
        'so_bai_viet': 42,
      };

      final category = ChuyenMuc.fromJson(json);

      expect(category.id, 'cat-001');
      expect(category.name, 'Lập trình Web');
      expect(category.color, '#10B981');
      expect(category.soBaiViet, 42);
    });

    test('TC-09: ChuyenMuc mặc định soBaiViet = 0 khi thiếu', () {
      final json = {
        'id': 'cat-002',
        'name': 'Mobile',
        'color': '#F59E0B',
      };

      final category = ChuyenMuc.fromJson(json);
      expect(category.soBaiViet, 0);
    });
  });

  // ============================================================
  // NHÓM 4: Kiểm thử Model BinhLuan (phục vụ API getComments, addComment)
  // ============================================================
  group('API Bình luận - Kiểm thử Model BinhLuan', () {
    test('TC-10: Parse BinhLuan từ JSON hợp lệ', () {
      final json = {
        'id': 'cmt-001',
        'content': 'Bài viết rất hay!',
        'tac_gia': {
          'id': 'user-001',
          'name': 'Người bình luận',
          'email': 'nguoi@gmail.com',
          'role': 'thanh_vien',
          'join_date': '2026-01-01T00:00:00Z',
        },
        'ngay_tao': '2026-04-11T14:30:00Z',
        'parent_id': null,
        'upvotes': 5,
        'downvotes': 0,
      };

      final comment = BinhLuan.fromJson(json);

      expect(comment.id, 'cmt-001');
      expect(comment.content, 'Bài viết rất hay!');
      expect(comment.tacGia.name, 'Người bình luận');
      expect(comment.parentId, isNull);
      expect(comment.upvotes, 5);
    });

    test('TC-11: BinhLuan có parentId (reply)', () {
      final json = {
        'id': 'cmt-002',
        'content': 'Cảm ơn bạn!',
        'tac_gia': {
          'id': 'user-002',
          'name': 'Reply User',
          'email': 'reply@gmail.com',
          'role': 'thanh_vien',
          'join_date': '2026-01-01T00:00:00Z',
        },
        'ngay_tao': '2026-04-11T15:00:00Z',
        'parent_id': 'cmt-001',
      };

      final comment = BinhLuan.fromJson(json);
      expect(comment.parentId, 'cmt-001');
    });
  });

  // ============================================================
  // NHÓM 5: Kiểm thử Model TinNhan (phục vụ API getMessages)
  // ============================================================
  group('API Tin nhắn - Kiểm thử Model TinNhan', () {
    test('TC-12: Tạo TinNhan đúng dữ liệu', () {
      final message = TinNhan(
        id: 'msg-001',
        senderId: 'user-001',
        receiverId: 'user-002',
        content: 'Xin chào!',
        timestamp: DateTime.parse('2026-04-12T09:00:00Z'),
      );

      expect(message.id, 'msg-001');
      expect(message.senderId, 'user-001');
      expect(message.receiverId, 'user-002');
      expect(message.content, 'Xin chào!');
    });
  });

  // ============================================================
  // NHÓM 6: Kiểm thử tìm kiếm (logic filter phía client)
  // ============================================================
  group('API Tìm kiếm - Kiểm thử logic filter', () {
    final samplePosts = [
      _createSamplePost('p1', 'Hướng dẫn Flutter cho người mới'),
      _createSamplePost('p2', 'React Native vs Flutter'),
      _createSamplePost('p3', 'Lập trình Python cơ bản'),
    ];

    test('TC-13: Tìm kiếm theo từ khóa "Flutter" trả đúng kết quả', () {
      final results = samplePosts
          .where((p) => p.title.toLowerCase().contains('flutter'))
          .toList();

      expect(results.length, 2);
      expect(results[0].title, contains('Flutter'));
      expect(results[1].title, contains('Flutter'));
    });

    test('TC-14: Tìm kiếm không có kết quả', () {
      final results = samplePosts
          .where((p) => p.title.toLowerCase().contains('java'))
          .toList();

      expect(results.length, 0);
    });

    test('TC-15: Tìm kiếm không phân biệt hoa thường', () {
      final results = samplePosts
          .where((p) => p.title.toLowerCase().contains('flutter'))
          .toList();

      expect(results.length, 2);
    });
  });
}

/// Hàm tạo BaiViet mẫu cho test tìm kiếm
BaiViet _createSamplePost(String id, String title) {
  return BaiViet.fromJson({
    'id': id,
    'title': title,
    'content': 'Nội dung mẫu',
    'tac_gia': {
      'id': 'u1',
      'name': 'Tester',
      'email': 'test@test.com',
      'role': 'thanh_vien',
      'join_date': '2026-01-01T00:00:00Z',
    },
    'ngay_tao': '2026-04-10T08:00:00Z',
  });
}
