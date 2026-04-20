import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../theme/app_theme.dart';
import '../../providers/du_lieu_provider.dart';
import '../../models/mo_hinh.dart';

class AdminChuyenMuc extends StatefulWidget {
  const AdminChuyenMuc({super.key});

  @override
  State<AdminChuyenMuc> createState() => _AdminChuyenMucState();
}

class _AdminChuyenMucState extends State<AdminChuyenMuc> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => context.read<DuLieuProvider>().taiDanhSachChuyenMuc());
  }

  Color _parseColor(String hex) {
    try {
      return Color(int.parse(hex.replaceFirst('#', '0xFF')));
    } catch (_) {
      return AppColors.primary;
    }
  }

  @override
  Widget build(BuildContext context) {
    final categories = context.watch<DuLieuProvider>().danhSachChuyenMuc;
    final isLoading = context.watch<DuLieuProvider>().dangTaiChuyenMuc;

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
              child: Text('Danh sách chuyên mục (${categories.length})',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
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
                  columnSpacing: 40,
                  headingRowHeight: 56,
                  dataRowMinHeight: 70,
                  dataRowMaxHeight: 70,
                  headingTextStyle: const TextStyle(
                    color: AppColors.textSecondary, fontWeight: FontWeight.bold, fontSize: 12,
                  ),
                  columns: const [
                    DataColumn(label: Text('#')),
                    DataColumn(label: Text('TÊN CHUYÊN MỤC')),
                    DataColumn(label: Text('MÀU SẮC')),
                    DataColumn(label: Text('SỐ BÀI VIẾT')),
                  ],
                  rows: categories.asMap().entries.map((entry) {
                    final idx = entry.key;
                    final cat = entry.value;
                    final color = _parseColor(cat.color);
                    return DataRow(cells: [
                      DataCell(Text('${idx + 1}', style: const TextStyle(fontWeight: FontWeight.w500))),
                      DataCell(
                        Row(children: [
                          Container(
                            width: 10, height: 10,
                            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                          ),
                          const SizedBox(width: 12),
                          Text(cat.name, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                        ]),
                      ),
                      DataCell(
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: color.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(cat.color, style: TextStyle(fontSize: 11, color: color, fontWeight: FontWeight.bold)),
                        ),
                      ),
                      DataCell(
                        Text('${cat.soBaiViet}', style: const TextStyle(fontWeight: FontWeight.w500)),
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
}
