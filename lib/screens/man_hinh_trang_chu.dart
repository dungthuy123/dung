import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/mo_hinh.dart';
import '../theme/app_theme.dart';
import '../widgets/widgets.dart';
import '../providers/xac_thuc_provider.dart';
import '../providers/du_lieu_provider.dart';
import 'man_hinh_chi_tiet_bai.dart';
import 'man_hinh_tao_bai.dart';
import 'man_hinh_chuyen_muc.dart';
import 'man_hinh_ho_so.dart';
import 'man_hinh_dang_nhap.dart';
import 'man_hinh_tim_kiem.dart';

class ManHinhTrangChu extends StatefulWidget {
  const ManHinhTrangChu({super.key});

  @override
  State<ManHinhTrangChu> createState() => _ManHinhTrangChuState();
}

class _ManHinhTrangChuState extends State<ManHinhTrangChu> {
  int _sortIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<DuLieuProvider>();
      provider.taiDanhSachBaiViet();
      provider.taiDanhSachChuyenMuc();
    });
  }

  List<BaiViet> _getFilteredThreads(List<BaiViet> danhSachBaiViet) {
    if (danhSachBaiViet.isEmpty) return [];
    
    switch (_sortIndex) {
      case 1: // Xu hướng: Sắp xếp theo Like + 10% Lượt xem
        return [...danhSachBaiViet]
          ..sort((a, b) {
            double scoreA = a.upvotes + (a.luotXem * 0.1);
            double scoreB = b.upvotes + (b.luotXem * 0.1);
            return scoreB.compareTo(scoreA);
          });
      case 2: // Hỏi đáp: Lọc chuyên mục có chữ "Hỏi đáp" hoặc tags
        return danhSachBaiViet.where((t) {
          final inCategory = t.chuyenMuc?.name.toLowerCase().contains('hỏi đáp') ?? false;
          final inTags = t.tags.any((tag) => tag.name.toLowerCase().contains('hỏi'));
          return inCategory || inTags;
        }).toList();
      default: // Mới nhất
        return [...danhSachBaiViet]
          ..sort((a, b) => b.ngayTao.compareTo(a.ngayTao));
    }
  }

  @override
  Widget build(BuildContext context) {
    // Sử dụng provider để lấy trạng thái toàn cục thay vì truyền parameter
    final authProvider = context.watch<XacThucProvider>();
    final dataProvider = context.watch<DuLieuProvider>();
    
    final bool _daDangNhap = authProvider.daDangNhap;
    final bool _dangTaiBaiViet = dataProvider.dangTaiBaiViet;
    final List<BaiViet> _danhSachBaiViet = dataProvider.danhSachBaiViet;
    final List<ChuyenMuc> _danhBaChuyenMuc = dataProvider.danhSachChuyenMuc;
    final List<BaiViet> _danhSachBaiLoc = _getFilteredThreads(_danhSachBaiViet);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: ForumAppBar(
        daDangNhap: _daDangNhap,
        onSearchTap: () => Navigator.push(
            context, MaterialPageRoute(builder: (_) => const ManHinhTimKiem())),
        onProfileTap: () {
          if (_daDangNhap) {
            Navigator.push(context,
                MaterialPageRoute(builder: (_) => const ManHinhHoSo()));
          } else {
            Navigator.push(context,
                MaterialPageRoute(builder: (_) => const ManHinhDangNhap()));
          }
        },
      ),
      drawer: _buildDrawer(_daDangNhap, _danhBaChuyenMuc),
      body: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: () async {
            // Future function để fetch lại từ Provider
            await context.read<DuLieuProvider>().taiDanhSachBaiViet();
            await context.read<DuLieuProvider>().taiDanhSachChuyenMuc();
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header row
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        Text(
                          'Thảo luận nổi bật',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'Khám phá các chủ đề đang được cộng đồng quan tâm',
                          style: TextStyle(
                              fontSize: 12, color: AppColors.textMuted),
                        ),
                      ],
                    ),
                  ),
                  if (_daDangNhap)
                    GestureDetector(
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const ManHinhTaoBai()),
                      ),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 10),
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(100),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primary.withOpacity(0.35),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: const Row(
                          children: [
                            Icon(Icons.add, color: Colors.white, size: 16),
                            SizedBox(width: 6),
                            Text(
                              'Tạo Bài Mới',
                              style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 14),
              // Sort tabs (Local state quản lý bởi setState)
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: SortTabBar(
                  selectedIndex: _sortIndex,
                  onChanged: (i) => setState(() => _sortIndex = i),
                ),
              ),
              const SizedBox(height: 14),
              
              // BaiViet list 
              if (_dangTaiBaiViet) 
                 const Center(child: Padding(
                   padding: EdgeInsets.all(40.0),
                   child: CircularProgressIndicator(color: AppColors.primary),
                 ))
              else if (_danhSachBaiLoc.isEmpty)
                 _buildEmptyState()
              else 
                 ..._danhSachBaiLoc.map((t) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: TheBaiViet(
                      baiViet: t,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ManHinhChiTietBai(baiViet: t),
                        ),
                      ),
                    ),
                  )),

              const SizedBox(height: 16),
              // Categories section (bottom on mobile)
              SectionCard(
                title: 'Chuyên mục',
                titleIcon: Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    color: const Color(0xFFEEF2FF),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Icon(Icons.grid_view_rounded,
                      size: 14, color: AppColors.primary),
                ),
                child: Column(
                  children: _danhBaChuyenMuc
                      .map((c) => ChuyenMucListTile(
                            chuyenMuc: c,
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) =>
                                      ManHinhChuyenMuc(chuyenMuc: c)),
                            ),
                          ))
                      .toList(),
                ),
              ),
              const SizedBox(height: 10),
              // Stats
              _buildStatsCard(_danhSachBaiViet.length, _danhBaChuyenMuc.length),
              if (!_daDangNhap) ...[
                const SizedBox(height: 10),
                _buildLoginCta(),
              ],
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
      floatingActionButton: _daDangNhap
          ? FloatingActionButton.extended(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ManHinhTaoBai()),
              ),
              backgroundColor: AppColors.primary,
              icon: const Icon(Icons.edit_outlined, color: Colors.white),
              label: const Text('Tạo bài',
                  style: TextStyle(
                      color: Colors.white, fontWeight: FontWeight.w700)),
            )
          : null,
    );
  }

  Widget _buildStatsCard(int threadCount, int categoryCount) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Thống kê cộng đồng',
              style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary)),
          const SizedBox(height: 12),
          Row(
            children: [
              _statItem(Icons.article_outlined, AppColors.primary,
                  'Tổng chủ đề', '$threadCount'),
              const SizedBox(width: 12),
              _statItem(Icons.grid_view_rounded, AppColors.purple,
                  'Chuyên mục', '$categoryCount'),
              const SizedBox(width: 12),
              _statItem(Icons.people_outline_rounded, AppColors.success,
                  'Thành viên', '1,234'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _statItem(IconData icon, Color color, String label, String count) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(height: 6),
            Text(count,
                style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary)),
            Text(label,
                style: const TextStyle(
                    fontSize: 10, color: AppColors.textMuted),
                textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }

  Widget _buildLoginCta() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          const Text('Tham gia cộng đồng',
              style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary)),
          const SizedBox(height: 4),
          const Text('Đăng ký để tạo bài viết và bình luận',
              style: TextStyle(fontSize: 12, color: AppColors.textMuted),
              textAlign: TextAlign.center),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const ManHinhDangNhap()),
                  ),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: AppColors.primary),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  child: const Text('Đăng nhập',
                      style: TextStyle(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w700)),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ElevatedButton(
                  onPressed: () {},
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    elevation: 0,
                  ),
                  child: const Text('Đăng ký',
                      style: TextStyle(
                          color: Colors.white, fontWeight: FontWeight.w700)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDrawer(bool _daDangNhap, List<ChuyenMuc> danhSachChuyenMuc) {
    return Drawer(
      backgroundColor: AppColors.surface,
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppColors.primary, AppColors.purple],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Center(
                      child: Text('D',
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.w900)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('DiendanAZ',
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.w800)),
                      Text('Cộng đồng lập trình',
                          style: TextStyle(
                              color: Colors.white70, fontSize: 12)),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            // Menu items
            _drawerItem(Icons.home_rounded, 'Trang chủ', true, () {
              Navigator.pop(context);
            }),
            _drawerItem(Icons.search_rounded, 'Tìm kiếm', false, () {
              Navigator.pop(context);
              Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const ManHinhTimKiem()));
            }),
            const Divider(indent: 16, endIndent: 16),
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 8, 16, 6),
              child: Text('CHUYÊN MỤC',
                  style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textMuted,
                      letterSpacing: 0.8)),
            ),
            ...danhSachChuyenMuc.map((c) {
              Color dotColor;
              try {
                dotColor = Color(int.parse(c.color.replaceFirst('#', '0xFF')));
              } catch (_) {
                dotColor = AppColors.primary;
              }

              // Gợi ý Icon dựa trên tên chuyên mục
              IconData categoryIcon = Icons.grid_view_rounded;
              final name = c.name.toLowerCase();
              if (name.contains('lập trình')) categoryIcon = Icons.code_rounded;
              if (name.contains('thiết kế') || name.contains('ui')) categoryIcon = Icons.palette_outlined;
              if (name.contains('mobile') || name.contains('di động')) categoryIcon = Icons.phone_android_rounded;
              if (name.contains('hỏi đáp')) categoryIcon = Icons.help_outline_rounded;
              if (name.contains('cloud') || name.contains('devops')) categoryIcon = Icons.cloud_queue_rounded;
              if (name.contains('ai') || name.contains('machine')) categoryIcon = Icons.psychology_outlined;
              if (name.contains('game')) categoryIcon = Icons.sports_esports_outlined;

              return ListTile(
                dense: true,
                leading: Icon(categoryIcon, size: 18, color: dotColor),
                title: Text(c.name,
                    style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w600)),
                trailing: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text('${c.soBaiViet}',
                      style: const TextStyle(
                          fontSize: 10, 
                          fontWeight: FontWeight.bold,
                          color: AppColors.textMuted)),
                ),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => ManHinhChuyenMuc(chuyenMuc: c)),
                  );
                },
              );
            }),
            const Spacer(),
            const Divider(),
            if (_daDangNhap)
              _drawerItem(Icons.person_outline_rounded, 'Hồ sơ của tôi',
                  false, () {
                Navigator.pop(context);
                Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const ManHinhHoSo()));
              })
            else
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    Navigator.push(context,
                        MaterialPageRoute(builder: (_) => const ManHinhDangNhap()));
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    minimumSize: const Size(double.infinity, 44),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                    elevation: 0,
                  ),
                  child: const Text('Đăng nhập',
                      style: TextStyle(
                          color: Colors.white, fontWeight: FontWeight.w700)),
                ),
              ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Widget _drawerItem(
      IconData icon, String label, bool active, VoidCallback onTap) {
    return ListTile(
      leading: Icon(icon,
          color: active ? AppColors.primary : AppColors.textMuted, size: 22),
      title: Text(
        label,
        style: TextStyle(
          fontSize: 14,
          fontWeight: active ? FontWeight.w700 : FontWeight.w500,
          color: active ? AppColors.primary : AppColors.textSecondary,
        ),
      ),
      tileColor: active
          ? AppColors.primary.withOpacity(0.08)
          : Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16),
      onTap: onTap,
    );
  }
  Widget _buildEmptyState() {
    String message = 'Chưa có bài viết nào ở đây';
    IconData icon = Icons.article_outlined;

    if (_sortIndex == 2) {
      message = 'Chưa có câu hỏi nào trong mục Hỏi đáp';
      icon = Icons.help_outline_rounded;
    } else if (_sortIndex == 1) {
      message = 'Chưa có bài viết nào đủ "Hot" để lên xu hướng';
      icon = Icons.whatshot_outlined;
    }

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 60),
        child: Column(
          children: [
            Icon(icon, size: 64, color: AppColors.textMuted.withOpacity(0.3)),
            const SizedBox(height: 16),
            Text(
              message,
              style: const TextStyle(color: AppColors.textMuted, fontSize: 14, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 8),
            const Text(
              'Hãy là người đầu tiên đăng bài nhé!',
              style: TextStyle(color: AppColors.textMuted, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}
