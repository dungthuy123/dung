import 'package:flutter/material.dart';
import '../models/mo_hinh.dart';
import '../theme/app_theme.dart';
import '../widgets/widgets.dart';
import 'man_hinh_chi_tiet_bai.dart';
import 'package:provider/provider.dart';
import '../providers/du_lieu_provider.dart';

class ManHinhChuyenMuc extends StatefulWidget {
  final ChuyenMuc chuyenMuc;
  const ManHinhChuyenMuc({super.key, required this.chuyenMuc});

  @override
  State<ManHinhChuyenMuc> createState() => _ManHinhChuyenMucState();
}

class _ManHinhChuyenMucState extends State<ManHinhChuyenMuc> {
  int _sortIndex = 0;

  List<BaiViet> _getDanhSachBaiViet(List<BaiViet> danhSach) {
    final filtered = danhSach
        .where((t) => t.chuyenMuc?.id == widget.chuyenMuc.id)
        .toList();

    switch (_sortIndex) {
      case 1:
        return filtered..sort((a, b) => b.luotXem.compareTo(a.luotXem));
      default:
        return filtered..sort((a, b) => b.ngayTao.compareTo(a.ngayTao));
    }
  }

  @override
  Widget build(BuildContext context) {
    final cat = widget.chuyenMuc;
    Color catColor;
    try {
      catColor = Color(int.parse(cat.color.replaceFirst('#', '0xFF')));
    } catch (_) {
      catColor = AppColors.primary;
    }

    final _danhSachBaiViet = _getDanhSachBaiViet(context.watch<DuLieuProvider>().danhSachBaiViet);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: NestedScrollView(
        headerSliverBuilder: (_, __) => [
          SliverAppBar(
            expandedHeight: 140,
            pinned: true,
            backgroundColor: catColor,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
              onPressed: () => Navigator.pop(context),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      catColor,
                      catColor.withOpacity(0.7),
                    ],
                  ),
                ),
                padding: const EdgeInsets.fromLTRB(20, 80, 20, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(
                      cat.name,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      '${cat.soBaiViet} bài viết trong chuyên mục này',
                      style: TextStyle(
                          color: Colors.white.withOpacity(0.8),
                          fontSize: 13),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Sort tabs
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: SortTabBar(
                  selectedIndex: _sortIndex,
                  onChanged: (i) => setState(() => _sortIndex = i),
                ),
              ),
              const SizedBox(height: 12),
              // BaiViet count
              Text(
                '${_danhSachBaiViet.length} bài viết',
                style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textMuted,
                    fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 8),
              // Threads
              ..._danhSachBaiViet.map((t) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: TheBaiViet(
                      baiViet: t,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => ManHinhChiTietBai(baiViet: t)),
                      ),
                    ),
                  )),
            ],
          ),
        ),
      ),
    );
  }
}
