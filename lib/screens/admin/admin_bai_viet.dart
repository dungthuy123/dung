import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../theme/app_theme.dart';
import '../../providers/du_lieu_provider.dart';
import '../../services/api_service.dart';
import '../../models/mo_hinh.dart';

class AdminBaiViet extends StatefulWidget {
  const AdminBaiViet({super.key});

  @override
  State<AdminBaiViet> createState() => _AdminBaiVietState();
}

class _AdminBaiVietState extends State<AdminBaiViet> {
  @override
  void initState() {
    super.initState();
    // Đảm bảo dữ liệu được tải
    Future.microtask(() => context.read<DuLieuProvider>().taiDanhSachBaiViet());
  }

  @override
  Widget build(BuildContext context) {
    final posts = context.watch<DuLieuProvider>().danhSachBaiViet;
    final isLoading = context.watch<DuLieuProvider>().dangTaiBaiViet;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.all(24),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Danh sách bài viết (${posts.length})',
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  IconButton(
                    icon: const Icon(Icons.refresh, color: AppColors.primary),
                    onPressed: () => context.read<DuLieuProvider>().taiDanhSachBaiViet(),
                    tooltip: 'Tải lại',
                  ),
                ],
              ),
            ),
            const Divider(height: 1, color: AppColors.border),
            if (isLoading)
              const Padding(
                padding: EdgeInsets.all(40),
                child: Center(child: CircularProgressIndicator()),
              )
            else
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: DataTable(
                  columnSpacing: 30,
                  headingRowHeight: 56,
                  dataRowMinHeight: 80,
                  dataRowMaxHeight: 80,
                  headingTextStyle: const TextStyle(
                    color: AppColors.textSecondary, fontWeight: FontWeight.bold, fontSize: 12,
                  ),
                  columns: const [
                    DataColumn(label: Text('CHỦ ĐỀ')),
                    DataColumn(label: Text('TÁC GIẢ')),
                    DataColumn(label: Text('CHUYÊN MỤC')),
                    DataColumn(label: Text('THAO TÁC')),
                  ],
                  rows: posts.map((post) {
                    return DataRow(cells: [
                      DataCell(
                        SizedBox(
                          width: 400,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Row(
                                children: [
                                  if (post.daGhim) ...[
                                    const Icon(Icons.push_pin, size: 16, color: Colors.orange),
                                    const SizedBox(width: 4),
                                  ],
                                  Expanded(
                                    child: Text(post.title,
                                      style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w600, fontSize: 14),
                                      maxLines: 1, overflow: TextOverflow.ellipsis),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text('${post.luotXem} lượt xem • ${post.luotBinhLuan} bình luận',
                                  style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                            ],
                          ),
                        ),
                      ),
                      DataCell(Text(post.tacGia.name, style: const TextStyle(fontWeight: FontWeight.w500))),
                      DataCell(
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(post.chuyenMuc?.name ?? 'Chung',
                              style: const TextStyle(fontSize: 11, color: AppColors.primary, fontWeight: FontWeight.bold)),
                        ),
                      ),
                      DataCell(
                        ElevatedButton.icon(
                          onPressed: () => _confirmDelete(post),
                          icon: const Icon(Icons.delete_outline, size: 14),
                          label: const Text('Xoá'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red.withOpacity(0.1),
                            foregroundColor: Colors.red,
                            elevation: 0,
                            minimumSize: const Size(60, 32),
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                          ),
                        ),
                      ),
                    ]);
                  }).toList(),
                ),
              ),
          ],
        ),
      ),
    );
  }

  void _confirmDelete(BaiViet post) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Xác nhận xoá'),
        content: Text('Bạn có chắc chắn muốn xoá bài viết "${post.title}"?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Hủy')),
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx);
              final ok = await ApiService().deletePost(post.id);
              if (ok && mounted) {
                context.read<DuLieuProvider>().taiDanhSachBaiViet();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Đã xoá bài viết'), backgroundColor: AppColors.success),
                );
              }
            },
            child: const Text('Xoá', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}
