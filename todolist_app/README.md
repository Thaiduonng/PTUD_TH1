# Todo List Mobile App - Flutter

## 📋 Tổng Quan Dự Án

Ứng dụng Todo List Mobile là một ứng dụng quản lý công việc được phát triển bằng Flutter, hỗ trợ các chức năng quản lý, lên lịch và theo dõi công việc hàng ngày. Ứng dụng cung cấp giao diện trực quan, hỗ trợ chế độ sáng/tối và lưu trữ dữ liệu cục bộ.

### Phiên Bản
- **Version:** 1.0.0+1
- **Dart SDK:** ^3.10.7

---

## 🏗️ Cấu Trúc Thư Mục Dự Án

### Cấu Trúc Chính
```
todolist_app/
├── lib/                          # Thư mục source code chính
│   ├── main.dart                # File entry point của ứng dụng
│   ├── models/
│   │   └── task.dart            # Model dữ liệu Task
│   └── widgets/
│       ├── dialogs.dart         # Các dialog và bottom sheet
│       └── todo_item_widget.dart # Widget hiển thị item công việc
├── test/
│   └── widget_test.dart         # Unit test cho widgets
├── android/                     # Cấu hình cho Android
├── ios/                         # Cấu hình cho iOS
├── web/                         # Cấu hình cho Web
├── windows/                     # Cấu hình cho Windows
├── linux/                       # Cấu hình cho Linux
├── macos/                       # Cấu hình cho macOS
├── pubspec.yaml                 # Dependencies và cấu hình Flutter
└── analysis_options.yaml        # Cấu hình linting
```

---

## 📁 Chi Tiết Các Thư Mục

### 1. **lib/ - Source Code Chính**

#### **main.dart** (400 dòng)
File chính của ứng dụng, chứa:

**Class chính:**
- `MyApp` (StatefulWidget)
  - Quản lý theme của ứng dụng (sáng/tối)
  - Lưu trữ lựa chọn theme vào SharedPreferences
  - Cấu hình MaterialApp với theme tương ứng
  - Phương thức `_toggleTheme()`: Chuyển đổi giữa chế độ sáng/tối

- `TodoPage` (StatefulWidget)
  - Trang chính chứa danh sách công việc
  - Hiển thị 2 tab: "Công việc" (Tasks) và "Lịch" (Calendar)
  - Quản lý FilterEnum `TaskFilter` (all, pending, completed)

- `_TodoPageState` (State)
  - Quản lý danh sách công việc `List<Task> _tasks`
  - Phương thức xử lý chính:
    - `_toggleCompleted(Task)`: Đánh dấu/bỏ đánh dấu hoàn thành
    - `_deleteTask(Task)`: Xóa công việc
    - `_confirmDelete(Task)`: Hiển thị dialog xác nhận xóa
    - `_editTask(Task)`: Mở dialog chỉnh sửa công việc
    - `_showTaskDetails(Task)`: Hiển thị chi tiết công việc
    - `_showAddTaskSheet()`: Mở bottom sheet thêm công việc
    - `_showErrorDialog(String)`: Hiển thị dialog lỗi
    - `_formatDateTime(DateTime)`: Định dạng ngày giờ (YYYY-MM-DD HH:MM)

**Các thuộc tính quan trọng:**
- `_tasks`: Danh sách tất cả công việc (in-memory)
- `_completedFirst`: Cờ sắp xếp (hiển thị công việc hoàn thành trước hay sau)
- `_filter`: Bộ lộc hiện tại (tất cả, chưa xong, đã xong)

**Getter hỗ trợ:**
- `_sortedTasks`: Sắp xếp công việc theo lịch biểu, sau đó theo trạng thái hoàn thành
- `_displayTasks`: Lọc công việc theo `_filter` hiện tại
- `_pendingCount`: Đếm công việc chưa hoàn thành
- `_completedCount`: Đếm công việc đã hoàn thành
- `_groupedByDate`: Nhóm công việc theo ngày (dành cho tab lịch)

**Giao diện:**
- **AppBar:** Hiển thị số lượng công việc, nút chuyển chế độ sáng/tối, nút sắp xếp
- **TabBar:** 2 tab (Công việc, Lịch)
- **Tab 1 - Công việc:**
  - ToggleButtons lọc theo trạng thái (Tất cả, Chưa xong, Đã xong)
  - ListView hiển thị công việc với Dismissible (cuộn trái để xóa)
  - FloatingActionButton thêm công việc mới
