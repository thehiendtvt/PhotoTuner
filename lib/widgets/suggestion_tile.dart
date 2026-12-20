import 'package:flutter/material.dart';

import '../models/suggestion.dart';

/// Thẻ hiển thị một gợi ý: tên, giá trị đề xuất, lý do, mức ưu tiên.
class SuggestionTile extends StatelessWidget {
  final Suggestion suggestion;

  const SuggestionTile({super.key, required this.suggestion});

  @override
  Widget build(BuildContext context) {
    final color = suggestion.priority.color;
    final cs = Theme.of(context).colorScheme;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Thanh màu bên trái thể hiện mức ưu tiên.
            Container(width: 4, color: color),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            suggestion.name,
                            style: const TextStyle(
                                fontSize: 15, fontWeight: FontWeight.w700),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: color.withAlpha(40),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            suggestion.valueText,
                            style: TextStyle(
                              color: color,
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      suggestion.reason,
                      style: TextStyle(
                          fontSize: 12.5, color: cs.onSurfaceVariant, height: 1.3),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      suggestion.priority.label,
                      style: TextStyle(
                          fontSize: 11, color: color, fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
