import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/mo_hinh.dart';
import '../theme/app_theme.dart';
import '../widgets/widgets.dart';
import '../providers/du_lieu_provider.dart';

class ManHinhTaoBai extends StatefulWidget {
  final BaiViet? editBaiViet; // null = tao moi, non-null = chinh sua
  const ManHinhTaoBai({super.key, this.editBaiViet});

  @override
  State<ManHinhTaoBai> createState() => _ManHinhTaoBaiState();
}

class _ManHinhTaoBaiState extends State<ManHinhTaoBai> {
  final _titleCtrl = TextEditingController();
  final _contentCtrl = TextEditingController();
  ChuyenMuc? _selectedCategory;
  final List<String> _tags = [];
  final _tagCtrl = TextEditingController();
  bool _loading = false;

  bool get _isEdit => widget.editBaiViet != null;

  @override
  void initState() {
    super.initState();
    if (_isEdit) {
      _titleCtrl.text = widget.editBaiViet!.title;
      _contentCtrl.text =
          widget.editBaiViet!.content.replaceAll(RegExp(r'<[^>]+>'), '').trim();
      _selectedCategory = widget.editBaiViet!.chuyenMuc;
    } else {
      // Phục hồi bản nháp từ SharedPreferences (giữ lại khi tắt app)
      _loadDraft();
    }
  }

  Future<void> _loadDraft() async {
    final prefs = await SharedPreferences.getInstance();
    final title = prefs.getString('draft_title');
    final content = prefs.getString('draft_content');
    if (title != null && title.isNotEmpty) _titleCtrl.text = title;
    if (content != null && content.isNotEmpty) _contentCtrl.text = content;
  }

