import 'package:flutter/material.dart';
import '../models/mo_hinh.dart';
import '../theme/app_theme.dart';

// ──────────────────────────────────────────────────────
// App Header / AppBar
// ──────────────────────────────────────────────────────
class ForumAppBar extends StatelessWidget implements PreferredSizeWidget {
  final bool daDangNhap;
  final VoidCallback? onMenuTap;
  final VoidCallback? onSearchTap;
  final VoidCallback? onNotifTap;
  final VoidCallback? onProfileTap;
  final int notifCount;

  const ForumAppBar({
    super.key,
    required this.daDangNhap,
    this.onMenuTap,
    this.onSearchTap,
    this.onNotifTap,
    this.onProfileTap,
    this.notifCount = 0,
  });

  @override
  Size get preferredSize => const Size.fromHeight(60);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: AppColors.surface,
      elevation: 0,
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(1),
        child: Container(color: AppColors.border, height: 1),
      ),
      leading: IconButton(
        icon: const Icon(Icons.menu_rounded, color: AppColors.textPrimary),
        onPressed: onMenuTap ?? () => Scaffold.of(context).openDrawer(),
      ),
      title: RichText(
        text: const TextSpan(
          children: [
            TextSpan(
              text: 'Diendan',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 20,
                fontWeight: FontWeight.w800,
              ),
            ),
            TextSpan(
              text: 'AZ',
              style: TextStyle(
                color: AppColors.primary,
                fontSize: 20,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.search_rounded, color: AppColors.textSecondary),
          onPressed: onSearchTap,
        ),
        if (daDangNhap) ...[
          Stack(
            children: [
              IconButton(
                icon: const Icon(Icons.notifications_outlined, color: AppColors.textSecondary),
                onPressed: onNotifTap,
              ),
              if (notifCount > 0)
                Positioned(
                  top: 10,
                  right: 10,
                  child: Container(
                    padding: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      color: AppColors.danger,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    constraints: const BoxConstraints(
                      minWidth: 12,
                      minHeight: 12,
                    ),
                    child: Text(
                      '$notifCount',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 8,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
            ],
          ),
          GestureDetector(
            onTap: onProfileTap,
            child: Container(
              margin: const EdgeInsets.only(right: 12, left: 4),
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.primary, AppColors.purple],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(18),
                image: const DecorationImage(
                  image: NetworkImage('https://i.pravatar.cc/150?u=1'),
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ),
        ] else ...[
          TextButton(
            onPressed: onProfileTap,
            child: const Text('Đăng nhập',
                style: TextStyle(
                    color: AppColors.primary, fontWeight: FontWeight.w700)),
          ),
          const SizedBox(width: 4),
        ],
      ],
    );
  }
}

// ──────────────────────────────────────────────────────
// BaiViet Card
// ──────────────────────────────────────────────────────
class TheBaiViet extends StatelessWidget {
  final BaiViet baiViet;
  final VoidCallback? onTap;
  final Function(int)? onVote;

  const TheBaiViet({super.key, required this.baiViet, this.onTap, this.onVote});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: baiViet.daGhim
              ? const Color(0xFFF5F3FF) // indigo-50
              : AppColors.surface,
          border: Border.all(
              color: baiViet.daGhim
                  ? const Color(0xFFC7D2FE)
                  : AppColors.border),
          borderRadius: BorderRadius.circular(16),
        ),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Voting Column
              Container(
                width: 40,
                decoration: BoxDecoration(
                  color: AppColors.background.withOpacity(0.5),
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(16),
                    bottomLeft: Radius.circular(16),
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton(
                      icon: Icon(
                        baiViet.userVote == 1 ? Icons.favorite : Icons.favorite_border,
                        size: 20,
                        color: baiViet.userVote == 1 ? AppColors.danger : AppColors.textMuted,
                      ),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                      onPressed: () => onVote?.call(baiViet.userVote == 1 ? 0 : 1),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${baiViet.upvotes}',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: baiViet.userVote == 1 ? AppColors.danger : AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header Row
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 10,
                            backgroundImage: NetworkImage(baiViet.tacGia.avatarUrl ?? 'https://i.pravatar.cc/150?u=${baiViet.tacGia.id}'),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            baiViet.tacGia.name,
                            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.textSecondary),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '• ${_timeAgo(baiViet.ngayTao)}',
                            style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
                          ),
                          const Spacer(),
                          if (baiViet.daGhim) const Icon(Icons.push_pin_rounded, size: 14, color: AppColors.primary),
                        ],
                      ),
                      const SizedBox(height: 8),
                      // Title
                      Text(
                        baiViet.title,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                          height: 1.3,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 6),
                      // Tags & Category
                      Wrap(
                        spacing: 4,
                        runSpacing: 4,
                        children: [
                          if (baiViet.chuyenMuc != null) _categoryBadge(baiViet.chuyenMuc!),
                          ...baiViet.tags.map((t) => _buildThePhanLoai(t)),
                        ],
                      ),
                      const SizedBox(height: 10),
                      // Footer
                      Row(
                        children: [
                          const Icon(Icons.chat_bubble_outline, size: 14, color: AppColors.textMuted),
                          const SizedBox(width: 4),
                          Text('${baiViet.luotBinhLuan}', style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
                          const SizedBox(width: 12),
                          const Icon(Icons.remove_red_eye_outlined, size: 14, color: AppColors.textMuted),
                          const SizedBox(width: 4),
                          Text(_formatCount(baiViet.luotXem), style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
                          const Spacer(),
                          Icon(
                            baiViet.isBookmarked ? Icons.bookmark : Icons.bookmark_border,
                            size: 18,
                            color: baiViet.isBookmarked ? AppColors.primary : AppColors.textMuted,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _categoryBadge(ChuyenMuc cat) {
    Color color;
    try {
      color = Color(int.parse(cat.color.replaceFirst('#', '0xFF')));
    } catch (_) {
      color = AppColors.primary;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Text(cat.name,
          style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.w700)),
    );
  }

  Widget _buildThePhanLoai(ThePhanLoai tag) {
    return Text(
      '#${tag.name}',
      style: const TextStyle(color: AppColors.primary, fontSize: 10, fontWeight: FontWeight.w600),
    );
  }

  String _timeAgo(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 60) return '${diff.inMinutes}p';
    if (diff.inHours < 24) return '${diff.inHours}g';
    return '${diff.inDays}n';
  }

  String _formatCount(int n) {
    if (n >= 1000) return '${(n / 1000).toStringAsFixed(1)}k';
    return '$n';
  }
}

// ──────────────────────────────────────────────────────
// Category Card (sidebar)
// ──────────────────────────────────────────────────────
class ChuyenMucListTile extends StatelessWidget {
  final ChuyenMuc chuyenMuc;
  final VoidCallback? onTap;

  const ChuyenMucListTile({super.key, required this.chuyenMuc, this.onTap});

  @override
  Widget build(BuildContext context) {
    Color dotColor;
    try {
      dotColor = Color(int.parse(chuyenMuc.color.replaceFirst('#', '0xFF')));
    } catch (_) {
      dotColor = AppColors.primary;
    }
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(
          children: [
            Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                  color: dotColor, borderRadius: BorderRadius.circular(5)),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                chuyenMuc.name,
                style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textSecondary),
              ),
            ),
            Text(
              '${chuyenMuc.soBaiViet}',
              style: const TextStyle(
                  fontSize: 12, color: AppColors.textMuted, fontWeight: FontWeight.w500),
            ),
          ],
        ),
      ),
    );
  }
}

