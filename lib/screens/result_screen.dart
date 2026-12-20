import 'dart:io';

import 'package:flutter/material.dart';

import '../data/param_guides.dart';
import '../models/analysis_result.dart';
import '../models/suggestion.dart';
import '../widgets/guide_list.dart';
import '../widgets/metric_chip.dart';
import '../widgets/suggestion_tile.dart';

/// Màn hình kết quả với 2 tab: "Gợi ý thông số" và "Giải thích chi tiết".
class ResultScreen extends StatelessWidget {
  final String imagePath;
  final AnalysisResult result;
  final List<Suggestion> suggestions;

  const ResultScreen({
    super.key,
    required this.imagePath,
    required this.result,
    required this.suggestions,
  });

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Kết quả phân tích'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Gợi ý thông số'),
              Tab(text: 'Giải thích chi tiết'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _SuggestionTab(
              imagePath: imagePath,
              result: result,
              suggestions: suggestions,
            ),
            GuideList(suggested: {for (final s in suggestions) s.name: s}),
          ],
        ),
      ),
    );
  }
}

/// Tab 1: ảnh nhỏ + 4 chỉ số tóm tắt + danh sách gợi ý.
class _SuggestionTab extends StatelessWidget {
  final String imagePath;
  final AnalysisResult result;
  final List<Suggestion> suggestions;

  const _SuggestionTab({
    required this.imagePath,
    required this.result,
    required this.suggestions,
  });

  // ----- Nhãn mô tả nhanh cho 4 chỉ số -----
  String get _brightnessText {
    final pct = (result.brightness * 100).round();
    final label = result.brightness < 0.33
        ? 'Tối'
        : result.brightness > 0.62
            ? 'Sáng'
            : 'Vừa';
    return '$label · $pct%';
  }

  String get _contrastText {
    final label = result.contrast < 0.14
        ? 'Thấp'
        : result.contrast > 0.28
            ? 'Cao'
            : 'Vừa';
    return '$label · ${(result.contrast * 100).round()}';
  }

  String get _sharpText {
    final label = result.sharpness < 0.015
        ? 'Mờ'
        : result.sharpness < 0.03
            ? 'Hơi mềm'
            : 'Nét';
    return '$label · ${(result.sharpness * 1000).round()}';
  }

  String get _tempText {
    final r = result.colorTempRatio;
    final label = r > 1.3 ? 'Ấm' : (r < 0.9 ? 'Lạnh' : 'Trung tính');
    return '$label · R/B ${r.toStringAsFixed(2)}';
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final suggestedNames = suggestions.map((s) => s.name).toSet();
    // Các thông số không cần đụng tới => gom vào một mục thu gọn.
    final skipped = kParamGuides
        .map((g) => g.name)
        .where((n) => !suggestedNames.contains(n))
        .toList();

    return Column(
      children: [
        // ----- Phần tóm tắt cố định phía trên -----
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
          child: Column(
            children: [
              Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.file(
                      File(imagePath),
                      width: 92,
                      height: 92,
                      fit: BoxFit.cover,
                      cacheWidth: 300,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      children: [
                        Row(children: [
                          Expanded(
                              child: MetricChip(
                                  label: 'Độ sáng', value: _brightnessText)),
                          const SizedBox(width: 8),
                          Expanded(
                              child: MetricChip(
                                  label: 'Tương phản', value: _contrastText)),
                        ]),
                        const SizedBox(height: 8),
                        Row(children: [
                          Expanded(
                              child: MetricChip(
                                  label: 'Độ sắc nét', value: _sharpText)),
                          const SizedBox(width: 8),
                          Expanded(
                              child: MetricChip(
                                  label: 'Nhiệt độ màu', value: _tempText)),
                        ]),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Cháy sáng ${result.highlightClip.toStringAsFixed(1)}% · '
                  'Tối đen ${result.shadowClip.toStringAsFixed(1)}% · '
                  'Bão hòa ${(result.saturation * 100).round()}%',
                  style: TextStyle(fontSize: 11.5, color: cs.onSurfaceVariant),
                ),
              ),
            ],
          ),
        ),
        const Divider(height: 1),

        // ----- Danh sách gợi ý (cuộn được) -----
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 16),
            children: [
              if (suggestions.isEmpty)
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Text(
                      'Ảnh này đã khá cân bằng, không có thông số nào cần chỉnh '
                      'nhiều. Bạn có thể thử Độ rực màu hoặc Đường cong để tạo '
                      'phong cách riêng.',
                    ),
                  ),
                ),
              for (final s in suggestions) SuggestionTile(suggestion: s),
              if (skipped.isNotEmpty)
                Card(
                  child: Theme(
                    data: Theme.of(context)
                        .copyWith(dividerColor: Colors.transparent),
                    child: ExpansionTile(
                      tilePadding: const EdgeInsets.symmetric(horizontal: 14),
                      title: Text(
                        'Nên giữ nguyên (${skipped.length} thông số)',
                        style: const TextStyle(
                            fontSize: 14, fontWeight: FontWeight.w600),
                      ),
                      childrenPadding:
                          const EdgeInsets.fromLTRB(14, 0, 14, 12),
                      expandedCrossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            for (final n in skipped)
                              Chip(
                                label: Text(n,
                                    style: const TextStyle(fontSize: 12)),
                                visualDensity: VisualDensity.compact,
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              Padding(
                padding: const EdgeInsets.fromLTRB(4, 10, 4, 0),
                child: Text(
                  'Giá trị chỉ là điểm khởi đầu trên thang -100…+100. Hãy vừa '
                  'kéo vừa nhìn ảnh; nếu thấy xấu đi (đặc biệt Nhiệt độ màu và '
                  'Sắc thái) thì đổi dấu hoặc giảm bớt.',
                  style: TextStyle(fontSize: 11.5, color: cs.onSurfaceVariant),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
