import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';

import '../services/image_analyzer.dart';
import '../services/suggestion_engine.dart';
import 'guide_screen.dart';
import 'result_screen.dart';

/// Màn hình chính: chọn ảnh từ thư viện / chụp ảnh mới.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ImagePicker _picker = ImagePicker();
  bool _busy = false;

  /// Chọn ảnh rồi phân tích.
  Future<void> _pick(ImageSource source) async {
    // Chụp ảnh cần quyền camera; chọn từ thư viện dùng trình chọn ảnh của hệ thống.
    if (source == ImageSource.camera) {
      final status = await Permission.camera.request();
      if (!status.isGranted) {
        if (mounted) _showPermissionDialog(status.isPermanentlyDenied);
        return;
      }
    }

    try {
      final XFile? file = await _picker.pickImage(
        source: source,
        // Giới hạn kích thước từ sớm để giải mã nhanh hơn.
        maxWidth: 2048,
        maxHeight: 2048,
      );
      if (file == null) return; // người dùng huỷ

      setState(() => _busy = true);

      final result = await analyzeImageFile(file.path);
      final suggestions = buildSuggestions(result);

      if (!mounted) return;
      await Navigator.of(context).push(MaterialPageRoute(
        builder: (_) => ResultScreen(
          imagePath: file.path,
          result: result,
          suggestions: suggestions,
        ),
      ));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Không phân tích được ảnh: $e')),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _showPermissionDialog(bool permanentlyDenied) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Cần quyền camera'),
        content: Text(permanentlyDenied
            ? 'Bạn đã từ chối quyền camera. Hãy mở Cài đặt để cấp quyền, '
                'hoặc chọn ảnh từ thư viện.'
            : 'Ứng dụng cần quyền camera để chụp ảnh mới. '
                'Bạn vẫn có thể chọn ảnh từ thư viện.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Đóng'),
          ),
          if (permanentlyDenied)
            FilledButton(
              onPressed: () {
                Navigator.pop(ctx);
                openAppSettings();
              },
              child: const Text('Mở Cài đặt'),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Icon(Icons.tune_rounded, size: 64, color: cs.primary),
                  const SizedBox(height: 12),
                  const Text(
                    'Gợi Ý Chỉnh Ảnh',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Chọn một bức ảnh, app sẽ phân tích và gợi ý thông số '
                    'để bạn chỉnh trong Gallery Xiaomi.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: cs.onSurfaceVariant, height: 1.4),
                  ),
                  const SizedBox(height: 32),
                  FilledButton.icon(
                    onPressed: _busy ? null : () => _pick(ImageSource.gallery),
                    icon: const Icon(Icons.photo_library_outlined),
                    label: const Text('Chọn ảnh từ thư viện'),
                    style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16)),
                  ),
                  const SizedBox(height: 12),
                  FilledButton.tonalIcon(
                    onPressed: _busy ? null : () => _pick(ImageSource.camera),
                    icon: const Icon(Icons.photo_camera_outlined),
                    label: const Text('Chụp ảnh mới'),
                    style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16)),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: _busy
                        ? null
                        : () => Navigator.of(context).push(MaterialPageRoute(
                            builder: (_) => const GuideScreen())),
                    icon: const Icon(Icons.menu_book_outlined),
                    label: const Text('Học các thông số chỉnh ảnh'),
                    style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16)),
                  ),
                  const SizedBox(height: 28),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.lock_outline,
                          size: 16, color: cs.onSurfaceVariant),
                      const SizedBox(width: 6),
                      Text(
                        'Hoạt động offline – ảnh không rời khỏi máy',
                        style:
                            TextStyle(fontSize: 12, color: cs.onSurfaceVariant),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            // Lớp phủ khi đang phân tích.
            if (_busy)
              Positioned.fill(
                child: ColoredBox(
                  color: Colors.black54,
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const CircularProgressIndicator(),
                        const SizedBox(height: 16),
                        Text('Đang phân tích ảnh...',
                            style: TextStyle(color: cs.onSurface)),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