  Future<void> _saveDraft() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('draft_title', _titleCtrl.text);
    await prefs.setString('draft_content', _contentCtrl.text);
  }

  Future<void> _clearDraft() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('draft_title');
    await prefs.remove('draft_content');
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _contentCtrl.dispose();
    _tagCtrl.dispose();
    super.dispose();
  }

  void _submit() async {
    if (_titleCtrl.text.trim().isEmpty || _contentCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Vui lòng điền đầy đủ tiêu đề và nội dung'),
          backgroundColor: AppColors.danger,
        ),
      );
      return;
    }
    setState(() => _loading = true);
    
    // Gọi API tạo bài viết thực qua Provider
    final success = await context.read<DuLieuProvider>().taoBaiVietMoi(
      _titleCtrl.text.trim(),
      _contentCtrl.text.trim(),
      _selectedCategory?.id ?? '',
    );
    
    if (!mounted) return;
    setState(() => _loading = false);
    
    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_isEdit ? 'Đã cập nhật bài viết!' : 'Đã đăng bài viết thành công!'),
          backgroundColor: AppColors.success,
        ),
      );
      if (!_isEdit) {
        await _clearDraft();
      }
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Đăng bài thất bại. Vui lòng thử lại!'),
          backgroundColor: AppColors.danger,
        ),
      );
    }
  }

  Future<bool> _onWillPop() async {
    if (_isEdit || (_titleCtrl.text.isEmpty && _contentCtrl.text.isEmpty)) return true;

    final shouldDraft = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Lưu nháp?'),
        content: const Text('Bạn có đang viết dở, bạn có muốn lưu nháp để tiếp tục sau không?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Bỏ qua', style: TextStyle(color: AppColors.danger)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
            child: const Text('Lưu nháp', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (shouldDraft == true) {
      await _saveDraft();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Đã lưu bản nháp')),
        );
      }
    } else if (shouldDraft == false) {
      await _clearDraft();
    }
    return true;
  }

  void _addThePhanLoai() {
    final tag = _tagCtrl.text.trim();
    if (tag.isNotEmpty && !_tags.contains(tag) && _tags.length < 5) {
      setState(() {
        _tags.add(tag);
        _tagCtrl.clear();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final danhSachChuyenMuc = context.watch<DuLieuProvider>().danhSachChuyenMuc;

    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) async {
        if (didPop) return;
        if (await _onWillPop()) {
          if (mounted) Navigator.pop(context);
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(color: AppColors.border, height: 1),
        ),
        leading: IconButton(
          icon: const Icon(Icons.close_rounded, color: AppColors.textPrimary),
          onPressed: () async {
            if (await _onWillPop()) {
              Navigator.pop(context);
            }
          },
        ),
        title: Text(
          _isEdit ? 'Chỉnh sửa bài viết' : 'Tạo bài viết mới',
          style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: ElevatedButton(
              onPressed: _loading ? null : _submit,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                elevation: 0,
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 0),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
                minimumSize: const Size(0, 36),
              ),
              child: _loading
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                          color: Colors.white, strokeWidth: 2))
                  : Text(
                      _isEdit ? 'Cập nhật' : 'Đăng bài',
                      style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: Colors.white),
                    ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Category selector
            _label('Chuyên mục *'),
            const SizedBox(height: 6),
            Container(
              decoration: BoxDecoration(
                color: AppColors.surface,
                border: Border.all(color: AppColors.border),
                borderRadius: BorderRadius.circular(12),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<ChuyenMuc?>(
                  value: _selectedCategory,
                  isExpanded: true,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  borderRadius: BorderRadius.circular(12),
                  hint: const Text('Chọn chuyên mục',
                      style: TextStyle(
                          color: AppColors.textMuted, fontSize: 14)),
                  items: [
                    const DropdownMenuItem<ChuyenMuc?>(
                        value: null,
                        child: Text('Chọn chuyên mục',
                            style: TextStyle(color: AppColors.textMuted))),
                    ...danhSachChuyenMuc.map((c) {
                      Color dotColor;
                      try {
                        dotColor = Color(
                            int.parse(c.color.replaceFirst('#', '0xFF')));
                      } catch (_) {
                        dotColor = AppColors.primary;
                      }
                      return DropdownMenuItem<ChuyenMuc?>(
                        value: c,
                        child: Row(
                          children: [
                            Container(
                              width: 10,
                              height: 10,
                              decoration: BoxDecoration(
                                color: dotColor,
                                borderRadius: BorderRadius.circular(5),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(c.name,
                                style: const TextStyle(
                                    fontSize: 14,
                                    color: AppColors.textSecondary)),
                          ],
                        ),
                      );
                    }),
                  ],
                  onChanged: (val) =>
                      setState(() => _selectedCategory = val),
                ),
              ),
            ),
            const SizedBox(height: 16),
            // Title
            _label('Tiêu đề *'),
            const SizedBox(height: 6),
            TextField(
              controller: _titleCtrl,
              maxLength: 200,
              style: const TextStyle(
                  fontSize: 15,
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w600),
              decoration: const InputDecoration(
                hintText: 'Tiêu đề bài viết của bạn...',
                counterStyle:
                    TextStyle(color: AppColors.textMuted, fontSize: 11),
              ),
            ),
            const SizedBox(height: 16),
            // Content
            _label('Nội dung *'),
            const SizedBox(height: 6),
            // Toolbar
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: const BoxDecoration(
                color: AppColors.background,
                border: Border(
                  top: BorderSide(color: AppColors.border),
                  left: BorderSide(color: AppColors.border),
                  right: BorderSide(color: AppColors.border),
                  bottom: BorderSide(color: AppColors.border),
                ),
                borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
              ),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _toolbarBtn('B', bold: true),
                    _toolbarBtn('I', italic: true),
                    _toolbarIcon(Icons.format_underline),
                    _toolbarIcon(Icons.format_list_bulleted),
                    _toolbarIcon(Icons.format_list_numbered),
                    _toolbarIcon(Icons.code),
                    _toolbarIcon(Icons.link),
                    _toolbarIcon(Icons.image_outlined),
                  ],
                ),
              ),
            ),
            TextField(
              controller: _contentCtrl,
              minLines: 10,
              maxLines: null,
              style: const TextStyle(
                  fontSize: 14,
                  color: AppColors.textSecondary,
                  height: 1.6),
              decoration: const InputDecoration(
                hintText:
                    'Viết nội dung bài viết của bạn ở đây...\n\nBạn có thể chia sẻ:\n• Câu hỏi cần giải đáp\n• Kinh nghiệm thực tế\n• Hướng dẫn & tài liệu',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.vertical(
                      bottom: Radius.circular(12)),
                  borderSide: BorderSide(color: AppColors.border),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.vertical(
                      bottom: Radius.circular(12)),
                  borderSide: BorderSide(color: AppColors.border),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.vertical(
                      bottom: Radius.circular(12)),
                  borderSide: BorderSide(color: AppColors.primary, width: 2),
                ),
                contentPadding: EdgeInsets.all(14),
              ),
            ),
            const SizedBox(height: 16),
            // Tags
            _label('Thẻ nhãn (tối đa 5)'),
            const SizedBox(height: 6),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _tagCtrl,
                    style: const TextStyle(
                        fontSize: 14, color: AppColors.textSecondary),
                    decoration: const InputDecoration(
                      hintText: 'Thêm tag... (nhấn Enter)',
                      prefixIcon: Icon(Icons.tag, size: 18,
                          color: AppColors.textMuted),
                    ),
                    onSubmitted: (_) => _addThePhanLoai(),
                  ),
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: _addThePhanLoai,
                  child: Container(
                    height: 48,
                    width: 48,
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.add, color: Colors.white),
                  ),
                ),
              ],
            ),
            if (_tags.isNotEmpty) ...[
              const SizedBox(height: 10),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: _tags
                    .map((tag) => Chip(
                          label: Text('#$tag',
                              style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.w600)),
                          deleteIcon: const Icon(Icons.close,
                              size: 14, color: AppColors.textMuted),
                          onDeleted: () =>
                              setState(() => _tags.remove(tag)),
                          backgroundColor: const Color(0xFFEEF2FF),
                          side: const BorderSide(
                              color: Color(0xFFC7D2FE)),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20)),
                          padding: EdgeInsets.zero,
                        ))
                    .toList(),
              ),
            ],
            const SizedBox(height: 28),
            // Submit
            PrimaryButton(
              label: _isEdit ? 'Cập nhật bài viết' : 'Đăng bài viết',
              onPressed: _submit,
              isLoading: _loading,
              icon: _isEdit ? Icons.save_outlined : Icons.send_rounded,
            ),
            const SizedBox(height: 8),
            const Center(
              child: Text(
                'Bài viết sẽ được kiểm duyệt trước khi hiển thị',
                style: TextStyle(fontSize: 11, color: AppColors.textMuted),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
      ),
    );
  }

  Widget _label(String text) => Text(
        text,
        style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: AppColors.textSecondary),
      );

  Widget _toolbarBtn(String char,
      {bool bold = false, bool italic = false}) {
    return GestureDetector(
      onTap: () {},
      child: Container(
        width: 32,
        height: 32,
        margin: const EdgeInsets.only(right: 4),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: AppColors.border),
        ),
        child: Center(
          child: Text(
            char,
            style: TextStyle(
              fontWeight: bold ? FontWeight.w900 : FontWeight.w400,
              fontStyle: italic ? FontStyle.italic : FontStyle.normal,
              fontSize: 13,
              color: AppColors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }

  Widget _toolbarIcon(IconData icon) {
    return GestureDetector(
      onTap: () {},
      child: Container(
        width: 32,
        height: 32,
        margin: const EdgeInsets.only(right: 4),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: AppColors.border),
        ),
        child: Icon(icon, size: 15, color: AppColors.textMuted),
      ),
    );
  }
}
