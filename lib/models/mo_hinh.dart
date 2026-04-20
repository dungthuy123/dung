class ChuyenMuc {
  final String id;
  final String name;
  final String color;
  final int soBaiViet;

  const ChuyenMuc({
    required this.id,
    required this.name,
    required this.color,
    required this.soBaiViet,
  });

  factory ChuyenMuc.fromJson(Map<String, dynamic> json) {
    return ChuyenMuc(
      id: json['id'],
      name: json['name'],
      color: json['color'],
      soBaiViet: json['so_bai_viet'] ?? 0,
    );
  }
}

class ThePhanLoai {
  final String name;
  final String color;

  const ThePhanLoai({required this.name, required this.color});

  factory ThePhanLoai.fromJson(Map<String, dynamic> json) {
    return ThePhanLoai(
      name: json['name'],
      color: json['color'],
    );
  }
}

class NguoiDung {
  final String id;
  final String name;
  final String email;
  final String role; // 'quan_tri', 'kiem_duyet', 'thanh_vien'
  final bool isBanned;
  final String? avatarUrl;
  final String? bio;
  final DateTime joinDate;
  final int reputation;
  final int followers;
  final int following;

  const NguoiDung({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.isBanned = false,
    this.avatarUrl,
    this.bio,
    required this.joinDate,
    this.reputation = 0,
    this.followers = 0,
    this.following = 0,
  });

  factory NguoiDung.fromJson(Map<String, dynamic> json) {
    return NguoiDung(
      id: json['id'],
      name: json['name'],
      email: json['email'],
      role: json['role'],
      isBanned: json['is_banned'] ?? false,
      avatarUrl: json['avatar_url'],
      bio: json['bio'],
      joinDate: DateTime.parse(json['join_date'] ?? DateTime.now().toIso8601String()),
      reputation: json['reputation'] ?? 0,
      followers: json['followers'] ?? 0,
      following: json['following'] ?? 0,
    );
  }

  String get roleBadge {
    switch (role) {
      case 'quan_tri':
        return 'Admin';
      case 'kiem_duyet':
        return 'Mod';
      default:
        return '';
    }
  }

  NguoiDung copyWith({
    String? name,
    String? email,
    String? role,
    bool? isBanned,
    String? avatarUrl,
    String? bio,
    DateTime? joinDate,
    int? reputation,
    int? followers,
    int? following,
  }) {
    return NguoiDung(
      id: id,
      name: name ?? this.name,
      email: email ?? this.email,
      role: role ?? this.role,
      isBanned: isBanned ?? this.isBanned,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      bio: bio ?? this.bio,
      joinDate: joinDate ?? this.joinDate,
      reputation: reputation ?? this.reputation,
      followers: followers ?? this.followers,
      following: following ?? this.following,
    );
  }
}

class BaiViet {
  final String id;
  final String title;
  final String content;
  final NguoiDung tacGia;
  final ChuyenMuc? chuyenMuc;
  final List<ThePhanLoai> tags;
  final int luotXem;
  final int luotBinhLuan;
  final DateTime ngayTao;
  final bool daGhim;
  final bool daKhoa;
  final bool daGiaiQuyet;
  final int upvotes;
  final int downvotes;
  final int userVote; // 1: up, -1: down, 0: none
  final bool isBookmarked;

  const BaiViet({
    required this.id,
    required this.title,
    required this.content,
    required this.tacGia,
    this.chuyenMuc,
    this.tags = const [],
    required this.luotXem,
    required this.luotBinhLuan,
    required this.ngayTao,
    this.daGhim = false,
    this.daKhoa = false,
    this.daGiaiQuyet = false,
    this.upvotes = 0,
    this.downvotes = 0,
    this.userVote = 0,
    this.isBookmarked = false,
  });

  int get score => upvotes - downvotes;

