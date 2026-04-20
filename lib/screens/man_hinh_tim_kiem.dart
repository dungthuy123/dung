import 'package:flutter/material.dart';
import '../models/mo_hinh.dart';
import '../theme/app_theme.dart';
import '../widgets/widgets.dart';
import 'man_hinh_chi_tiet_bai.dart';
import 'package:provider/provider.dart';
import '../providers/du_lieu_provider.dart';

class ManHinhTimKiem extends StatefulWidget {
  const ManHinhTimKiem({super.key});

  @override
  State<ManHinhTimKiem> createState() => _ManHinhTimKiemState();
}
class _ManHinhTimKiemState extends State<ManHinhTimKiem> {
  final _searchCtrl = TextEditingController();
  String _query = '';
  String? _selectedCategoryId;

  bool _isSearching = false;
  List<BaiViet> _searchResults = [];

  void _performSearch(String query) async {
    setState(() {
      _query = query;
      if (query.isEmpty && _selectedCategoryId == null) {
        _searchResults = [];
        return;
      }
      _isSearching = true;
    });

    // Gọi API tìm kiếm server-side thực
    final results = await context.read<DuLieuProvider>().timKiemBaiViet(query);
    
    if (mounted) {
      setState(() {
        _searchResults = results.where((t) {
          return _selectedCategoryId == null || t.chuyenMuc?.id == _selectedCategoryId;
        }).toList();
        _isSearching = false;
      });
    }
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final danhSachChuyenMuc = context.watch<DuLieuProvider>().danhSachChuyenMuc;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(color: AppColors.border, height: 1),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded,
              color: AppColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        title: TextField(
          controller: _searchCtrl,
          autofocus: true,
          style: const TextStyle(
              fontSize: 14, color: AppColors.textPrimary),
          decoration: const InputDecoration(
            hintText: 'Tìm kiếm bài viết, chủ đề...',
            border: InputBorder.none,
            hintStyle:
                TextStyle(color: AppColors.textMuted, fontSize: 14),
            contentPadding: EdgeInsets.zero,
          ),
          onChanged: _performSearch,
        ),
        actions: [
          if (_query.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.close, color: AppColors.textMuted),
              onPressed: () {
                _searchCtrl.clear();
                _performSearch('');
              },
            ),
        ],
      ),
      body: Column(
        children: [
          // Category filter chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Row(
              children: [
                _filterChip(null, 'Tất cả'),
                ...danhSachChuyenMuc
                    .map((c) => _filterChip(c.id, c.name)),
              ],
            ),
          ),
          const Divider(height: 1),
          // Results
          Expanded(
            child: _isSearching
                ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
                : _query.isEmpty && _selectedCategoryId == null
                    ? _buildEmptySearch()
                    : _searchResults.isEmpty
                        ? _buildNoResults()
                        : ListView.separated(
                            padding: const EdgeInsets.all(14),
                            itemCount: _searchResults.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(height: 10),
                            itemBuilder: (_, i) => TheBaiViet(
                              baiViet: _searchResults[i],
                              onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (_) => ManHinhChiTietBai(
                                        baiViet: _searchResults[i])),
                              ),
                            ),
                          ),
          ),
        ],
      ),
    );
  }

  Widget _filterChip(String? id, String label) {
    final active = _selectedCategoryId == id;
    return GestureDetector(
      onTap: () {
        setState(() => _selectedCategoryId = id);
        _performSearch(_query);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(right: 6),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: active ? AppColors.primary : AppColors.surface,
          border: Border.all(color: active ? AppColors.primary : AppColors.border),
          borderRadius: BorderRadius.circular(100),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: active ? Colors.white : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }

  Widget _buildEmptySearch() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: const Color(0xFFEEF2FF),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Icon(Icons.search_rounded,
                size: 40, color: AppColors.primary),
          ),
          const SizedBox(height: 16),
          const Text(
            'Tìm kiếm bài viết',
            style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary),
          ),
          const SizedBox(height: 6),
          const Text(
            'Nhập từ khóa để tìm kiếm\nbài viết, chủ đề bạn quan tâm',
            style: TextStyle(
                fontSize: 13, color: AppColors.textMuted, height: 1.5),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          // Hot tags
          const Text('Tìm kiếm phổ biến:',
              style: TextStyle(
                  fontSize: 12,
                  color: AppColors.textMuted,
                  fontWeight: FontWeight.w600)),
          const SizedBox(height: 10),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 6,
            runSpacing: 6,
            children: ['flutter', 'laravel', 'python', 'javascript', 'docker']
                .map((tag) => GestureDetector(
                      onTap: () {
                        _searchCtrl.text = tag;
                        setState(() => _query = tag);
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEEF2FF),
                          borderRadius: BorderRadius.circular(100),
                        ),
                        child: Text('#$tag',
                            style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.primary,
                                fontWeight: FontWeight.w600)),
                      ),
                    ))
                .toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildNoResults() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.search_off_rounded,
              size: 48, color: AppColors.textMuted),
          const SizedBox(height: 12),
          Text(
            'Không tìm thấy kết quả cho "$_query"',
            style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 6),
          const Text(
            'Thử tìm với từ khóa khác',
            style: TextStyle(fontSize: 13, color: AppColors.textMuted),
          ),
        ],
      ),
    );
  }
}
