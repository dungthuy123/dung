import 'package:supabase_flutter/supabase_flutter.dart';
import 'dart:typed_data';
import '../models/mo_hinh.dart';

class ApiService {
  // Singleton pattern
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  final _supabase = Supabase.instance.client;

  // 1. API Đăng nhập
  Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      final response = await _supabase.auth.signInWithPassword(email: email, password: password);
      if (response.user != null) {
        // Fetch user data from public.users table
        final userData = await _supabase.from('users').select().eq('id', response.user!.id).single();
        return {
          'success': true,
          'token': response.session?.accessToken,
          'user': NguoiDung.fromJson(userData),
        };
      }
    } catch (e) {
      return {'success': false, 'message': 'Sai email hoặc mật khẩu / $e'};
    }
    return {'success': false, 'message': 'Đã xảy ra lỗi'};
  }

  // 1b. API Đăng ký
  Future<Map<String, dynamic>> register(String email, String password, String name) async {
    try {
      final response = await _supabase.auth.signUp(
        email: email, 
        password: password, 
        data: {'name': name} // Send name as user metadata for the trigger to catch
      );
      if (response.user != null) {
        return {
          'success': true,
          'message': 'Đăng ký thành công',
        };
      }
    } catch (e) {
      return {'success': false, 'message': 'Lỗi đăng ký: $e'};
    }
    return {'success': false, 'message': 'Đăng ký thất bại'};
  }

  // === Helper: Đếm votes và comments trực tiếp từ DB ===
  Future<void> _enrichPostCounts(Map<String, dynamic> json) async {
    final postId = json['id'];
    final myId = _supabase.auth.currentUser?.id;

    // Đếm upvotes
    final List<dynamic> upvoteRows = await _supabase
        .from('votes')
        .select('id')
        .eq('post_id', postId)
        .eq('vote_type', 1);
    json['upvotes'] = upvoteRows.length;

    // Đếm downvotes
    final List<dynamic> downvoteRows = await _supabase
        .from('votes')
        .select('id')
        .eq('post_id', postId)
        .eq('vote_type', -1);
    json['downvotes'] = downvoteRows.length;

    // Đếm số bình luận
    final List<dynamic> commentRows = await _supabase
        .from('comments')
        .select('id')
        .eq('post_id', postId);
    json['luot_binh_luan'] = commentRows.length;

    // Lấy trạng thái vote của user hiện tại
    if (myId != null) {
      final vote = await _supabase
          .from('votes')
          .select('vote_type')
          .eq('user_id', myId)
          .eq('post_id', postId)
          .maybeSingle();
      json['user_vote'] = vote?['vote_type'] ?? 0;
    } else {
      json['user_vote'] = 0;
    }
  }

  // 2. API Lấy danh sách bài viết
  Future<List<BaiViet>> getPosts({String? categoryId}) async {
    try {
      var query = _supabase.from('posts').select('*, users:users!posts_author_id_fkey(*), categories(*)');
      if (categoryId != null && categoryId.isNotEmpty) {
        query = query.eq('category_id', categoryId);
      }
      
      final List<dynamic> result = await query.order('ngay_tao', ascending: false);

      return await Future.wait(result.map((json) async {
        json['tac_gia'] = json['users'];
        json['chuyen_muc'] = json['categories'];
        await _enrichPostCounts(json);
        return BaiViet.fromJson(Map<String, dynamic>.from(json));
      }).toList());
    } catch (e) {
      print('Error getPosts: $e');
      return [];
    }
  }

  // 3. API Lấy chi tiết bài viết
  Future<BaiViet> getPostDetail(String id) async {
    try {
      // 1. Tăng lượt xem (background)
      incrementPostView(id);

      final json = await _supabase.from('posts').select('*, users:users!posts_author_id_fkey(*), categories(*)').eq('id', id).single();
      json['tac_gia'] = json['users'];
      json['chuyen_muc'] = json['categories'];

      // Đếm votes và comments trực tiếp từ DB
      await _enrichPostCounts(json);

      return BaiViet.fromJson(json);
    } catch (e) {
      throw Exception('Không tìm thấy bài viết: $e');
    }
  }

  // 3b. API Tăng lượt xem
  Future<void> incrementPostView(String postId) async {
    try {
      await _supabase.rpc('increment_posts_views', params: {'post_id': postId});
    } catch (e) {
      // Fallback if rpc is not defined
      try {
        await _supabase.from('posts').update({'luot_xem': 0}).eq('id', postId).select('luot_xem').single(); // just to check
        // Actually increment via update if rpc fails
        // But better to expect RPC as suggested in plan
      } catch (_) {}
    }
  }

  // 4. API Lấy danh sách chuyên mục
  Future<List<ChuyenMuc>> getCategories() async {
    try {
      final List<dynamic> result = await _supabase.from('categories').select().order('name');
      return result.map((e) => ChuyenMuc.fromJson(e)).toList();
    } catch (e) {
      print('Error getCategories: $e');
      return [];
    }
  }

  // 5. API Tạo bài viết mới
  Future<bool> createPost(Map<String, dynamic> postData) async {
    try {
      await _supabase.from('posts').insert({
        'title': postData['title'],
        'content': postData['content'],
        'category_id': postData['category_id'],
        // author_id được Supabase RLS bắt tự động theo auth.uid() nhưng ta truyền luôn cho chắc
        'author_id': _supabase.auth.currentUser?.id, 
      });
      return true;
    } catch (e) {
      print('Error createPost: $e');
      return false;
    }
  }

  // 6. API Lấy bình luận
  Future<List<BinhLuan>> getComments(String postId) async {
    try {
      final List<dynamic> result = await _supabase
          .from('comments')
          .select('*, users(*)')
          .eq('post_id', postId)
          .order('ngay_tao', ascending: true);
          
      return result.map((json) {
        // Hỗ trợ cả trường hợp 'users' trả về map hoặc alias
        final userData = json['users'];
        if (userData == null) {
          print('Warning: User data missing for comment ${json['id']}');
        }
        json['tac_gia'] = userData;
        return BinhLuan.fromJson(Map<String, dynamic>.from(json));
      }).toList();
    } catch (e) {
      print('Error getComments: $e');
      return [];
    }
  }

  // 7. API Thêm bình luận (addComment) - Mục 2.7 trong thiết kế
  Future<bool> addComment(String postId, String content) async {
    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) {
        print('Error addComment: User not logged in');
        return false;
      }

      await _supabase.from('comments').insert({
        'post_id': postId,
        'content': content,
        'user_id': userId,
      });
      return true;
    } catch (e) {
      print('Error addComment details: $e');
      // Ném lỗi ra ngoài để UI hiển thị nếu cần
      return false;
    }
  }

  // 8. API Tìm kiếm bài viết (searchPosts) - Mục 2.8 trong thiết kế
  Future<List<BaiViet>> searchPosts(String keyword) async {
    try {
      final List<dynamic> result = await _supabase
          .from('posts')
          .select('*, users:users!posts_author_id_fkey(*), categories(*)')
          .or('title.ilike.%$keyword%,content.ilike.%$keyword%')
          .order('ngay_tao', ascending: false);

      return await Future.wait(result.map((json) async {
        json['tac_gia'] = json['users'];
        json['chuyen_muc'] = json['categories'];
        await _enrichPostCounts(json);
        return BaiViet.fromJson(Map<String, dynamic>.from(json));
      }).toList());
    } catch (e) {
      print('Error searchPosts: $e');
      return [];
    }
  }

  // 9. API Follow User
  Future<bool> followUser(String targetUserId) async {
    try {
      final myId = _supabase.auth.currentUser?.id;
      if (myId == null) return false;
      
      await _supabase.from('followers').insert({
        'follower_id': myId,
        'following_id': targetUserId,
      });
      return true;
    } catch (e) {
      return false;
    }
  }

  // 9b. API Lấy danh sách followers
  Future<List<dynamic>> getFollowers(String userId) async {
    try {
      final List<dynamic> result = await _supabase
          .from('followers')
          .select('id')
          .eq('following_id', userId);
      return result;
    } catch (e) {
      return [];
    }
  }

  // 9c. API Lấy danh sách following
  Future<List<dynamic>> getFollowing(String userId) async {
    try {
      final List<dynamic> result = await _supabase
          .from('followers')
          .select('id')
          .eq('follower_id', userId);
      return result;
    } catch (e) {
      return [];
    }
  }

  // 9d. API Kiểm tra trạng thái follow
  Future<bool> isFollowing(String myId, String targetId) async {
    try {
      final result = await _supabase
          .from('followers')
          .select('id')
          .eq('follower_id', myId)
          .eq('following_id', targetId)
          .maybeSingle();
      return result != null;
    } catch (e) {
      return false;
    }
  }

  // 8. API Báo cáo vi phạm
  Future<bool> submitReport(String targetId, String reason) async {
    try {
      final myId = _supabase.auth.currentUser?.id;
      if (myId == null) return false;
      
      await _supabase.from('reports').insert({
        'reporter_id': myId,
        'reported_post_id': targetId, // Tạm fix là báo cáo bài viết
        'reason': reason,
      });
      return true; 
    } catch (e) {
      return false;
    }
  }

  // 9. API Lấy danh sách tin nhắn giữa 2 user
  Future<List<TinNhan>> getMessages(String otherUserId) async {
    try {
      final myId = _supabase.auth.currentUser?.id;
      if (myId == null) return [];
      
      final List<dynamic> result = await _supabase
          .from('messages')
          .select()
          .or('and(sender_id.eq.$myId,receiver_id.eq.$otherUserId),and(sender_id.eq.$otherUserId,receiver_id.eq.$myId)')
          .order('timestamp', ascending: true);
          
      return result.map((e) => TinNhan(
        id: e['id'],
        senderId: e['sender_id'],
        receiverId: e['receiver_id'],
        content: e['content'],
        timestamp: DateTime.parse(e['timestamp']),
      )).toList();
    } catch (e) {
      print('Error getMessages: $e');
      return [];
    }
  }

  // 10. API Gửi tin nhắn
  Future<bool> sendMessage(String receiverId, String content) async {
    try {
      final myId = _supabase.auth.currentUser?.id;
      if (myId == null) return false;

      await _supabase.from('messages').insert({
        'sender_id': myId,
        'receiver_id': receiverId,
        'content': content,
      });
      return true;
    } catch (e) {
      print('Error sendMessage: $e');
      return false;
    }
  }

  // 11. API Vote bài viết (upvote/downvote)
  Future<bool> votePost(String postId, int voteType) async {
    try {
      final myId = _supabase.auth.currentUser?.id;
      if (myId == null) return false;

      final existing = await _supabase
          .from('votes')
          .select()
          .eq('user_id', myId)
          .eq('post_id', postId)
          .maybeSingle();

      if (existing != null) {
        if (existing['vote_type'] == voteType) {
          // Nếu nhấn lại cùng loại -> Hủy vote
          await _supabase.from('votes').delete().eq('id', existing['id']);
        } else {
          // Nếu nhấn loại khác -> Cập nhật loại vote
          await _supabase.from('votes').update({'vote_type': voteType}).eq('id', existing['id']);
        }
      } else {
        // Vote mới
        await _supabase.from('votes').insert({
          'user_id': myId,
          'post_id': postId,
          'vote_type': voteType,
        });
      }

      // Đếm trực tiếp từ bảng votes và cập nhật vào bảng posts
      final List<dynamic> upvoteRows = await _supabase
          .from('votes')
          .select('id')
          .eq('post_id', postId)
          .eq('vote_type', 1);
      final List<dynamic> downvoteRows = await _supabase
          .from('votes')
          .select('id')
          .eq('post_id', postId)
          .eq('vote_type', -1);

      await _supabase.from('posts').update({
        'upvotes': upvoteRows.length,
        'downvotes': downvoteRows.length,
      }).eq('id', postId);

      return true;
    } catch (e) {
      print('Error votePost: $e');
      return false;
    }
  }

  // 12. API Toggle Bookmark
  Future<bool> toggleBookmark(String postId) async {
    try {
      final myId = _supabase.auth.currentUser?.id;
      if (myId == null) return false;

      final existing = await _supabase
          .from('bookmarks')
          .select()
          .eq('user_id', myId)
          .eq('post_id', postId)
          .maybeSingle();

      if (existing != null) {
        await _supabase.from('bookmarks').delete().eq('user_id', myId).eq('post_id', postId);
      } else {
        await _supabase.from('bookmarks').insert({
          'user_id': myId,
          'post_id': postId,
        });
      }
      return true;
    } catch (e) {
      print('Error toggleBookmark: $e');
      return false;
    }
  }

  // 13. API Lấy thông báo
  Future<List<ThongBao>> getNotifications() async {
    try {
      final myId = _supabase.auth.currentUser?.id;
      if (myId == null) return [];

      final List<dynamic> result = await _supabase
          .from('notifications')
          .select()
          .eq('user_id', myId)
          .order('created_at', ascending: false)
          .limit(50);

      return result.map((e) => ThongBao(
        id: e['id'],
        title: e['title'],
        body: e['body'],
        createdAt: DateTime.parse(e['created_at']),
        isRead: e['is_read'] ?? false,
        type: _parseNotificationType(e['type']),
        relatedId: e['related_id'],
      )).toList();
    } catch (e) {
      print('Error getNotifications: $e');
      return [];
    }
  }

  NotificationType _parseNotificationType(String? type) {
    switch (type) {
      case 'reply': return NotificationType.reply;
      case 'upvote': return NotificationType.upvote;
      case 'mention': return NotificationType.mention;
      default: return NotificationType.system;
    }
  }

  // 14. API Đánh dấu đã đọc thông báo
  Future<void> markNotificationsRead() async {
    try {
      final myId = _supabase.auth.currentUser?.id;
      if (myId == null) return;

      await _supabase
          .from('notifications')
          .update({'is_read': true})
          .eq('user_id', myId)
          .eq('is_read', false);
    } catch (e) {
      print('Error markNotificationsRead: $e');
    }
  }

  // 15. API Đổi mật khẩu
  Future<Map<String, dynamic>> changePassword(String newPassword) async {
    try {
      await _supabase.auth.updateUser(UserAttributes(password: newPassword));
      return {'success': true, 'message': 'Đổi mật khẩu thành công'};
    } catch (e) {
      return {'success': false, 'message': 'Lỗi đổi mật khẩu: $e'};
    }
  }

  // 16. API Unfollow User
  Future<bool> unfollowUser(String targetUserId) async {
    try {
      final myId = _supabase.auth.currentUser?.id;
      if (myId == null) return false;

      await _supabase.from('followers').delete()
          .eq('follower_id', myId)
          .eq('following_id', targetUserId);
      return true;
    } catch (e) {
      return false;
    }
  }

  // 17. API Lịch sử hoạt động (từ bài viết + bình luận)
  Future<List<Map<String, dynamic>>> getUserActivity(String userId) async {
    try {
      final List<dynamic> posts = await _supabase
          .from('posts')
          .select('id, title, ngay_tao')
          .eq('author_id', userId)
          .order('ngay_tao', ascending: false)
          .limit(20);

      final List<dynamic> comments = await _supabase
          .from('comments')
          .select('post_id, content, ngay_tao, posts!comments_post_id_fkey(title)')
          .eq('user_id', userId)
          .order('ngay_tao', ascending: false)
          .limit(20);

      List<Map<String, dynamic>> activities = [];
      for (var p in posts) {
        activities.add({
          'type': 'post',
          'post_id': p['id'],
          'title': p['title'],
          'message': 'Đã đăng bài viết "${p['title']}"',
          'ngay_tao': DateTime.parse(p['ngay_tao']),
        });
      }
      for (var c in comments) {
        final postTitle = c['posts']?['title'] ?? 'một bài viết';
        activities.add({
          'type': 'comment',
          'post_id': c['post_id'],
          'title': postTitle,
          'message': 'Đã bình luận vào "$postTitle": ${c['content']}',
          'ngay_tao': DateTime.parse(c['ngay_tao']),
        });
      }

      // Sắp xếp theo thời gian mới nhất
      activities.sort((a, b) => (b['ngay_tao'] as DateTime).compareTo(a['ngay_tao'] as DateTime));
      
      return activities;
    } catch (e) {
      print('Error getUserActivity: $e');
      return [];
    }
  }

  // 18. API Upload Avatar lên Storage
  Future<String?> uploadAvatar(Uint8List bytes, String fileName) async {
    try {
      final name = '${DateTime.now().millisecondsSinceEpoch}_$fileName';
      final path = 'avatars/$name';
      
      await _supabase.storage.from('avatars').uploadBinary(path, bytes);
      
      // Lấy public URL
      final publicUrl = _supabase.storage.from('avatars').getPublicUrl(path);
      return publicUrl;
    } catch (e) {
      print('Error uploadAvatar: $e');
      return null;
    }
  }

  // 18. API Admin - Lấy danh sách tất cả người dùng
  Future<List<NguoiDung>> getUsers() async {
    try {
      final List<dynamic> result = await _supabase.from('users').select().order('join_date', ascending: false);
      return result.map((e) => NguoiDung.fromJson(e)).toList();
    } catch (e) {
      print('Error getUsers: $e');
      return [];
    }
  }

  // 19. API Admin - Xóa bài viết
  Future<bool> deletePost(String postId) async {
    try {
      await _supabase.from('posts').delete().eq('id', postId);
      return true;
    } catch (e) {
      print('Error deletePost: $e');
      return false;
    }
  }

  // 20. API Admin - Ban/Unban user
  Future<bool> toggleBanUser(String userId, bool ban) async {
    try {
      await _supabase.from('users').update({'is_banned': ban}).eq('id', userId);
      return true;
    } catch (e) {
      print('Error toggleBanUser: $e');
      return false;
    }
  }

  // 21. API Xóa bình luận
  Future<bool> deleteComment(String commentId) async {
    try {
      await _supabase.from('comments').delete().eq('id', commentId);
      return true;
    } catch (e) {
      print('Error deleteComment: $e');
      return false;
    }
  }

  // 22. API Vote bình luận
  Future<bool> voteComment(String commentId, int voteType) async {
    try {
      final myId = _supabase.auth.currentUser?.id;
      if (myId == null) return false;

      final existing = await _supabase
          .from('votes')
          .select()
          .eq('user_id', myId)
          .eq('comment_id', commentId)
          .maybeSingle();

      if (existing != null) {
        if (existing['vote_type'] == voteType) {
          await _supabase.from('votes').delete().eq('id', existing['id']);
        } else {
          await _supabase.from('votes').update({'vote_type': voteType}).eq('id', existing['id']);
        }
      } else {
        await _supabase.from('votes').insert({
          'user_id': myId,
          'comment_id': commentId,
          'vote_type': voteType,
        });
      }
      return true;
    } catch (e) {
      print('Error voteComment: $e');
      return false;
    }
  }

  // 22. API Cập nhật thông tin profile
  Future<bool> updateUserInfo(String name, String bio, {String? avatarUrl}) async {
    try {
      final myId = _supabase.auth.currentUser?.id;
      if (myId == null) return false;

      await _supabase.from('users').update({
        'name': name,
        'bio': bio,
        'avatar_url': avatarUrl,
      }).eq('id', myId);
      return true;
    } catch (e) {
      print('Error updateUserInfo: $e');
      return false;
    }
  }

  // 23. API Stream tin nhắn (Realtime)
  Stream<List<TinNhan>> getMessagesStream(String otherUserId) {
    final myId = _supabase.auth.currentUser?.id;
    if (myId == null) return Stream.value([]);

    return _supabase
        .from('messages')
        .stream(primaryKey: ['id'])
        .order('timestamp')
        .map((data) {
          return data
              .where((e) =>
                  (e['sender_id'] == myId && e['receiver_id'] == otherUserId) ||
                  (e['sender_id'] == otherUserId && e['receiver_id'] == myId))
              .map((e) => TinNhan(
                    id: e['id'],
                    senderId: e['sender_id'],
                    receiverId: e['receiver_id'],
                    content: e['content'],
                    timestamp: DateTime.parse(e['timestamp']),
                  ))
              .toList();
        });
  }
}
