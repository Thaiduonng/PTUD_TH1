# 🧠 App Memory: TodoListMobile & SmartNote

Tài liệu này tổng hợp thông tin chi tiết về các dự án trong workspace `TodoListMobile`, các tính năng chính, kiến trúc và kiến thức kỹ thuật liên quan.

---

## 📱 1. Todo List Mobile App
**Vị trí:** `d:\TodoListMobile\todolist_app`
**Mô tả:** Ứng dụng quản lý công việc hàng ngày với giao diện trực quan và hỗ trợ lịch biểu.

### ✨ Tính năng chính
- **Quản lý Task (CRUD):** Thêm, sửa, xóa và xem chi tiết công việc.
- **Phân loại & Lọc:**
  - Bộ lọc trạng thái: Tất cả, Chưa xong, Đã xong.
  - Sắp xếp: Cho phép đảo ngược thứ tự hiển thị (Hoàn thành trước/sau).
- **Chế độ xem đa dạng:**
  - **Tab Tasks:** Danh sách công việc dạng list.
  - **Tab Calendar:** Nhóm công việc theo ngày dưới dạng Agenda.
- **Theme:** Hỗ trợ Dark Mode/Light Mode, lưu lựa chọn vào `SharedPreferences`.
- **Trạng thái công việc:** Badges "Quá hạn" (Overdue) và "Sắp đến hạn" (Upcoming) dựa trên thời gian đã lên lịch.
- **Thao tác nhanh:** Vuốt (Swipe) để xóa item.

### 🛠️ Kỹ thuật sử dụng
- **Framework:** Flutter (Dart).
- **Lưu trữ:** 
  - `SharedPreferences`: Lưu cấu hình Theme.
  - In-memory: Lưu danh sách Task (hiện tại chưa có DB persistent cho task).
- **Widgets:** `TabBar`, `Dismissible`, `StatefulWidget` (setState), `BottomSheet`.

---

## 📝 2. Smart Note (Ghi chú Thông minh)
**Vị trí:** `d:\TodoListMobile\SmartNote`
**Mô tả:** Ứng dụng ghi chú tối giản, tập trung vào trải nghiệm soạn thảo nhanh và lưu trữ cục bộ vĩnh viễn.

### ✨ Tính năng chính
- **Masonry Layout:** Hiển thị ghi chú dạng lưới 2 cột với chiều cao linh hoạt (`flutter_staggered_grid_view`).
- **Auto-save:** Tự động lưu nội dung ngay khi người dùng thoát khỏi màn hình soạn thảo (không cần nút Save).
- **Tìm kiếm Real-time:** Thanh tìm kiếm lọc ghi chú ngay khi gõ.
- **Cá nhân hóa:** Mỗi ghi chú có màu nền riêng biệt.
- **Xác nhận xóa:** Swipe to delete kèm `AlertDialog` xác nhận.

### 🛠️ Kỹ thuật sử dụng
- **Lưu trữ:** `SharedPreferences` kết hợp `JSON Serialization` (`jsonEncode`/`jsonDecode`) để lưu danh sách Object phức tạp.
- **Thiết kế:** Material Design 3, `Google Fonts`.
- **Định danh:** Sử dụng package `uuid` để tạo ID duy nhất cho mỗi ghi chú.

---

## ☁️ 3. Firebase Integration (Kiến thức mở rộng)
Dựa trên lịch sử phát triển, hệ thống đã được tích hợp thêm các tính năng Cloud:
- **Authentication:** Google Sign-In tích hợp với Firebase Auth.
- **Database:** Cloud Firestore dùng để đồng bộ dữ liệu ghi chú/công việc giữa các thiết bị.
- **Sync Logic:** Xử lý việc đẩy dữ liệu lên Firebase khi có thay đổi local và lắng nghe (Stream) thay đổi từ server.

---

## 🔍 4. Phân tích chi tiết Source Code (todolist_app)

Dưới đây là phân tích kỹ thuật về cách mã nguồn của `todolist_app` được tổ chức và vận hành:

### 📁 Cấu trúc Thư mục & Trách nhiệm
- **`lib/main.dart`**: Điểm khởi đầu của ứng dụng. Quản lý Theme (Dark/Light), State tổng thể của danh sách Task, logic Lọc/Sắp xếp và cấu trúc Layout chính (`Scaffold` với `IndexedStack` cho Tabs).
- **`lib/models/task.dart`**: Định nghĩa cấu trúc dữ liệu cốt lõi:
  - `Task`: Đại diện cho một công việc với các thuộc tính (`id`, `title`, `priority`, `scheduledAt`, v.v.).
  - `Priority`: Enum phân loại mức độ ưu tiên (low, medium, high, urgent).
  - `Category`: Lớp định nghĩa hạng mục công việc với tên và màu sắc.
