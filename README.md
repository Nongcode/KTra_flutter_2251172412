# 🛒 Shop App - Flutter E-commerce Project

> **Sinh viên thực hiện:** [Phạm Đức Long]
> **Mã sinh viên (MSV):** 2251172412
> **Lớp/Học phần:** Lập trình Mobile (Flutter)

Một ứng dụng thương mại điện tử hoàn chỉnh được xây dựng bằng **Flutter** kết hợp với **Firebase Firestore**. Ứng dụng áp dụng kiến trúc **Repository Pattern**, quản lý trạng thái Real-time và xử lý Transaction đảm bảo tính toàn vẹn dữ liệu kho hàng.

---

## 🚀 Tính Năng Chính

### 1. Quản lý Người dùng (User)
- [x] Đăng ký thành viên mới (Lưu Firestore).
- [x] Đăng nhập hệ thống (Kiểm tra Email/Password).
- [x] Lưu phiên đăng nhập tự động (SharedPreferences).
- [x] Đăng xuất.

### 2. Sản phẩm (Products)
- [x] Hiển thị danh sách sản phẩm Real-time từ Firestore.
- [x] **Tìm kiếm:** Theo tên sản phẩm hoặc thương hiệu.
- [x] **Bộ lọc:**
    - Lọc theo Danh mục (Category).
    - Lọc theo Khoảng giá (Min - Max Price).
- [x] Xem chi tiết sản phẩm (Hình ảnh, Mô tả, Đánh giá).
- [x] Hiển thị Badge "HẾT HÀNG" nếu stock = 0.

### 3. Giỏ hàng & Đặt hàng (Cart & Order)
- [x] Thêm sản phẩm vào giỏ (Lưu local - SharedPreferences).
- [x] Tăng/Giảm số lượng, Xóa sản phẩm khỏi giỏ.
- [x] **Đặt hàng (Checkout):**
    - Sử dụng **Firebase Transaction** để xử lý đồng thời.
    - Tự động kiểm tra tồn kho trước khi trừ.
    - Tạo đơn hàng mới.

### 4. Quản lý Đơn hàng (Order History)
- [x] Xem lịch sử đơn hàng đã đặt.
- [x] Sắp xếp đơn hàng mới nhất lên đầu.
- [x] **Hủy đơn hàng:**
    - Chỉ cho phép hủy khi trạng thái là `pending`.
    - Tự động hoàn lại số lượng sản phẩm vào kho (Restock) sau khi hủy.

### 5. Tiện ích (Utils)
- [x] **Data Seeder:** Tool tự động tạo dữ liệu mẫu (5 Customers, 15 Products, 8 Orders) chỉ với 1 cú click.

---

## 🛠 Công Nghệ Sử Dụng

- **Framework:** Flutter (Dart).
- **Backend:** Google Firebase Firestore.
- **IDE:** Visual Studio Code.
- **Các thư viện chính:**
  - `firebase_core`, `cloud_firestore`: Kết nối cơ sở dữ liệu.
  - `shared_preferences`: Lưu trữ cục bộ (Giỏ hàng, User Session).
  - `cached_network_image`: Tải và cache ảnh, tối ưu hiệu năng.
  - `intl`: Định dạng tiền tệ (VND).

---

## 📸 Hướng Dẫn Cài Đặt & Chạy

### Bước 1: Yêu cầu môi trường
- Flutter SDK (bản mới nhất).
- Máy ảo Android (Emulator) hoặc thiết bị thật.
- Đã cài đặt Git.

### Bước 2: Clone dự án
```bash
git clone https://github.com/Nongcode/KTra_flutter_2251172412
cd flutter_app_2251172412