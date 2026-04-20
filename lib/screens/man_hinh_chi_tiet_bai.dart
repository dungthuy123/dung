import 'package:flutter/material.dart';
import '../models/mo_hinh.dart';
import '../theme/app_theme.dart';
import '../widgets/widgets.dart';
import 'package:provider/provider.dart';
import '../services/api_service.dart';
import 'package:flutter/services.dart';
import '../providers/xac_thuc_provider.dart';

class ManHinhChiTietBai extends StatefulWidget {
  final BaiViet baiViet;
  const ManHinhChiTietBai({super.key, required this.baiViet});

  @override
  State<ManHinhChiTietBai> createState() => _ManHinhChiTietBaiState();
}

class _ManHinhChiTietBaiState extends State<ManHinhChiTietBai> {
  final _commentCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();
  late List<BinhLuan> _comments;
  late BaiViet _baiViet;
  bool get _daDangNhap => context.read<XacThucProvider>().daDangNhap;

  @override
  void initState() {
    super.initState();
    _baiViet = widget.baiViet;
    _comments = [];
    _loadComments();
  }

  Future<void> _loadComments() async {
    final c = await ApiService().getComments(_baiViet.id);
    if (mounted) setState(() => _comments = c);
  }

  @override
  void dispose() {
    _commentCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  void _submitBinhLuan() async {
    if (_commentCtrl.text.trim().isEmpty) return;
    
    final currentUser = context.read<XacThucProvider>().nguoiDungHienTai;
    if (currentUser == null) return;

    final content = _commentCtrl.text.trim();
    _commentCtrl.clear();

    // Gọi API thực để lưu bình luận lên Supabase
    final success = await ApiService().addComment(_baiViet.id, content);
    
    if (success) {
      // Reload bình luận từ server
      await _loadComments();
      if (mounted) {
        setState(() {
          _baiViet = _baiViet.copyWith(luotBinhLuan: _baiViet.luotBinhLuan + 1);
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Đã gửi bình luận!'), backgroundColor: AppColors.success),
        );
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Gửi bình luận thất bại. Vui lòng kiểm tra kết nối!'), 
            backgroundColor: AppColors.danger,
            duration: Duration(seconds: 3),
          ),
        );
      }
    }
  }

