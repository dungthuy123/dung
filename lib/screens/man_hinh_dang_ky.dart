import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import 'man_hinh_dang_nhap.dart';
import 'man_hinh_trang_chu.dart';
import '../providers/xac_thuc_provider.dart';

class ManHinhDangKy extends StatefulWidget {
  const ManHinhDangKy({super.key});

  @override
  State<ManHinhDangKy> createState() => _ManHinhDangKyState();
}

class _ManHinhDangKyState extends State<ManHinhDangKy> {
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  bool _obscurePass = true;
  bool _obscureConfirm = true;
  bool _loading = false;
  bool _agreed = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  void _register() async {
    final email = _emailCtrl.text.trim();
    final password = _passCtrl.text.trim();
    final confirm = _confirmCtrl.text.trim();
    final name = _nameCtrl.text.trim();

    if (email.isEmpty || password.isEmpty || confirm.isEmpty || name.isEmpty) {
      _showError('Vui lòng điền đầy đủ thông tin');
      return;
    }

    if (password != confirm) {
      _showError('Mật khẩu xác nhận không khớp');
      return;
    }

    if (password.length < 6) {
      _showError('Mật khẩu phải có ít nhất 6 ký tự');
      return;
    }

    setState(() => _loading = true);
    
    final errorMsg = await context.read<XacThucProvider>().register(email, password, name);
    
    if (!mounted) return;
    setState(() => _loading = false);
    
    if (errorMsg == null) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const ManHinhTrangChu()),
      );
    } else {
      _showError(errorMsg);
    }
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.error_outline, color: Colors.white),
            const SizedBox(width: 10),
            Expanded(child: Text(msg)),
          ],
        ),
        backgroundColor: Colors.redAccent,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        margin: const EdgeInsets.all(12),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1E1B4B), // Màu tím đậm nhất
      body: Container(
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF1E1B4B), Color(0xFF312E81), Color(0xFF4338CA)],
          ),
        ),
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight - 56),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Back
                      Align(
                        alignment: Alignment.centerLeft,
                        child: GestureDetector(
                          onTap: () => Navigator.pop(context),
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(Icons.arrow_back_rounded, color: Colors.white, size: 20),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      const Center(
                        child: Column(
                          children: [
                            Text(
                              'Tạo tài khoản',
                              style: TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w900, letterSpacing: 0.5),
                            ),
                            SizedBox(height: 8),
                            Text(
                              'Khám phá thế giới công nghệ cùng DiendanAZ',
                              style: TextStyle(color: Colors.white60, fontSize: 14),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 32),
                      Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.05),
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(color: Colors.white.withOpacity(0.1)),
                          boxShadow: [
                            BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 30, offset: const Offset(0, 10)),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _fieldLabel('Họ và tên'),
                            const SizedBox(height: 8),
                            _glassInput(
                              controller: _nameCtrl,
                              hint: 'Họ và tên của bạn',
                              prefixIcon: Icons.person_rounded,
                            ),
                            const SizedBox(height: 16),
                            _fieldLabel('Email'),
                            const SizedBox(height: 8),
                            _glassInput(
                              controller: _emailCtrl,
                              hint: 'user@example.com',
                              keyboardType: TextInputType.emailAddress,
                              prefixIcon: Icons.email_rounded,
                            ),
                            const SizedBox(height: 16),
                            _fieldLabel('Mật khẩu'),
                            const SizedBox(height: 8),
                            _glassInput(
                              controller: _passCtrl,
                              hint: 'Tối thiểu 6 ký tự',
                              obscure: _obscurePass,
                              prefixIcon: Icons.lock_rounded,
                              suffix: IconButton(
                                icon: Icon(_obscurePass ? Icons.visibility_off : Icons.visibility, color: Colors.white54, size: 20),
                                onPressed: () => setState(() => _obscurePass = !_obscurePass),
                              ),
                            ),
                            const SizedBox(height: 16),
                            _fieldLabel('Xác nhận mật khẩu'),
                            const SizedBox(height: 8),
                            _glassInput(
                              controller: _confirmCtrl,
                              hint: 'Nhập lại mật khẩu',
                              obscure: _obscureConfirm,
                              prefixIcon: Icons.verified_user_rounded,
                              suffix: IconButton(
                                icon: Icon(_obscureConfirm ? Icons.visibility_off : Icons.visibility, color: Colors.white54, size: 20),
                                onPressed: () => setState(() => _obscureConfirm = !_obscureConfirm),
                              ),
                            ),
                            const SizedBox(height: 20),
                            Row(
                              children: [
                                Theme(
                                  data: ThemeData(unselectedWidgetColor: Colors.white54),
                                  child: Checkbox(
                                    value: _agreed,
                                    onChanged: (v) => setState(() => _agreed = v ?? false),
                                    activeColor: const Color(0xFF6366F1),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                                  ),
                                ),
                                Expanded(
                                  child: GestureDetector(
                                    onTap: () => setState(() => _agreed = !_agreed),
                                    child: const Text(
                                      'Tôi đồng ý với các Điều khoản & Chính sách',
                                      style: TextStyle(color: Colors.white70, fontSize: 13),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 24),
                            SizedBox(
                              width: double.infinity,
                              height: 52,
                              child: ElevatedButton(
                                onPressed: (_loading || !_agreed) ? null : _register,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF6366F1),
                                  disabledBackgroundColor: const Color(0xFF6366F1).withOpacity(0.3),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                  elevation: 8,
                                  shadowColor: const Color(0xFF6366F1).withOpacity(0.5),
                                ),
                                child: _loading
                                    ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 3))
                                    : const Text(
                                        'Đăng ký tài khoản',
                                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Colors.white),
                                      ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 32),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Text('Đã có tài khoản? ', style: TextStyle(color: Colors.white60, fontSize: 15)),
                            TextButton(
                              onPressed: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const ManHinhDangNhap())),
                              child: const Text(
                                'Đăng nhập ngay',
                                style: TextStyle(color: Color(0xFF818CF8), fontSize: 15, fontWeight: FontWeight.w800),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      );
  }

  Widget _fieldLabel(String text) => Text(
        text,
        style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w700),
      );

  Widget _glassInput({
    required TextEditingController controller,
    required String hint,
    TextInputType? keyboardType,
    bool obscure = false,
    IconData? prefixIcon,
    Widget? suffix,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      obscureText: obscure,
      style: const TextStyle(color: Colors.white, fontSize: 15),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: Colors.white.withOpacity(0.3)),
        filled: true,
        fillColor: Colors.black.withOpacity(0.2),
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        prefixIcon: prefixIcon != null ? Icon(prefixIcon, color: const Color(0xFF818CF8), size: 20) : null,
        suffixIcon: suffix,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: Colors.white.withOpacity(0.05))),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: Color(0xFF818CF8), width: 2)),
      ),
    );
  }
}