- **Tab 2 - Lịch:**
  - Hiển thị công việc được lên lịch, nhóm theo ngày
  - Hiển thị ngày dạng YYYY-MM-DD làm tiêu đề nhóm

---

### 2. **lib/models/task.dart**
Định nghĩa model `Task`:

```dart
class Task {
  final String id;              // ID duy nhất (ISO 8601 timestamp)
  String title;                 // Tên công việc (bắt buộc)
  String? description;          // Mô tả (tùy chọn)
  bool completed;               // Trạng thái hoàn thành (mặc định: false)
  DateTime? scheduledAt;        // Ngày giờ lên lịch (tùy chọn)
}
```

---

### 3. **lib/widgets/**

#### **todo_item_widget.dart** (114 dòng)
Widget `TodoItemWidget` - Hiển thị từng item công việc

**Cấu trúc:**
- **Hàng trái:** Icon checkbox tròn
  - Khi nhấp: gọi `onToggle()` - thay đổi trạng thái hoàn thành
  - Icon thay đổi dựa vào trạng thái (unchecked/checked)
  
- **Cột giữa:** Thông tin công việc
  - Tiêu đề: Hiển thị với animation opacity
    - Khi hoàn thành: gạch ngang, màu xám, opacity 0.6
    - Khi chưa hoàn thành: đen, opacity 1.0
  - Mô tả (nếu có): Hiển thị trên dòng thứ 2, tối đa 1 dòng với ellipsis
  - Thời gian lên lịch (nếu có):
    - Hiển thị định dạng YYYY-MM-DD HH:MM
    - **Badges trạng thái:**
      - "Quá hạn" (đỏ): Nếu thời gian đã qua và chưa hoàn thành
      - "Sắp đến hạn" (cam): Nếu còn < 24 giờ và chưa hoàn thành

- **Hàng phải:** 2 nút
  - Edit icon: Gọi `onEdit()`
  - Delete icon: Gọi `onDelete()`

**Callback:**
```dart
typedef TaskCallback = void Function();
```

---

#### **dialogs.dart** (233 dòng)

**Class 1: AddTaskSheet** (StatefulWidget)
- **Mục đích:** Bottom sheet thêm công việc mới
- **Thành phần UI:**
  - TextField "Tên công việc" (bắt buộc, autofocus)
  - TextField "Mô tả (tùy chọn)" (multiline, tối đa 3 dòng)
  - Nút "Lên lịch" để chọn ngày/giờ:
    - Hiển thị DatePicker khi nhấp
    - Sau đó hiển thị TimePicker
    - Hiển thị ngày giờ đã chọn dạng "YYYY-MM-DD HH:MM"
    - Nút "Xóa" để bỏ lịch biểu
  - Nút "Hủy" và "Thêm"

- **Xác thực:**
  - Tiêu đề không được để trống, hiển thị errorText nếu trống
  - Mô tả để trống được chuyển thành `null`

- **Callback:** `onAdd(String title, String? desc, DateTime? schedule)`

**Class 2: EditTaskDialog** (StatefulWidget)
- **Mục đích:** Dialog chỉnh sửa công việc
- **Thành phần UI:** Tương tự AddTaskSheet nhưng:
  - Tiêu đề: "Sửa công việc"
  - Pre-filled với dữ liệu công việc hiện tại
  - Nút "Lưu" thay vì "Thêm"
  - Nút "Sửa chế độ" (Button text: "Lên lịch" - thực hiện việc chọn ngày/giờ)
  - Hiển thị "Không có lịch" nếu chưa lên lịch

- **Xác thực:** Tương tự AddTaskSheet

- **Callback:** `onSave(String title, String? desc, DateTime? schedule)`

---

## 🎨 Giao Diện & Chức Năng

### Màn Hình Chính

#### Tab 1: Công Việc
1. **Bộ lọc (ToggleButtons):**
   - Tất cả (Số lượng tất cả)
   - Chưa xong (Số lượng chưa xong)
   - Đã xong (Số lượng đã xong)

2. **AppBar (Tùy chọn):**
   - Nút chuyển theme (🌙 → ☀️)
   - Nút sắp xếp:
     - Default: Hiển thị chưa xong trước, sau đó đã xong
     - Click: Hiển thị đã xong trước, sau đó chưa xong