  Future<void> _deleteBinhLuan(BinhLuan comment) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Xác nhận xóa'),
        content: const Text('Bạn có chắc chắn muốn xóa bình luận này không?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Hủy')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Xóa', style: TextStyle(color: AppColors.danger, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      final success = await ApiService().deleteComment(comment.id);
      if (success) {
        // Tải lại cả bài viết để cập nhật số lượng bình luận
        final updatedPost = await ApiService().getPostDetail(_baiViet.id);
        await _loadComments();
        if (mounted) {
          setState(() {
            _baiViet = updatedPost;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Đã xóa bình luận!'), backgroundColor: AppColors.success),
          );
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Xóa thất bại. Vui lòng thử lại!'), backgroundColor: AppColors.danger),
          );
        }
      }
    }
  }

  void _handleVote(int value) async {
    // Lưu trạng thái gốc để rollback nếu lỗi
    final savedBaiViet = _baiViet;
    
    // Tính toán optimistic
    int newUpvotes = _baiViet.upvotes;
    int newDownvotes = _baiViet.downvotes;
    
    // Trừ vote cũ
    if (_baiViet.userVote == 1) newUpvotes--;
    if (_baiViet.userVote == -1) newDownvotes--;
    
    // Cộng vote mới
    if (value == 1) newUpvotes++;
    if (value == -1) newDownvotes++;
    
    // Cập nhật optimistic ngay lập tức
    setState(() {
      _baiViet = _baiViet.copyWith(
        userVote: value,
        upvotes: newUpvotes,
        downvotes: newDownvotes,
      );
    });

    // Gọi API vote thực lên Supabase
    final success = await ApiService().votePost(_baiViet.id, value);
    if (!success) {
      // Rollback về trạng thái gốc nếu thất bại
      if (mounted) {
        setState(() {
          _baiViet = savedBaiViet;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Không thể cập nhật!'), backgroundColor: AppColors.danger),
        );
      }
    }
    // Không cần reload từ server nữa vì data đã đồng bộ
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: AppColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Chi tiết bài viết',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
        ),
        actions: [
          IconButton(
            icon: Icon(
              _baiViet.isBookmarked ? Icons.bookmark : Icons.bookmark_border_outlined,
              color: _baiViet.isBookmarked ? AppColors.primary : AppColors.textMuted,
            ),
            onPressed: () async {
              // Gọi API toggle bookmark thực
              await ApiService().toggleBookmark(_baiViet.id);
              setState(() {
                _baiViet = BaiViet(
                  id: _baiViet.id, title: _baiViet.title, content: _baiViet.content,
                  tacGia: _baiViet.tacGia, chuyenMuc: _baiViet.chuyenMuc, tags: _baiViet.tags,
                  luotXem: _baiViet.luotXem, luotBinhLuan: _baiViet.luotBinhLuan,
                  ngayTao: _baiViet.ngayTao, daGhim: _baiViet.daGhim, daKhoa: _baiViet.daKhoa,
                  daGiaiQuyet: _baiViet.daGiaiQuyet, upvotes: _baiViet.upvotes,
                  downvotes: _baiViet.downvotes, userVote: _baiViet.userVote,
                  isBookmarked: !_baiViet.isBookmarked,
                );
              });
            },
          ),
          IconButton(
            icon: const Icon(Icons.flag_outlined, color: AppColors.danger),
            onPressed: () => _showReportModal(),
            tooltip: 'Báo cáo vi phạm',
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              controller: _scrollCtrl,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildMainPost(),
                  const Padding(
                    padding: EdgeInsets.fromLTRB(16, 24, 16, 12),
                    child: Text(
                      'Bình luận',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
                    ),
                  ),
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: _comments.length,
                    itemBuilder: (context, index) {
                      return KhungBinhLuan(
                        comment: _comments[index],
                        isOwner: _comments[index].tacGia.id == context.read<XacThucProvider>().nguoiDungHienTai?.id,
                        onDelete: () => _deleteBinhLuan(_comments[index]),
                        onReply: () {
                          _commentCtrl.text = '@${_comments[index].tacGia.name} ';
                          FocusScope.of(context).requestFocus(FocusNode());
                        },
                        onVote: (vote) async {
                          final ok = await ApiService().voteComment(_comments[index].id, vote);
                          if (ok) {
                            // Tải lại bình luận để cập nhật score
                            final updatedComments = await ApiService().getComments(_baiViet.id);
                            setState(() => _comments = updatedComments);
                          }
                        },
                      );
                    },
                  ),
                  const SizedBox(height: 100),
                ],
              ),
            ),
          ),
          _buildCommentBar(),
        ],
      ),
    );
  }

  Widget _buildMainPost() {
    return Container(
      color: AppColors.surface,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Author Info
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundImage: NetworkImage(_baiViet.tacGia.avatarUrl ?? 'https://i.pravatar.cc/150?u=1'),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(_baiViet.tacGia.name, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                          const SizedBox(width: 4),
                          if (_baiViet.tacGia.roleBadge.isNotEmpty) _roleBadge(_baiViet.tacGia),
                        ],
                      ),
                      Text(
                        '${_baiViet.tacGia.reputation} uy tín • ${_formatDate(_baiViet.ngayTao)}',
                        style: const TextStyle(color: AppColors.textMuted, fontSize: 11),
                      ),
                    ],
                  ),
                ),
                _badge(_baiViet.chuyenMuc?.name ?? 'Chung', AppColors.primary),
              ],
            ),
          ),
          // Title & Content
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _baiViet.title,
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: AppColors.textPrimary, height: 1.3),
                ),
                const SizedBox(height: 12),
                Text(
                  _stripHtml(_baiViet.content),
                  style: const TextStyle(fontSize: 15, color: AppColors.textSecondary, height: 1.6),
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 6,
                  children: _baiViet.tags.map((t) => Text('#${t.name}', style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w600, fontSize: 13))).toList(),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const Divider(height: 1, color: AppColors.border),
          // Actions: Vote, Comment Count, Views
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              children: [
                // Nút Thích (Upvote)
                IconButton(
                  icon: Icon(
                    _baiViet.userVote == 1 ? Icons.thumb_up_rounded : Icons.thumb_up_off_alt_rounded,
                    color: _baiViet.userVote == 1 ? AppColors.primary : AppColors.textMuted,
                    size: 20,
                  ),
                  onPressed: () => _handleVote(_baiViet.userVote == 1 ? 0 : 1),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
                const SizedBox(width: 8),
                Text(
                  '${_baiViet.upvotes}',
                  style: TextStyle(
                    fontWeight: FontWeight.w700, 
                    color: _baiViet.userVote == 1 ? AppColors.primary : AppColors.textSecondary
                  ),
                ),
                const SizedBox(width: 16),
                // Nút Không thích (Downvote)
                IconButton(
                  icon: Icon(
                    _baiViet.userVote == -1 ? Icons.thumb_down_rounded : Icons.thumb_down_off_alt_rounded,
                    color: _baiViet.userVote == -1 ? AppColors.danger : AppColors.textMuted,
                    size: 20,
                  ),
                  onPressed: () => _handleVote(_baiViet.userVote == -1 ? 0 : -1),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
                const SizedBox(width: 8),
                Text(
                  '${_baiViet.downvotes}',
                  style: TextStyle(
                    fontWeight: FontWeight.w700, 
                    color: _baiViet.userVote == -1 ? AppColors.danger : AppColors.textSecondary
                  ),
                ),
                const SizedBox(width: 20),
                // Lượt bình luận
                const Icon(Icons.chat_bubble_outline, size: 18, color: AppColors.textMuted),
                const SizedBox(width: 6),
                Text('${_baiViet.luotBinhLuan}', style: const TextStyle(color: AppColors.textMuted, fontWeight: FontWeight.w600, fontSize: 13)),
                const SizedBox(width: 20),
                // Lượt xem
                const Icon(Icons.remove_red_eye_outlined, size: 18, color: AppColors.textMuted),
                const SizedBox(width: 6),
                Text('${_baiViet.luotXem}', style: const TextStyle(color: AppColors.textMuted, fontWeight: FontWeight.w600, fontSize: 13)),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.share_outlined, size: 18, color: AppColors.textMuted),
                  onPressed: () async {
                    await Clipboard.setData(ClipboardData(text: 'https://diendan.app/post/${_baiViet.id}'));
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Đã sao chép liên kết chia sẻ!'), backgroundColor: AppColors.success),
                      );
                    }
                  },
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: AppColors.border),
        ],
      ),
    );
  }

  Widget _buildCommentBar() {
    return Container(
      padding: EdgeInsets.only(left: 14, right: 14, top: 10, bottom: 10 + MediaQuery.of(context).viewInsets.bottom),
      decoration: const BoxDecoration(color: AppColors.surface, border: Border(top: BorderSide(color: AppColors.border))),
      child: _daDangNhap
          ? Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _commentCtrl,
                    decoration: InputDecoration(
                      hintText: 'Thêm bình luận của bạn...',
                      filled: true,
                      fillColor: AppColors.background,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: BorderSide.none),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  icon: const Icon(Icons.send_rounded, color: AppColors.primary),
                  onPressed: _submitBinhLuan,
                ),
              ],
            )
          : PrimaryButton(label: 'Đăng nhập để bình luận', onPressed: () {}),
    );
  }

  Widget _roleBadge(NguoiDung user) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
      decoration: BoxDecoration(color: AppColors.primary.withOpacity(0.1), borderRadius: BorderRadius.circular(4)),
      child: Text(user.roleBadge, style: const TextStyle(fontSize: 8, fontWeight: FontWeight.w800, color: AppColors.primary)),
    );
  }

  Widget _badge(String text, Color color) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
        child: Text(text, style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w700)),
      );

  String _formatDate(DateTime dt) => '${dt.day}/${dt.month}/${dt.year}';

  String _stripHtml(String html) => html.replaceAll(RegExp(r'<[^>]+>'), '').trim();

  void _showReportModal() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) {
        final reasons = ['Spam / Quảng cáo', 'Ngôn từ đả kích / Thù ghét', 'Nội dung sai sự thật', 'Lý do khác'];
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Báo cáo bài viết', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
                const SizedBox(height: 12),
                const Text('Chọn lý do báo cáo:', style: TextStyle(color: AppColors.textSecondary)),
                const SizedBox(height: 8),
                ...reasons.map((reason) => ListTile(
                      title: Text(reason, style: const TextStyle(fontWeight: FontWeight.w500)),
                      trailing: const Icon(Icons.arrow_forward_ios, size: 14),
                      onTap: () async {
                        Navigator.pop(ctx);
                        // Call API
                        await ApiService().submitReport(_baiViet.id, reason);
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Đã gửi báo cáo: "$reason". Cảm ơn bạn!'), backgroundColor: AppColors.primary),
                          );
                        }
                      },
                    )),
              ],
            ),
          ),
        );
      },
    );
  }
}
