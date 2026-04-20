import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../../services/api_service.dart';
import '../../models/mo_hinh.dart';

class AdminNguoiDung extends StatefulWidget {
  const AdminNguoiDung({super.key});

  @override
  State<AdminNguoiDung> createState() => _AdminNguoiDungState();
}

class _AdminNguoiDungState extends State<AdminNguoiDung> {
  List<NguoiDung> _users = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadUsers();
  }

  Future<void> _loadUsers() async {
    final users = await ApiService().getUsers();
    if (mounted) setState(() { _users = users; _isLoading = false; });
  }

  String _roleLabel(String role) {
    switch (role) {
      case 'quan_tri': return 'Quản trị viên';
      case 'kiem_duyet': return 'Kiểm duyệt';
      default: return 'Thành viên';
    }
  }

  @override
  Widget build(BuildContext context) {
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
              child: Text('Danh sách thành viên (${_users.length})',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ),
            const Divider(height: 1, color: AppColors.border),
            if (_isLoading)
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
                    DataColumn(label: Text('THÀNH VIÊN')),
                    DataColumn(label: Text('EMAIL')),
                    DataColumn(label: Text('QUYỀN HẠN')),
                    DataColumn(label: Text('TRẠNG THÁI')),
                    DataColumn(label: Text('THAO TÁC')),
                  ],
                  rows: _users.map((user) {
                    return DataRow(cells: [
                      DataCell(
                        Row(children: [
                          Container(
                            width: 40, height: 40,
                            decoration: const BoxDecoration(color: AppColors.primaryLight, shape: BoxShape.circle),
                            child: Center(child: Text(user.name.isNotEmpty ? user.name[0].toUpperCase() : '?',
                                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
                          ),
                          const SizedBox(width: 12),
                          Text(user.name, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                        ]),
                      ),
                      DataCell(Text(user.email, style: const TextStyle(color: AppColors.textSecondary))),
                      DataCell(Text(_roleLabel(user.role), style: const TextStyle(fontWeight: FontWeight.w500))),
                      DataCell(
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: user.isBanned ? Colors.red.withOpacity(0.1) : Colors.green.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            user.isBanned ? 'Đã cấm' : 'Hoạt động',
                            style: TextStyle(
                              color: user.isBanned ? Colors.red : Colors.green,
                              fontSize: 12, fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      DataCell(
                        user.role == 'quan_tri' ? const SizedBox() :
                        ElevatedButton.icon(
                          onPressed: () async {
                            final newBan = !user.isBanned;
                            final ok = await ApiService().toggleBanUser(user.id, newBan);
                            if (ok) await _loadUsers();
                          },
                          icon: Icon(user.isBanned ? Icons.lock_open : Icons.lock_outline, size: 16),
                          label: Text(user.isBanned ? 'Mở khoá' : 'Khoá'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: (user.isBanned ? Colors.green : Colors.red).withOpacity(0.1),
                            foregroundColor: user.isBanned ? Colors.green : Colors.red,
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
}
