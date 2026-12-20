import 'package:flutter/material.dart';

/// Mức ưu tiên của một gợi ý.
enum Priority { high, medium, low }

extension PriorityX on Priority {
  String get label => switch (this) {
        Priority.high => 'Ưu tiên cao',
        Priority.medium => 'Trung bình',
        Priority.low => 'Tùy chọn',
      };

  Color get color => switch (this) {
        Priority.high => const Color(0xFFFF7043),
        Priority.medium => const Color(0xFFFFCA28),
        Priority.low => const Color(0xFF66BB6A),
      };
}

/// Một gợi ý chỉnh sửa: tên thông số, giá trị đề xuất, lý do, mức ưu tiên.
class Suggestion {
  final String name;

  /// Giá trị hiển thị, ví dụ "+18", "-25" hoặc "S-curve nhẹ".
  final String valueText;
  final String reason;
  final Priority priority;

  const Suggestion({
    required this.name,
    required this.valueText,
    required this.reason,
    required this.priority,
  });

  /// Gợi ý dạng số (có dấu + / -).
  factory Suggestion.numeric({
    required String name,
    required int value,
    required String reason,
    required Priority priority,
  }) {
    return Suggestion(
      name: name,
      valueText: value > 0 ? '+$value' : '$value',
      reason: reason,
      priority: priority,
    );
  }
}
