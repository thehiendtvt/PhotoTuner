import 'package:flutter/material.dart';

import '../data/param_guides.dart';
import '../models/suggestion.dart';

/// Danh sách giải thích tất cả thông số. Bấm vào từng mục để mở rộng.
/// Nếu có [suggested], mục nào được gợi ý sẽ hiện giá trị đề xuất bên phải.
class GuideList extends StatelessWidget {
  final Map<String, Suggestion> suggested;

  const GuideList({super.key, this.suggested = const {}});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return ListView(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 16),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 4, 4, 8),
          child: Text(
            'Bấm vào từng thông số để xem giải thích. Phần lớn thanh trượt '
            'trong Gallery Xiaomi có thang -100…+100.',
            style: TextStyle(fontSize: 12.5, color: cs.onSurfaceVariant),
          ),
        ),
        for (final g in kParamGuides)
          Card(
            clipBehavior: Clip.antiAlias,
            child: Theme(
              data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
              child: ExpansionTile(
                tilePadding: const EdgeInsets.symmetric(horizontal: 14),
                childrenPadding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
                expandedCrossAxisAlignment: CrossAxisAlignment.start,
                title: Text(g.name,
                    style: const TextStyle(
                        fontSize: 15, fontWeight: FontWeight.w700)),
                subtitle: Text(g.group,
                    style: TextStyle(fontSize: 11.5, color: cs.onSurfaceVariant)),
                trailing: suggested.containsKey(g.name)
                    ? Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: suggested[g.name]!.priority.color.withAlpha(40),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          suggested[g.name]!.valueText,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: suggested[g.name]!.priority.color,
                          ),
                        ),
                      )
                    : null,
                children: [
                  _Section(
                      icon: Icons.info_outline,
                      title: 'Mô tả',
                      text: g.description),
                  _Section(
                      icon: Icons.arrow_upward,
                      title: 'Khi nào tăng',
                      text: g.whenUp),
                  _Section(
                      icon: Icons.arrow_downward,
                      title: 'Khi nào giảm',
                      text: g.whenDown),
                  _Section(
                      icon: Icons.lightbulb_outline,
                      title: 'Mẹo',
                      text: g.tip),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _Section extends StatelessWidget {
  final IconData icon;
  final String title;
  final String text;

  const _Section({required this.icon, required this.title, required this.text});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: cs.primary),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: cs.primary)),
                const SizedBox(height: 2),
                Text(text, style: const TextStyle(fontSize: 13.5, height: 1.4)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