- **`lib/widgets/`**:
  - `todo_item_widget.dart`: Component hiển thị một item task đơn lẻ. Xử lý logic hiển thị Deadline (Quá hạn/Sắp đến hạn) và các tương tác (Swipe to delete, Tap to toggle).
  - `dialogs.dart`: Chứa các thành phần UI cho việc thêm (`AddTaskSheet`) và sửa (`EditTaskDialog`) công việc, đảm bảo mã nguồn gọn gàng bằng cách tách biệt logic nhập liệu.

### ⚙️ Cơ chế vận hành chính
- **State Management**: Sử dụng `StatefulWidget` và `setState` trong `_TodoPageState` để quản lý danh sách `_tasks`. Các thao tác thay đổi dữ liệu đều kích hoạt render lại UI.
- **Logic Sắp xếp & Lọc**: 
  - `_sortedTasks`: Sắp xếp theo thứ tự ưu tiên (Urgent trước), sau đó theo thời gian lên lịch, và cuối cùng là trạng thái hoàn thành (tùy chọn).
  - `_filteredTasks`: Kết hợp thanh tìm kiếm (`_searchQuery`) và bộ lọc trạng thái (Tất cả, Chưa xong, Đã xong).
- **Theme Persistence**: Chế độ màu (ThemeMode) được lưu trữ bền vững thông qua `SharedPreferences`, giúp ghi nhớ lựa chọn của người dùng sau khi khởi động lại app.
- **Micro-UX**: Sử dụng `Dismissible` để cho phép người dùng xóa nhanh bằng cách vuốt ngang, tăng trải nghiệm mượt mà.

---

## 💡 5. Phân tích Ứng dụng Kiến thức Kỹ thuật

Phần này làm rõ cách các khái niệm kỹ thuật được áp dụng trực tiếp vào mã nguồn của hai dự án:

### 🔄 Quản lý Trạng thái (State Management)
- **Áp dụng:** Sử dụng `StatefulWidget` và `setState`.
- **Chi tiết:** Trong `todolist_app/lib/main.dart`, biến `_tasks` là nguồn dữ liệu duy nhất (Single Source of Truth). Khi một công việc được thêm hoặc xóa, `setState` được gọi để Flutter xây dựng lại cây Widget, đảm bảo UI luôn đồng bộ với dữ liệu local.
- **Tính toán động:** Các getter như `_filteredTasks` và `_groupedByDate` được sử dụng để biến đổi dữ liệu thô thành dạng hiển thị mà không làm thay đổi trạng thái gốc.

### 📦 Lưu trữ Bền vững (Persistence)
- **SharedPreferences:** 
  - Trong `todolist_app`: Dùng để lưu `theme_mode` (sáng/tối). Kiến thức về `async/await` được áp dụng để đọc/ghi dữ liệu vào disk mà không gây lag UI.
  - Trong `SmartNote`: Áp dụng kỹ thuật **Serialization**. Danh sách đối tượng (Object) được chuyển thành chuỗi JSON (`jsonEncode`) trước khi lưu và giải mã (`jsonDecode`) khi đọc lên.
- **Kiến thức Database:** Tích hợp Firebase (mục 3) thể hiện khả năng xử lý dữ liệu bất đồng bộ qua `Stream` và `Future`.

### 🍱 Kiến trúc UI & UX Component
- **Encapsulation (Đóng gói):** Logic hiển thị item được tách riêng vào `TodoItemWidget`. Điều này giúp `main.dart` bớt cồng kềnh và dễ bảo trì.
- **Micro-interactions:** 
  - `Dismissible`: Áp dụng kiến thức về Gesture và Animation để tạo hành động xóa trực quan.
  - **Conditional Rendering:** Sử dụng toán tử `if` và `spread (...)` trong danh sách widget (ví dụ: `if (task.tags.isNotEmpty) ...`) để tùy biến UI linh hoạt dựa trên dữ liệu.

### 🗺️ Điều hướng & Luồng công việc (Navigation)
- **Modal & Dialogs:** Sử dụng `showModalBottomSheet` cho việc thêm mới và `showDialog` cho việc chỉnh sửa/xác nhận. Cách này giúp giữ người dùng ở lại ngữ cảnh chính (Main Screen) thay vì chuyển trang liên tục, tối ưu hóa UX cho ứng dụng dạng công cụ (Utility).

---

## 🚀 Hướng phát triển tiếp theo
1. **Persistent Storage cho Todo App:** Tích hợp `sqflite` hoặc `Hive` để thay thế storage in-memory hiện tại.
2. **Push Notifications:** Nhắc nhở công việc quá hạn hoặc đến lịch hẹn.
3. **Categories/Tags:** Phân loại ghi chú và công việc theo chủ đề (Công việc, Cá nhân, Học tập).
4. **Biểu đồ thống kê:** Theo dõi hiệu suất hoàn thành công việc theo tuần/tháng.
