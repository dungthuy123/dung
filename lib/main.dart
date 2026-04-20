import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'theme/app_theme.dart';
import 'screens/man_hinh_trang_chu.dart';
import 'providers/xac_thuc_provider.dart';
import 'providers/du_lieu_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://tpfjosaeexuoevqrlghv.supabase.co',
    anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InRwZmpvc2FlZXh1b2V2cXJsZ2h2Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzU3NTAxNTgsImV4cCI6MjA5MTMyNjE1OH0.kzbC1Jhsk_Rz45MCFuAI4ezpqgW3-7RrGoIstZhJzAc',
  );

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      systemNavigationBarColor: Colors.white,
      systemNavigationBarIconBrightness: Brightness.dark,
    ),
  );

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => XacThucProvider()),
        ChangeNotifierProvider(create: (_) => DuLieuProvider()..taiDanhSachBaiViet()),
      ],
      child: const DiendanApp(),
    ),
  );
}

class DiendanApp extends StatelessWidget {
  const DiendanApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'DiendanAZ',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.theme,
      home: const ManHinhTrangChu(), // Đã tháo bỏ daDangNhap thủ công
    );
  }
}
