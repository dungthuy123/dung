import 'package:flutter/material.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import '../models/mo_hinh.dart';
import '../theme/app_theme.dart';
import '../widgets/widgets.dart';
import 'man_hinh_chi_tiet_bai.dart';
import 'man_hinh_dang_nhap.dart';
import 'man_hinh_chat.dart';
import 'package:provider/provider.dart';
import '../providers/xac_thuc_provider.dart';
import '../services/api_service.dart';

class ManHinhHoSo extends StatefulWidget {
  final NguoiDung? user;
  const ManHinhHoSo({super.key, this.user});

  @override
  State<ManHinhHoSo> createState() => _ManHinhHoSoState();
}

class _ManHinhHoSoState extends State<ManHinhHoSo>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;
  bool _isFollowing = false;

  // Dữ liệu load từ DB
  List<BaiViet> _userPosts = [];
  int _followerCount = 0;
  int _followingCount = 0;
  bool _isLoadingProfile = true;

  NguoiDung get _user {
    if (widget.user != null) return widget.user!;
    final currentUser = context.watch<XacThucProvider>().nguoiDungHienTai;
    if (currentUser != null) return currentUser;
    return NguoiDung(id: '0', name: 'Khách', email: '', role: 'thanh_vien', avatarUrl: null, reputation: 0, joinDate: DateTime.now());
  }

  bool get _isCurrentUser => _user.id == context.read<XacThucProvider>().nguoiDungHienTai?.id;

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 3, vsync: this);
    _loadProfileData();
  }

  Future<void> _loadProfileData() async {
    setState(() => _isLoadingProfile = true);
    
    try {
      // Load bài viết của user
      final allPosts = await ApiService().getPosts();
      _userPosts = allPosts.where((p) => p.tacGia.id == _user.id).toList();

      // Đếm followers
      final List<dynamic> followers = await _getFollowerCount(_user.id);
      _followerCount = followers.length;

      // Đếm following
      final List<dynamic> following = await _getFollowingCount(_user.id);
      _followingCount = following.length;

      // Kiểm tra trạng thái follow
      final myId = _getCurrentUserId();
      if (myId != null && myId != _user.id) {
        _isFollowing = await _checkIsFollowing(myId, _user.id);
      }
    } catch (e) {
      debugPrint('Error loading profile: $e');
    }

    if (mounted) {
      setState(() => _isLoadingProfile = false);
    }
  }

  String? _getCurrentUserId() {
    try {
      return context.read<XacThucProvider>().nguoiDungHienTai?.id;
    } catch (_) {
      return null;
    }
  }

  Future<List<dynamic>> _getFollowerCount(String userId) async {
    try {
      final result = await ApiService().getFollowers(userId);
      return result;
    } catch (_) {
      return [];
    }
  }

  Future<List<dynamic>> _getFollowingCount(String userId) async {
    try {
      final result = await ApiService().getFollowing(userId);
      return result;
    } catch (_) {
      return [];
    }
  }

  Future<bool> _checkIsFollowing(String myId, String targetId) async {
    try {
      return await ApiService().isFollowing(myId, targetId);
    } catch (_) {
      return false;
    }
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: NestedScrollView(
        headerSliverBuilder: (_, __) => [
          SliverAppBar(
            expandedHeight: 280,
            pinned: true,
            stretch: true,
            backgroundColor: AppColors.primary,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
              onPressed: () => Navigator.pop(context),
            ),
            actions: [
              if (_isCurrentUser) ...[
                IconButton(
                  icon: const Icon(Icons.logout_rounded, color: Colors.white),
                  onPressed: () => _handleLogout(),
                  tooltip: 'Đăng xuất',
                ),
                IconButton(
                  icon: const Icon(Icons.settings_outlined, color: Colors.white),
                  onPressed: () => _showSettings(),
                ),
              ],
            ],
            flexibleSpace: FlexibleSpaceBar(
              stretchModes: const [
                StretchMode.zoomBackground,
                StretchMode.blurBackground,
              ],
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [AppColors.primary, AppColors.purple],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Padding(
                  padding: EdgeInsets.fromLTRB(20, MediaQuery.of(context).padding.top + 20, 20, 48),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          // Avatar
                          Container(
                            width: 70,
                            height: 70,
                            decoration: BoxDecoration(
                              color: Colors.white24,
                              borderRadius: BorderRadius.circular(35),
                              border: Border.all(color: Colors.white38, width: 2),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.1),
                                  blurRadius: 10,
                                  offset: const Offset(0, 4),
                                )
                              ],
                              image: _user.avatarUrl != null
                                  ? DecorationImage(
                                      image: NetworkImage(_user.avatarUrl!),
                                      fit: BoxFit.cover,
                                    )
                                  : null,
                            ),
                            child: _user.avatarUrl == null
                                ? Center(
                                    child: Text(
                                      _user.name.isNotEmpty
                                          ? _user.name[0].toUpperCase()
                                          : 'A',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 28,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  )
                                : null,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Flexible(
                                      child: Text(
                                        _user.name,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 20,
                                          fontWeight: FontWeight.w800,
                                        ),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    if (_user.roleBadge.isNotEmpty) ...[
                                      const SizedBox(width: 8),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 6, vertical: 2),
                                        decoration: BoxDecoration(
                                          color: Colors.white.withOpacity(0.25),
                                          borderRadius: BorderRadius.circular(100),
                                        ),
                                        child: Text(
                                          _user.roleBadge,
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 9,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                                Text(
                                  _user.email,
                                  style: TextStyle(
                                      color: Colors.white.withOpacity(0.85),
                                      fontSize: 13),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      if (!_isCurrentUser)
                        Row(
                          children: [
                            Expanded(
                              child: ElevatedButton(
                                onPressed: () async {
                                  if (_isFollowing) {
                                    final ok = await ApiService().unfollowUser(_user.id);
                                    if (ok) {
                                      setState(() {
                                        _isFollowing = false;
                                        _followerCount--;
                                      });
                                    }
                                  } else {
                                    final ok = await ApiService().followUser(_user.id);
                                    if (ok) {
                                      setState(() {
                                        _isFollowing = true;
                                        _followerCount++;
                                      });
                                    }
                                  }
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: _isFollowing ? Colors.white24 : Colors.white,
                                  foregroundColor: _isFollowing ? Colors.white : AppColors.primary,
                                  padding: const EdgeInsets.symmetric(vertical: 8),
                                  elevation: 0,
                                ),
                                child: Text(_isFollowing ? 'Đang theo dõi' : 'Theo dõi'),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(builder: (_) => ManHinhChat(partner: _user)),
                                  );
                                },
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: Colors.white,
                                  side: const BorderSide(color: Colors.white),
                                  padding: const EdgeInsets.symmetric(vertical: 8),
                                ),
                                child: const Text('Nhắn tin'),
                              ),
                            ),
                          ],
                        )
                      else
                        SizedBox(
                          width: double.infinity,
                          height: 40,
                          child: OutlinedButton.icon(
                            onPressed: _showEditProfileDialog,
                            icon: const Icon(Icons.edit, size: 16, color: Colors.white),
                            label: const Text('Chỉnh sửa hồ sơ', style: TextStyle(color: Colors.white, fontSize: 13)),
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(color: Colors.white30),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                            ),
                          ),
                        ),
                      const SizedBox(height: 12),
                      // Stats Row
                      Container(
                        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            _statChipExpanded('$_followerCount', 'Người theo dõi'),
                            _dividerVertical(),
                            _statChipExpanded('$_followingCount', 'Đang theo dõi'),
                            _dividerVertical(),
                            _statChipExpanded('${_userPosts.length}', 'Bài viết'),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(48),
              child: Container(
                color: Colors.transparent,
                child: TabBar(
                  controller: _tabCtrl,
                  indicatorColor: Colors.white,
                  indicatorWeight: 3,
                  labelColor: Colors.white,
                  unselectedLabelColor: Colors.white60,
                  labelStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                  tabs: const [
                    Tab(text: 'Bài viết'),
                    Tab(text: 'Hoạt động'),
                    Tab(text: 'Thông tin'),
                  ],
                ),
              ),
            ),
          ),
        ],
        body: TabBarView(
          controller: _tabCtrl,
          children: [
            _buildThreadsTab(),
            _buildActivityTab(),
            _buildInfoTab(),
          ],
        ),
      ),
    );
  }

  Widget _dividerVertical() => Container(width: 1, height: 20, color: Colors.white24, margin: const EdgeInsets.symmetric(horizontal: 4));

  Widget _statChipExpanded(String count, String label) {
    return Expanded(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(count,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w800)),
          const SizedBox(height: 2),
          Text(label,
              style: TextStyle(
                  color: Colors.white.withOpacity(0.8), fontSize: 10),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis),
        ],
      ),
    );
  }

  Widget _buildThreadsTab() {
    if (_isLoadingProfile) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_userPosts.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            Icon(Icons.article_outlined, size: 48, color: AppColors.textMuted),
            SizedBox(height: 12),
            Text('Chưa có bài viết nào', style: TextStyle(color: AppColors.textSecondary)),
          ],
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _userPosts.length,
      itemBuilder: (_, i) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: TheBaiViet(
          baiViet: _userPosts[i],
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => ManHinhChiTietBai(baiViet: _userPosts[i])),
          ),
        ),
      ),
    );
  }

  Widget _buildActivityTab() {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: ApiService().getUserActivity(_user.id),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        final activities = snapshot.data ?? [];
        if (activities.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.history_toggle_off_rounded, size: 48, color: AppColors.textMuted.withOpacity(0.5)),
                const SizedBox(height: 12),
                const Text('Chưa có hoạt động nào', style: TextStyle(color: AppColors.textSecondary)),
              ],
            ),
          );
        }
        
        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: activities.length,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (_, i) {
            final act = activities[i];
            final isPost = act['type'] == 'post';
            
            return InkWell(
              onTap: () async {
                try {
                  final post = await ApiService().getPostDetail(act['post_id']);
                  if (mounted) {
                    Navigator.push(context, MaterialPageRoute(builder: (_) => ManHinhChiTietBai(baiViet: post)));
                  }
                } catch (e) {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Không thể mở bài viết'), backgroundColor: AppColors.danger),
                    );
                  }
                }
              },
              borderRadius: BorderRadius.circular(12),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: isPost ? AppColors.primary.withOpacity(0.1) : AppColors.success.withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        isPost ? Icons.post_add_rounded : Icons.comment_rounded,
                        size: 16,
                        color: isPost ? AppColors.primary : AppColors.success,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            act['message'],
                            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _formatDateWithTime(act['ngay_tao']),
                            style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right_rounded, size: 20, color: AppColors.textMuted),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  String _formatDateWithTime(DateTime dt) {
    return '${dt.day}/${dt.month}/${dt.year} ${dt.hour}:${dt.minute.toString().padLeft(2, '0')}';
  }

  Widget _buildInfoTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Thông tin cá nhân', style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                _infoRow(Icons.person_outline, 'Họ tên', _user.name),
                const Divider(),
                _infoRow(Icons.email_outlined, 'Email', _user.email),
                const Divider(),
                _infoRow(Icons.info_outline, 'Tiểu sử', _user.bio ?? 'Chưa cập nhật'),
                const Divider(),
                _infoRow(Icons.star_outline, 'Uy tín', '${_user.reputation}'),
                const Divider(),
                _infoRow(Icons.calendar_today_outlined, 'Tham gia', _formatDate(_user.joinDate)),
              ],
            ),
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _infoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, size: 18, color: AppColors.textMuted),
          const SizedBox(width: 8),
          Text(label, style: const TextStyle(fontSize: 13, color: AppColors.textMuted)),
          const Spacer(),
          Flexible(
            child: Text(value, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold), textAlign: TextAlign.end, overflow: TextOverflow.ellipsis),
          ),
        ],
      ),
    );
  }

  void _handleLogout() {
    context.read<XacThucProvider>().logout();
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const ManHinhDangNhap()),
      (_) => false,
    );
  }

  void _showSettings() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => Container(
        padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Cài đặt tài khoản', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
            const SizedBox(height: 20),
            ListTile(
              leading: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(color: Colors.blue.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
                child: const Icon(Icons.lock_outline, color: Colors.blue, size: 20),
              ),
              title: const Text('Đổi mật khẩu', style: TextStyle(fontWeight: FontWeight.w600)),
              subtitle: const Text('Thay đổi mật khẩu đăng nhập của bạn', style: TextStyle(fontSize: 11)),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () {
                Navigator.pop(ctx);
                _showChangePasswordDialog();
              },
            ),
            const Divider(),
            ListTile(
              leading: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(color: Colors.orange.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
                child: const Icon(Icons.notifications_none_outlined, color: Colors.orange, size: 20),
              ),
              title: const Text('Thông báo', style: TextStyle(fontWeight: FontWeight.w600)),
              subtitle: const Text('Quản lý thông báo đẩy', style: TextStyle(fontSize: 11)),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () {
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Tính năng thông báo đẩy sẽ ra mắt sớm!'), backgroundColor: AppColors.primary),
                );
              },
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  void _showChangePasswordDialog() {
    final passCtrl = TextEditingController();
    final confirmCtrl = TextEditingController();
    bool isWorking = false;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Đổi mật khẩu'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Vui lòng nhập mật khẩu mới của bạn.', style: TextStyle(fontSize: 13, color: AppColors.textSecondary)),
              const SizedBox(height: 20),
              TextField(
                controller: passCtrl,
                obscureText: true,
                decoration: const InputDecoration(labelText: 'Mật khẩu mới', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: confirmCtrl,
                obscureText: true,
                decoration: const InputDecoration(labelText: 'Xác nhận mật khẩu mới', border: OutlineInputBorder()),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Hủy')),
            ElevatedButton(
              onPressed: isWorking ? null : () async {
                if (passCtrl.text.length < 6) {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Mật khẩu phải từ 6 ký tự!')));
                  return;
                }
                if (passCtrl.text != confirmCtrl.text) {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Mật khẩu xác nhận không khớp!')));
                  return;
                }

                setDialogState(() => isWorking = true);
                final res = await ApiService().changePassword(passCtrl.text);
                
                if (mounted) {
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(res['success'] ? 'Đổi mật khẩu thành công!' : 'Lỗi: ${res['message']}'),
                      backgroundColor: res['success'] ? AppColors.success : AppColors.danger,
                    ),
                  );
                }
              },
              child: isWorking 
                ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                : const Text('Cập nhật'),
            ),
          ],
        ),
      ),
    );
  }

  void _showEditProfileDialog() {
    final nameCtrl = TextEditingController(text: _user.name);
    final bioCtrl = TextEditingController(text: _user.bio ?? '');
    File? selectedFile;
    bool isUploading = false;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Chỉnh sửa hồ sơ'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Avatar Picker
                GestureDetector(
                  onTap: () async {
                    final picker = ImagePicker();
                    final image = await picker.pickImage(source: ImageSource.gallery, imageQuality: 70);
                    if (image != null) {
                      setDialogState(() => selectedFile = File(image.path));
                    }
                  },
                  child: Stack(
                    children: [
                      Container(
                        width: 90,
                        height: 90,
                        decoration: BoxDecoration(
                          color: AppColors.background,
                          shape: BoxShape.circle,
                          border: Border.all(color: AppColors.primary, width: 2),
                          image: selectedFile != null
                              ? DecorationImage(image: FileImage(selectedFile!), fit: BoxFit.cover)
                              : (_user.avatarUrl != null
                                  ? DecorationImage(image: NetworkImage(_user.avatarUrl!), fit: BoxFit.cover)
                                  : null),
                        ),
                        child: (selectedFile == null && _user.avatarUrl == null)
                            ? const Icon(Icons.person, size: 40, color: AppColors.textMuted)
                            : null,
                      ),
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
                          child: const Icon(Icons.camera_alt, size: 16, color: Colors.white),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(labelText: 'Họ tên', border: OutlineInputBorder()),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: bioCtrl,
                  maxLines: 3,
                  decoration: const InputDecoration(labelText: 'Tiểu sử / Bio', border: OutlineInputBorder()),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Hủy')),
            ElevatedButton(
              onPressed: isUploading ? null : () async {
                setDialogState(() => isUploading = true);
                
                String? avatarUrl = _user.avatarUrl;
                if (selectedFile != null) {
                  final bytes = await selectedFile!.readAsBytes();
                  final uploadedUrl = await ApiService().uploadAvatar(bytes, selectedFile!.path.split('/').last);
                  if (uploadedUrl != null) avatarUrl = uploadedUrl;
                }

                final ok = await context.read<XacThucProvider>().capNhatThongTin(
                      nameCtrl.text.trim(),
                      bioCtrl.text.trim(),
                      avatarUrl: avatarUrl,
                    );
                
                if (mounted) {
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(ok ? 'Đã cập nhật hồ sơ!' : 'Cập nhật thất bại'),
                      backgroundColor: ok ? AppColors.success : AppColors.danger,
                    ),
                  );
                  if (ok) setState(() {});
                }
              },
              child: isUploading 
                ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                : const Text('Lưu thay đổi'),
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime dt) {
    return '${dt.day}/${dt.month}/${dt.year}';
  }
}
