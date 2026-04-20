# THIẾT KẾ BACKEND (API/FUNCTION) - TUẦN 3
(Sử dụng công cụ Backend as a Service - Supabase)

## 1. Bản mô tả danh sách các API/Function chính

Dự án sử dụng Supabase SDK để tương tác trực tiếp với cơ sở dữ liệu PostgreSQL và dịch vụ Authentication từ frontend Flutter, bỏ qua lớp API trung gian.

| Tên Function (SDK) | Mục đích sử dụng | Giao diện sử dụng tương ứng |
|:---|:---|:---|
| `signInWithPassword` | Xác thực người dùng (Đăng nhập) | Màn hình Đăng nhập |
| `signUp` | Tạo tài khoản mới | Màn hình Đăng ký |
| `getPosts` | Lấy danh sách các bài viết mới nhất | Màn hình Trang chủ |
| `getPostDetail` | Lấy nội dung chi tiết của một bài viết | Màn hình Chi tiết bài viết |
| `insertPost` | Tạo và lưu bài viết mới lên rạp | Màn hình Tạo bài viết |
| `getCategories` | Lấy danh sách các chuyên mục thảo luận | Màn hình Chuyên mục |
| `getComments` | Lấy các bình luận thuộc về một bài viết | Màn hình Chi tiết bài viết |
| `insertComment` | Thêm bình luận mới vào bài viết | Màn hình Chi tiết bài viết |
| `searchPosts` | Tìm kiếm bài viết theo tiêu đề hoặc nội dung | Màn hình Tìm kiếm |

---

## 2. Bản thiết kế chi tiết từng API/Function

### 2.1. Đăng nhập (Login)
- **Function Name:** `supabase.auth.signInWithPassword()`
- **Input:** `email` (String), `password` (String)
- **Output:** `AuthResponse` (chứa `User` object, `access_token`)
- **Database:** Trỏ vào bảng hệ thống `auth.users` của Supabase để đối chiếu thông tin đăng nhập.

### 2.2. Đăng ký (Register)
- **Function Name:** `supabase.auth.signUp()`
- **Input:** `email` (String), `password` (String), `name` (String)
- **Output:** `AuthResponse` (chứa `User` object)
- **Database:** Tạo record mới trong bảng hệ thống `auth.users`, trigger tự động sao chép sang bảng thông tin `public.users`.

### 2.3. Lấy danh sách bài viết (getPosts)
- **Function Name:** `supabase.from('posts').select('*, users(*), categories(*)').order('created_at', ascending: false)`
- **Input:** (Tùy chọn) `category_id` (String) - dùng `.eq('category_id', id)`
- **Output:** List (Mảng chứa danh sách các bài viết kèm tên tác giả và chuyên mục)
- **Database:** Truy vấn bảng `posts` (JOIN với `users` và `categories`).

### 2.4. Lấy chi tiết bài viết (getPostDetail)
- **Function Name:** `supabase.from('posts').select('*, users(*)').eq('id', post_id).single()`
- **Input:** `post_id` (String)
- **Output:** Object Bài viết chi tiết.
- **Database:** Lấy duy nhất 1 dòng trong bảng `posts` dựa vào khóa chính `id`.

### 2.5. Tạo bài viết (createPost)
- **Function Name:** `supabase.from('posts').insert({...})`
- **Input:** `title` (String), `content` (String), `category_id` (String), `author_id` (String UUID)
- **Output:** `Post` Object vừa tạo (hoặc success status).
- **Database:** Thêm 1 dòng dữ liệu (INSERT) vào bảng `posts`.

### 2.6. Lấy bình luận (getComments)
- **Function Name:** `supabase.from('comments').select('*, users(name)').eq('post_id', post_id).order('created_at')`
- **Input:** `post_id` (String)
- **Output:** List các bình luận của bài viết.
- **Database:** Lấy dữ liệu từ bảng `comments` đối chiếu theo khóa ngoại `post_id`.

### 2.7. Thêm bình luận (addComment)
- **Function Name:** `supabase.from('comments').insert({...})`
- **Input:** `post_id` (String), `content` (String), `user_id` (String)
- **Output:** Trạng thái thành công `success` (Boolean).
- **Database:** Lệnh INSERT vào bảng `comments`.

### 2.8. Tìm kiếm bài viết (search)
- **Function Name:** `supabase.from('posts').select().ilike('title', '%keyword%')`
- **Input:** `keyword` (String)
- **Output:** List kết quả trùng khớp.
- **Database:** Dùng toán tử `ILIKE` trên bảng `posts` để lọc các nội dung có chứa từ khóa.
