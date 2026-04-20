import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../theme/app_theme.dart';
import '../../providers/du_lieu_provider.dart';
import '../../services/api_service.dart';
import '../../models/mo_hinh.dart';

class AdminTongQuan extends StatefulWidget {
  const AdminTongQuan({super.key});

  @override
  State<AdminTongQuan> createState() => _AdminTongQuanState();
}

class _AdminTongQuanState extends State<AdminTongQuan> {
  List<NguoiDung> _users = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final users = await ApiService().getUsers();
    if (mounted) {
      setState(() {
        _users = users;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final posts = context.watch<DuLieuProvider>().danhSachBaiViet;
    final categories = context.watch<DuLieuProvider>().danhSachChuyenMuc;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Row of Stat Cards
          LayoutBuilder(
            builder: (context, constraints) {
              int columns = constraints.maxWidth > 800 ? 4 : (constraints.maxWidth > 500 ? 2 : 1);
              final width = (constraints.maxWidth - (columns - 1) * 20) / columns;
              return Wrap(
                spacing: 20,
                runSpacing: 20,
                children: [
                  StreamBuilder<int>(
                    stream: context.read<DuLieuProvider>().luongNguoiDungTrucTuyen(),
                    builder: (context, snapshot) {
                      final count = snapshot.data ?? 0;
                      return _buildStatCard(
                        title: 'Thành viên online',
                        value: count.toString(),
                        icon: Icons.people_outline,
                        iconColor: Colors.blue,
                        iconBg: Colors.blue.withOpacity(0.1),
                        width: width,
                      );
                    }
                  ),
                  _buildStatCard(
                    title: 'Tổng thành viên',
                    value: '${_users.length}',
                    icon: Icons.person_outline,
                    iconColor: Colors.teal,
                    iconBg: Colors.teal.withOpacity(0.1),
                    width: width,
                  ),
                  _buildStatCard(
                    title: 'Tổng bài viết',
                    value: '${posts.length}',
                    icon: Icons.article_outlined,
                    iconColor: AppColors.primary,
                    iconBg: AppColors.primary.withOpacity(0.1),
                    width: width,
                  ),
                  _buildStatCard(
                    title: 'Chuyên mục',
                    value: '${categories.length}',
                    icon: Icons.category_outlined,
                    iconColor: Colors.orange,
                    iconBg: Colors.orange.withOpacity(0.1),
                    width: width,
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 24),
          // Main Content Area
          LayoutBuilder(
            builder: (context, constraints) {
              bool isDesktop = constraints.maxWidth > 1000;
              if (isDesktop) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 7, child: _buildLatestPosts(posts)),
                    const SizedBox(width: 24),
                    Expanded(flex: 3, child: _buildNewUsers()),
                  ],
                );
              }
              return Column(
                children: [
                  _buildLatestPosts(posts),
                  const SizedBox(height: 24),
                  _buildNewUsers(),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard({
    required String title, required String value,
    required IconData icon, required Color iconColor,
    required Color iconBg, required double width,
  }) {
    return Container(
      width: width,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: iconBg, borderRadius: BorderRadius.circular(12)),
            child: Icon(icon, color: iconColor),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(title, style: const TextStyle(color: AppColors.textSecondary, fontSize: 13, fontWeight: FontWeight.w500)),
              Text(value, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLatestPosts(List<BaiViet> posts) {
    final latestPosts = posts.take(5).toList();
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Bài viết mới nhất', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          if (latestPosts.isEmpty)
            const Padding(
              padding: EdgeInsets.all(24),
              child: Center(child: Text('Chưa có bài viết nào', style: TextStyle(color: AppColors.textMuted))),
            )
          else
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                headingTextStyle: const TextStyle(color: AppColors.textSecondary, fontWeight: FontWeight.bold, fontSize: 12),
                columns: const [
                  DataColumn(label: Text('TIÊU ĐỀ')),
                  DataColumn(label: Text('TÁC GIẢ')),
                  DataColumn(label: Text('CHUYÊN MỤC')),
                ],
                rows: latestPosts.map((post) {
                  return DataRow(cells: [
                    DataCell(SizedBox(
                      width: 350,
                      child: Text(post.title, style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w500), maxLines: 1, overflow: TextOverflow.ellipsis),
                    )),
                    DataCell(Text(post.tacGia.name, style: const TextStyle(color: AppColors.textSecondary))),
                    DataCell(Text(post.chuyenMuc?.name ?? 'Chung', style: const TextStyle(color: AppColors.textMuted))),
                  ]);
                }).toList(),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildNewUsers() {
    final newUsers = _users.take(5).toList();
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Thành viên mới', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          if (_isLoading)
            const Center(child: CircularProgressIndicator())
          else if (newUsers.isEmpty)
            const Center(child: Text('Chưa có thành viên', style: TextStyle(color: AppColors.textMuted)))
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: newUsers.length,
              separatorBuilder: (_, __) => const Divider(height: 24, color: AppColors.border),
              itemBuilder: (context, index) {
                final user = newUsers[index];
                return Row(
                  children: [
                    Container(
                      width: 40, height: 40,
                      decoration: const BoxDecoration(color: AppColors.primaryLight, shape: BoxShape.circle),
                      child: Center(child: Text(user.name.isNotEmpty ? user.name[0].toUpperCase() : '?', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(user.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                          Text(user.email, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                        ],
                      ),
                    ),
                    if (user.roleBadge.isNotEmpty)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(color: Colors.blue.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
                        child: Text(user.roleBadge, style: const TextStyle(color: Colors.blue, fontSize: 11, fontWeight: FontWeight.bold)),
                      ),
                  ],
                );
              },
            ),
        ],
      ),
    );
  }
}
