import 'package:flutter/material.dart';
import '../models/mo_hinh.dart';
import '../theme/app_theme.dart';
import '../widgets/widgets.dart';
import '../services/api_service.dart';

class ManHinhThongBao extends StatefulWidget {
  const ManHinhThongBao({super.key});

  @override
  State<ManHinhThongBao> createState() => _ManHinhThongBaoState();
}

class _ManHinhThongBaoState extends State<ManHinhThongBao> {
  List<ThongBao> _dsThongBao = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadNotifications();
  }

  Future<void> _loadNotifications() async {
    final result = await ApiService().getNotifications();
    if (mounted) {
      setState(() {
        _dsThongBao = result;
        _isLoading = false;
      });
    }
  }

  void _markAllRead() async {
    await ApiService().markNotificationsRead();
    setState(() {
      _dsThongBao = _dsThongBao.map((n) => ThongBao(
        id: n.id, title: n.title, body: n.body,
        createdAt: n.createdAt, isRead: true,
        type: n.type, relatedId: n.relatedId,
      )).toList();
    });
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Đã đánh dấu tất cả đã đọc')),
      );
    }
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
          'Thông báo',
          style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w700),
        ),
        actions: [
          TextButton(
            onPressed: _markAllRead,
            child: const Text('Đánh dấu đã đọc', style: TextStyle(color: AppColors.primary)),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
          : _dsThongBao.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.notifications_none_rounded, size: 64, color: AppColors.textMuted.withOpacity(0.5)),
                      const SizedBox(height: 16),
                      const Text(
                        'Chưa có thông báo nào',
                        style: TextStyle(color: AppColors.textMuted, fontSize: 16),
                      ),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _loadNotifications,
                  child: ListView.separated(
                    itemCount: _dsThongBao.length,
                    separatorBuilder: (context, index) => const Divider(height: 1, color: AppColors.border),
                    itemBuilder: (context, index) {
                      return TheThongBao(
                        thongBao: _dsThongBao[index],
                        onTap: () {
                          // Logic chuyển hướng dựa trên type và relatedId
                        },
                      );
                    },
                  ),
                ),
    );
  }
}
