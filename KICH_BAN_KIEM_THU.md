# KỊCH BẢN KIỂM THỬ VÀ KẾT QUẢ KIỂM THỬ - TUẦN 4
**Dự án:** Diễn đàn thảo luận DiendanAZ  
**Công nghệ Backend:** Supabase (Backend as a Service)  
**Phương pháp:** Unit Test (sử dụng `flutter_test`)  
**Ngày thực hiện:** 18/04/2026  

---

## 1. Mục tiêu kiểm thử

Kiểm thử logic xử lý dữ liệu của các API/Function đã thiết kế ở Tuần 3, bao gồm:
- Parse dữ liệu JSON trả về từ Supabase thành các Model Dart.
- Xử lý các trường hợp dữ liệu thiếu, null, hoặc giá trị mặc định.
- Logic tìm kiếm và tính toán phía client.

---

## 2. Danh sách Test Case

### Nhóm 1: API Đăng nhập / Đăng ký (NguoiDung)

| Mã TC | Tên test case | Input | Output kỳ vọng | Kết quả |
|:---:|:---|:---|:---|:---:|
| TC-01 | Parse NguoiDung từ JSON hợp lệ | JSON đầy đủ các trường | Tất cả attributes đúng giá trị | ✅ PASS |
| TC-02 | Role badge hiển thị đúng cho Admin | `role = 'quan_tri'` | `roleBadge == 'Admin'` | ✅ PASS |
| TC-03 | Role badge rỗng cho thành viên thường | `role = 'thanh_vien'` | `roleBadge == ''` | ✅ PASS |
| TC-04 | Giá trị mặc định khi JSON thiếu trường | JSON thiếu `is_banned`, `reputation`, etc. | `isBanned=false`, `reputation=0`, `followers=0` | ✅ PASS |

### Nhóm 2: API Lấy bài viết (BaiViet)

| Mã TC | Tên test case | Input | Output kỳ vọng | Kết quả |
|:---:|:---|:---|:---|:---:|
| TC-05 | Parse BaiViet từ JSON đầy đủ | JSON có đủ tác giả, chuyên mục, tags | Tất cả trường đúng, `score = 18` | ✅ PASS |
| TC-06 | BaiViet không có chuyên mục (null) | `chuyen_muc: null` | `chuyenMuc == null`, `luotXem == 0` | ✅ PASS |
| TC-07 | Tính điểm score đúng | `upvotes=50`, `downvotes=15` | `score == 35` | ✅ PASS |

### Nhóm 3: API Lấy chuyên mục (ChuyenMuc)

| Mã TC | Tên test case | Input | Output kỳ vọng | Kết quả |
|:---:|:---|:---|:---|:---:|
| TC-08 | Parse ChuyenMuc từ JSON | JSON đầy đủ | `name='Lập trình Web'`, `soBaiViet=42` | ✅ PASS |
| TC-09 | Mặc định soBaiViet = 0 khi thiếu | JSON không có `so_bai_viet` | `soBaiViet == 0` | ✅ PASS |

### Nhóm 4: API Bình luận (BinhLuan)

| Mã TC | Tên test case | Input | Output kỳ vọng | Kết quả |
|:---:|:---|:---|:---|:---:|
| TC-10 | Parse BinhLuan từ JSON hợp lệ | JSON đầy đủ | `content='Bài viết rất hay!'`, `upvotes=5` | ✅ PASS |
| TC-11 | BinhLuan có parentId (reply) | `parent_id: 'cmt-001'` | `parentId == 'cmt-001'` | ✅ PASS |

### Nhóm 5: API Tin nhắn (TinNhan)

| Mã TC | Tên test case | Input | Output kỳ vọng | Kết quả |
|:---:|:---|:---|:---|:---:|
| TC-12 | Tạo TinNhan đúng dữ liệu | Constructor với đầy đủ tham số | Tất cả trường khớp | ✅ PASS |

### Nhóm 6: API Tìm kiếm (searchPosts)

| Mã TC | Tên test case | Input | Output kỳ vọng | Kết quả |
|:---:|:---|:---|:---|:---:|
| TC-13 | Tìm kiếm theo từ khóa "Flutter" | keyword = "flutter" | Trả về 2 bài viết chứa "Flutter" | ✅ PASS |
| TC-14 | Tìm kiếm không có kết quả | keyword = "java" | Trả về list rỗng (length = 0) | ✅ PASS |
| TC-15 | Tìm kiếm không phân biệt hoa thường | keyword = "flutter" (viết thường) | Vẫn tìm được bài có "Flutter" (viết hoa) | ✅ PASS |

---

## 3. Tổng kết kết quả

| Chỉ số | Giá trị |
|:---|:---:|
| Tổng số test case | **15** |
| Số test PASS | **15** |
| Số test FAIL | **0** |
| Tỷ lệ thành công | **100%** |

### Lệnh chạy kiểm thử:
```bash
flutter test test/api_service_test.dart
```

### Kết quả console:
```
00:00 +15: All tests passed!
```

---

## 4. Nhận xét

- Tất cả các Model (NguoiDung, BaiViet, ChuyenMuc, BinhLuan, TinNhan) đều parse dữ liệu JSON chính xác.
- Các giá trị mặc định được xử lý đúng khi dữ liệu đầu vào thiếu trường.
- Logic tìm kiếm hoạt động đúng, hỗ trợ tìm kiếm không phân biệt hoa thường.
- Tính toán `score` (upvotes - downvotes) cho bài viết hoạt động chính xác.