// ──────────────────────────────────────────────────────
// Comment Card
// ──────────────────────────────────────────────────────
class KhungBinhLuan extends StatelessWidget {
  final BinhLuan comment;
  final bool isOwner;
  final VoidCallback? onDelete;
  final VoidCallback? onReply;
  final Function(int)? onVote;
  final int depth;

  const KhungBinhLuan({
    super.key,
    required this.comment,
    this.isOwner = false,
    this.onDelete,
    this.onReply,
    this.onVote,
    this.depth = 0,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          margin: EdgeInsets.only(left: depth * 16.0),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.surface,
            border: Border(
              left: depth > 0 ? const BorderSide(color: AppColors.border, width: 2) : BorderSide.none,
              bottom: const BorderSide(color: AppColors.border, width: 0.5),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 14,
                    backgroundImage: NetworkImage(comment.tacGia.avatarUrl ?? 'https://i.pravatar.cc/150?u=${comment.tacGia.id}'),
                  ),
                  const SizedBox(width: 8),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            comment.tacGia.name,
                            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
                          ),
                          if (comment.tacGia.roleBadge.isNotEmpty) ...[
                            const SizedBox(width: 4),
                            _roleBadge(comment.tacGia),
                          ],
                        ],
                      ),
                      Text(
                        _timeAgo(comment.ngayTao),
                        style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
                      ),
                    ],
                  ),
                  const Spacer(),
                  if (isOwner)
                    PopupMenuButton<String>(
                      icon: const Icon(Icons.more_horiz, size: 18),
                      onSelected: (value) {
                        if (value == 'delete') onDelete?.call();
                      },
                      itemBuilder: (context) => [
                        const PopupMenuItem(
                          value: 'delete',
                          child: Row(
                            children: [
                              Icon(Icons.delete_outline, size: 18, color: AppColors.danger),
                              SizedBox(width: 8),
                              Text('Xóa bình luận'),
                            ],
                          ),
                        ),
                      ],
                    ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                comment.content,
                style: const TextStyle(fontSize: 14, color: AppColors.textSecondary, height: 1.5),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  _voteActions(),
                  const SizedBox(width: 16),
                  GestureDetector(
                    onTap: onReply,
                    child: const Row(
                      children: [
                        Icon(Icons.reply_rounded, size: 16, color: AppColors.textMuted),
                        SizedBox(width: 4),
                        Text('Trả lời', style: TextStyle(fontSize: 12, color: AppColors.textMuted, fontWeight: FontWeight.w600)),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        if (comment.replies.isNotEmpty)
          ...comment.replies.map((reply) => KhungBinhLuan(
                comment: reply,
                depth: depth + 1,
                onReply: onReply,
                onVote: onVote,
              )),
      ],
    );
  }

  Widget _voteActions() {
    return Row(
      children: [
        GestureDetector(
          onTap: () => onVote?.call(comment.userVote == 1 ? 0 : 1),
          child: Icon(
            comment.userVote == 1 ? Icons.favorite : Icons.favorite_border,
            size: 18,
            color: comment.userVote == 1 ? AppColors.danger : AppColors.textMuted,
          ),
        ),
        const SizedBox(width: 4),
        Text(
          '${comment.upvotes}',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: comment.userVote == 1 ? AppColors.danger : AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _roleBadge(NguoiDung user) {
    final isAdmin = user.role == 'quan_tri';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
      decoration: BoxDecoration(
        color: isAdmin ? const Color(0xFFEEF2FF) : const Color(0xFFD1FAE5),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        user.roleBadge,
        style: TextStyle(
          fontSize: 8,
          fontWeight: FontWeight.w800,
          color: isAdmin ? AppColors.primary : AppColors.success,
        ),
      ),
    );
  }

  String _timeAgo(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 60) return '${diff.inMinutes}p';
    if (diff.inHours < 24) return '${diff.inHours}g';
    return '${diff.inDays}n';
  }
}

// ──────────────────────────────────────────────────────
// Notification Item
// ──────────────────────────────────────────────────────
class TheThongBao extends StatelessWidget {
  final ThongBao thongBao;
  final VoidCallback? onTap;

  const TheThongBao({super.key, required this.thongBao, this.onTap});

  @override
  Widget build(BuildContext context) {
    IconData iconData;
    Color iconColor;
    switch (thongBao.type) {
      case NotificationType.reply:
        iconData = Icons.reply_rounded;
        iconColor = AppColors.primary;
        break;
      case NotificationType.upvote:
        iconData = Icons.thumb_up_rounded;
        iconColor = Colors.orange;
        break;
      case NotificationType.mention:
        iconData = Icons.alternate_email_rounded;
        iconColor = AppColors.purple;
        break;
      case NotificationType.system:
        iconData = Icons.info_rounded;
        iconColor = AppColors.success;
        break;
    }

    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        color: thongBao.isRead ? Colors.transparent : AppColors.primary.withOpacity(0.05),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: iconColor.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(iconData, size: 20, color: iconColor),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    thongBao.title,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: thongBao.isRead ? FontWeight.w600 : FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    thongBao.body,
                    style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _timeAgo(thongBao.createdAt),
                    style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
                  ),
                ],
              ),
            ),
            if (!thongBao.isRead)
              Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
              ),
          ],
        ),
      ),
    );
  }

  String _timeAgo(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 60) return '${diff.inMinutes}p trước';
    if (diff.inHours < 24) return '${diff.inHours}g trước';
    return '${diff.inDays}n trước';
  }
}