  BaiViet copyWith({
    String? id,
    String? title,
    String? content,
    NguoiDung? tacGia,
    ChuyenMuc? chuyenMuc,
    List<ThePhanLoai>? tags,
    int? luotXem,
    int? luotBinhLuan,
    DateTime? ngayTao,
    bool? daGhim,
    bool? daKhoa,
    bool? daGiaiQuyet,
    int? upvotes,
    int? downvotes,
    int? userVote,
    bool? isBookmarked,
  }) {
    return BaiViet(
      id: id ?? this.id,
      title: title ?? this.title,
      content: content ?? this.content,
      tacGia: tacGia ?? this.tacGia,
      chuyenMuc: chuyenMuc ?? this.chuyenMuc,
      tags: tags ?? this.tags,
      luotXem: luotXem ?? this.luotXem,
      luotBinhLuan: luotBinhLuan ?? this.luotBinhLuan,
      ngayTao: ngayTao ?? this.ngayTao,
      daGhim: daGhim ?? this.daGhim,
      daKhoa: daKhoa ?? this.daKhoa,
      daGiaiQuyet: daGiaiQuyet ?? this.daGiaiQuyet,
      upvotes: upvotes ?? this.upvotes,
      downvotes: downvotes ?? this.downvotes,
      userVote: userVote ?? this.userVote,
      isBookmarked: isBookmarked ?? this.isBookmarked,
    );
  }

  factory BaiViet.fromJson(Map<String, dynamic> json) {
    return BaiViet(
      id: json['id'],
      title: json['title'],
      content: json['content'],
      tacGia: NguoiDung.fromJson(json['tac_gia']),
      chuyenMuc: json['chuyen_muc'] != null ? ChuyenMuc.fromJson(json['chuyen_muc']) : null,
      tags: (json['tags'] as List? ?? []).map((t) => ThePhanLoai.fromJson(t)).toList(),
      luotXem: json['luot_xem'] ?? 0,
      luotBinhLuan: json['luot_binh_luan'] ?? 0,
      ngayTao: DateTime.parse(json['ngay_tao']),
      daGhim: json['da_ghim'] ?? false,
      daKhoa: json['da_khoa'] ?? false,
      daGiaiQuyet: json['da_giai_quyet'] ?? false,
      upvotes: json['upvotes'] ?? 0,
      downvotes: json['downvotes'] ?? 0,
      userVote: json['user_vote'] ?? 0,
      isBookmarked: json['is_bookmarked'] ?? false,
    );
  }
}

class BinhLuan {
  final String id;
  final String content;
  final NguoiDung tacGia;
  final DateTime ngayTao;
  final String? parentId;
  final int upvotes;
  final int downvotes;
  final int userVote;
  final List<BinhLuan> replies;

  const BinhLuan({
    required this.id,
    required this.content,
    required this.tacGia,
    required this.ngayTao,
    this.parentId,
    this.upvotes = 0,
    this.downvotes = 0,
    this.userVote = 0,
    this.replies = const [],
  });

  factory BinhLuan.fromJson(Map<String, dynamic> json) {
    return BinhLuan(
      id: json['id'],
      content: json['content'],
      tacGia: NguoiDung.fromJson(json['tac_gia']),
      ngayTao: DateTime.parse(json['ngay_tao']),
      parentId: json['parent_id'],
      upvotes: json['upvotes'] ?? 0,
      downvotes: json['downvotes'] ?? 0,
      userVote: json['user_vote'] ?? 0,
      replies: (json['replies'] as List? ?? []).map((r) => BinhLuan.fromJson(r)).toList(),
    );
  }
}

enum NotificationType { reply, upvote, mention, system }

class ThongBao {
  final String id;
  final String title;
  final String body;
  final DateTime createdAt;
  final bool isRead;
  final NotificationType type;
  final String? relatedId; // ID of post or comment

  const ThongBao({
    required this.id,
    required this.title,
    required this.body,
    required this.createdAt,
    this.isRead = false,
    required this.type,
    this.relatedId,
  });
}

class BaoCaoViPham {
  final String id;
  final String reportedId; // ID of post or comment
  final String reason;
  final String reporterId;
  final DateTime timestamp;

  const BaoCaoViPham({
    required this.id,
    required this.reportedId,
    required this.reason,
    required this.reporterId,
    required this.timestamp,
  });
}

class TinNhan {
  final String id;
  final String senderId;
  final String receiverId;
  final String content;
  final DateTime timestamp;

  const TinNhan({
    required this.id,
    required this.senderId,
    required this.receiverId,
    required this.content,
    required this.timestamp,
  });
}