3. **Danh sách công việc:**
   - Mỗi item là TodoItemWidget
   - Cuộn trái: Swipe để xóa (hiển thị nền đỏ + icon delete)
   - Nhấp vào tiêu đề: Xem chi tiết (AlertDialog)
   - Nhấp vào checkbox: Đánh dấu hoàn thành
   - Nút edit: Mở dialog chỉnh sửa
   - Nút delete: Xác nhận xóa

4. **Trạng thái rỗng:**
   - Hiển thị icon inbox + text "Chưa có công việc nào"

#### Tab 2: Lịch
1. **Agenda view - Nhóm theo ngày:**
   - Tiêu đề nhóm: Ngày (YYYY-MM-DD)
   - Dưới mỗi tiêu đề là danh sách công việc của ngày đó
   - Sắp xếp công việc trong ngày theo giờ (sớm nhất trước)

2. **Trạng thái rỗng:**
   - Hiển thị icon event_note + text "Không có công việc nào được lên lịch"

### Dialogs

1. **Dialog Chi Tiết Công Việc:**
   - Tiêu đề: Tên công việc
   - Nội dung:
     - Mô tả: (heading + nội dung)
     - Thời gian: (heading + ngày giờ)
     - Trạng thái: (heading + "Đã hoàn thành" hoặc "Chưa hoàn thành")
   - Nút "Đóng" + "Sửa"

2. **Dialog Xác Nhận Xóa:**
   - Tiêu đề: "Xác nhận xóa"
   - Nội dung: "Bạn có chắc chắn muốn xóa?"
   - Nút "Hủy" và "Xóa"

3. **Dialog Lỗi:**
   - Tiêu đề: "Lỗi"
   - Nội dung: Thông báo lỗi
   - Nút "Đóng"

---

## 📦 Dependencies

**pubspec.yaml:**
```yaml
dependencies:
  flutter:            # Framework chính
  cupertino_icons: ^1.0.8     # iOS-style icons
  shared_preferences: ^2.1.0  # Lưu trữ cục bộ (theme)

dev_dependencies:
  flutter_test:       # Testing framework
  flutter_lints: ^6.0.0       # Linting rules
```

---

## 💾 Lưu Trữ Dữ Liệu

### SharedPreferences (Hiện tại)
- **Khóa:** `theme_mode`
- **Giá trị:** `"light"` hoặc `"dark"`
- **Mục đích:** Lưu lựa chọn chế độ sáng/tối của người dùng

### In-Memory (Tạm thời)
- Danh sách `_tasks` được lưu trong bộ nhớ RAM
- **Lưu ý:** Dữ liệu sẽ bị mất khi đóng ứng dụng
- **Gợi ý:** Nên thêm database (SQLite, Hive) hoặc Firebase để lưu trữ vĩnh viễn

---

## 🔧 Sắp Xếp & Lọc

### Sắp Xếp (`_sortedTasks`)
1. **Thứ tự sơ cấp:** Theo schedule (ngày lên lịch)
   - Công việc không có schedule xếp cuối
2. **Thứ tự thứ cấp:** Theo trạng thái hoàn thành
   - Nếu `_completedFirst = true`: Hoàn thành trước
   - Nếu `_completedFirst = false`: Chưa hoàn thành trước

### Lọc (`_displayTasks`)
- **TaskFilter.all:** Tất cả công việc
- **TaskFilter.pending:** Chỉ công việc chưa hoàn thành
- **TaskFilter.completed:** Chỉ công việc đã hoàn thành

---

## 🌙 Chế Độ Sáng/Tối

- **Lưu trữ:** SharedPreferences
- **Cấu hình:**
  - Light theme: `ThemeData(primarySwatch: Colors.blue)`
  - Dark theme: `ThemeData.dark()`
- **Chuyển đổi:** Nút trong AppBar

---

## 🎯 Luồng Chính (User Flow)

### Thêm Công Việc
1. Nhấp FloatingActionButton (+ icon)
2. Bottom sheet AddTaskSheet hiển thị
3. Nhập tên công việc (bắt buộc)
4. Nhập mô tả (tùy chọn)
5. Chọn ngày/giờ lên lịch (tùy chọn)
6. Nhấp "Thêm" → Đóng sheet, thêm vào danh sách

### Hoàn Thành Công Việc
1. Nhấp vào checkbox trên item
2. Trạng thái chuyển sang hoàn thành (gạch ngang, màu xám)

