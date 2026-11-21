/// Hàm khởi tạo dùng chung cho các test.
///
/// Cài đặt lớp lưu trữ giả (in-memory) cho `shared_preferences` để test không
/// cần plugin native, đồng thời dọn dữ liệu giữa các test.
library;

import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';

/// Cài đặt lưu trữ giả cho `shared_preferences`.
///
/// Gọi hàm này trong `setUp` của mỗi test sử dụng `LocalStore`.
void setupSharedPreferencesMock() {
  // API đồng bộ (legacy).
  SharedPreferences.setMockInitialValues(<String, Object>{});
  // API bất đồng bộ dùng bởi `LocalStore`.
  SharedPreferencesAsyncPlatform.instance =
      InMemorySharedPreferencesAsync.empty();
}
