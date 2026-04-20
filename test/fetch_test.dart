import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter/material.dart';
import 'package:diendan/models/mo_hinh.dart';

void main() {
  test('fetch and parse posts from supabase', () async {
    final _supabase = SupabaseClient(
      'https://tpfjosaeexuoevqrlghv.supabase.co',
      'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InRwZmpvc2FlZXh1b2V2cXJsZ2h2Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzU3NTAxNTgsImV4cCI6MjA5MTMyNjE1OH0.kzbC1Jhsk_Rz45MCFuAI4ezpqgW3-7RrGoIstZhJzAc',
    );

    var query = _supabase.from('posts').select('*, users:users!posts_author_id_fkey(*), categories(*)');
    try {
      final List<dynamic> result = await query.order('ngay_tao', ascending: false);
      print('Fetched ${result.length} objects from JSON.');
      for (var json in result) {
        try {
          json['tac_gia'] = json['users'];
          json['chuyen_muc'] = json['categories'];
          BaiViet.fromJson(Map<String, dynamic>.from(json));
        } catch (e) {
          print('Error parsing post ${json['id']}: $e');
        }
      }
      print('Done test posts.');
    } catch(e) {
      print('Error query posts: $e');
    }

    // Test search
    try {
      final List<dynamic> result = await _supabase
          .from('posts')
          .select('*, users:users!posts_author_id_fkey(*), categories(*)')
          .ilike('title', '%v%')
          .limit(1);
      print('Search result: ${result.length} items.');
    } catch (e) {
      print('Error search: $e');
    }

    // Test comments with potential ambiguity
    try {
      final List<dynamic> result = await _supabase.from('comments').select('*, users(*)').limit(1);
      print('Comments result: ${result.length} items.');
      if (result.isNotEmpty) {
        print('Comment author: ${result[0]['users']}');
      }
    } catch (e) {
      print('Error query comments: $e');
    }
  });
}