### Chỉnh Sửa Công Việc
1. Nhấp nút edit trên item hoặc "Sửa" trong dialog chi tiết
2. Dialog EditTaskDialog hiển thị với dữ liệu hiện tại
3. Chỉnh sửa thông tin
4. Nhấp "Lưu" → Cập nhật công việc

### Xóa Công Việc
**Cách 1 - Swipe:**
1. Cuộn trái item → Hiển thị nền đỏ
2. Nhấp delete → Xác nhận → Xóa

**Cách 2 - Nút Delete:**
1. Nhấp nút delete trên item
2. Dialog xác nhận hiển thị
3. Nhấp "Xóa" → Xóa công việc

### Xem Chi Tiết
1. Nhấp vào tiêu đề công việc (hoặc bất kỳ chỗ nào trên item)
2. Dialog chi tiết hiển thị
3. Có thể nhấp "Sửa" để chỉnh sửa

### Lọc & Sắp Xếp
1. **Lọc bằng ToggleButtons:** Chọn "Tất cả", "Chưa xong", hoặc "Đã xong"
2. **Sắp xếp:** Nhấp nút filter trong AppBar để chuyển đổi thứ tự

### Xem Lịch
1. Nhấp tab "Lịch" (Tab 2)
2. Xem công việc được lên lịch, nhóm theo ngày
3. Có thể nhấp item để xem chi tiết hoặc chỉnh sửa

---

## 🚀 Cách Chạy Ứng Dụng

### Yêu Cầu
- Flutter SDK: ^3.10.7
- Dart SDK: Kèm theo Flutter

### Lệnh Chạy
```bash
# Lấy dependencies
flutter pub get

# Chạy ứng dụng (iOS hoặc Android)
flutter run

# Build APK (Android)
flutter build apk

# Build IPA (iOS)
flutter build ios
```

---

## 📝 Lưu Ý & Gợi Ý Cải Thiện

### ✅ Điểm Mạnh Hiện Tại
- Giao diện đơn giản, dễ sử dụng
- Hỗ trợ chế độ sáng/tối
- Có tính năng lên lịch và badges trạng thái
- Code structure rõ ràng, tách module tốt

### ⚠️ Điểm Cần Cải Thiện
1. **Lưu trữ dữ liệu:** Hiện chỉ in-memory → Cần SQLite/Hive/Firebase
2. **Persistence lại restart:** Công việc bị mất khi đóng app
3. **Thông báo:** Chưa có tính năng reminder/notification
4. **Undo:** Không có undo sau xóa
5. **Search:** Chưa có tính năng tìm kiếm công việc
6. **Categories/Tags:** Chưa hỗ trợ phân loại công việc
7. **Synchronization:** Không đồng bộ với cloud
8. **Priority levels:** Chưa có mức độ ưu tiên công việc

### 🔮 Gợi Ý Tính Năng Tương Lai
- Thêm SQLite/Hive cho persistent storage
- Push notifications cho deadline reminder
- Categories/Tags để phân loại công việc
- Priority levels (High, Medium, Low)
- Repeating tasks (hàng ngày, hàng tuần, etc.)
- Search & filter nâng cao
- Export/Import dữ liệu
- Cloud synchronization
- Dark mode tùy chọn (auto/manual)
- Widgets cho home screen (Android/iOS)

---

## 📄 Tóm Tắt Kiến Trúc

```
┌─────────────────────────────────────┐
│         MyApp (Stateful)            │
│    - Theme Management               │
│    - SharedPreferences              │
└────────────────┬────────────────────┘
                 │
         ┌───────▼────────┐
         │ TodoPage       │
         │ (Stateful)     │
         │ - 2 Tabs       │
         │ - Task List    │
         │ - Calendar     │
         └────┬──────┬────┘
              │      │
         ┌────▼─┐   ┌┴────────────┐
         │Tasks │   │   Calendar  │
         │      │   │             │
         └──────┘   └─────────────┘
              │
        ┌─────▼──────┐
        │  Widgets   │
        ├────────────┤
        │ - TodoItem │
        │ - Dialogs  │
        │ - Models   │
        └────────────┘
```

---

## 👤 Thông Tin Dự Án

- **Tên:** Todo List Mobile App
- **Platform:** Flutter (iOS, Android, Web, Desktop)
- **Ngôn ngữ:** Dart
- **Locale:** Vietnamese (VI)
- **Status:** Development
- **License:** Private

---

**Cập nhật lần cuối:** Tháng 2, 2026

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Lab: Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Cookbook: Useful Flutter samples](https://docs.flutter.dev/cookbook)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.
