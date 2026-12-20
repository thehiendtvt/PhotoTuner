import 'package:flutter/material.dart';

import '../widgets/guide_list.dart';

/// Trang giải thích thông số mở trực tiếp từ màn hình chính (không cần ảnh).
class GuideScreen extends StatelessWidget {
  const GuideScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Giải thích thông số')),
      body: const GuideList(),
    );
  }
}