// ──────────────────────────────────────────────────────
// Section Card Container
// ──────────────────────────────────────────────────────
class SectionCard extends StatelessWidget {
  final String title;
  final Widget? titleIcon;
  final Widget child;
  final EdgeInsets? padding;

  const SectionCard({
    super.key,
    required this.title,
    required this.child,
    this.titleIcon,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
            child: Row(
              children: [
                if (titleIcon != null) ...[titleIcon!, const SizedBox(width: 8)],
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: padding ?? const EdgeInsets.fromLTRB(8, 0, 8, 8),
            child: child,
          ),
        ],
      ),
    );
  }
}

// ──────────────────────────────────────────────────────
// Sort Filter Tab Bar
// ──────────────────────────────────────────────────────
class SortTabBar extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onChanged;

  const SortTabBar(
      {super.key, required this.selectedIndex, required this.onChanged});

  static const List<String> _tabs = ['🕐 Mới nhất', '🔥 Xu hướng', '💬 Hỏi đáp'];

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: List.generate(_tabs.length, (i) {
          final active = selectedIndex == i;
          return GestureDetector(
            onTap: () => onChanged(i),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: active ? AppColors.primary : Colors.transparent,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                _tabs[i],
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: active ? Colors.white : AppColors.textMuted,
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}

// ──────────────────────────────────────────────────────
// Primary Button
// ──────────────────────────────────────────────────────
class PrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final IconData? icon;

  const PrimaryButton({
    super.key,
    required this.label,
    this.onPressed,
    this.isLoading = false,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        child: isLoading
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                    color: Colors.white, strokeWidth: 2))
            : Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (icon != null) ...[
                    Icon(icon, size: 18),
                    const SizedBox(width: 8),
                  ],
                  Text(label),
                ],
              ),
      ),
    );
  }
}
