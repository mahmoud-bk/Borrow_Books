import 'package:flutter/material.dart';
import '../../core/app_colors.dart';

// زر واحد يعرض التصنيف المختار ويفتح لائحة. القيمة null تعني All
class CategoryChips extends StatelessWidget {
  const CategoryChips({super.key, required this.categories, required this.selected, required this.onSelected});

  final List<dynamic> categories;
  final int? selected;
  final ValueChanged<int?> onSelected;

  @override
  Widget build(BuildContext context) {
    // 0 تمثل All داخل اللائحة
    final items = [{'id': 0, 'name': 'All'}, ...categories];
    final current = items.firstWhere((c) => c['id'] == (selected ?? 0));

    return Align(
      alignment: Alignment.centerLeft,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
        child: PopupMenuButton<int>(
          color: AppColors.card,
          position: PopupMenuPosition.under,
          constraints: const BoxConstraints(minWidth: 180, maxHeight: 320),
          onSelected: (id) => onSelected(id == 0 ? null : id),
          itemBuilder: (_) => [
            for (final c in items)
              PopupMenuItem(value: c['id'] as int, child: Text(c['name'] as String)),
          ],
          child: Chip(
            backgroundColor: AppColors.card,
            label: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(current['name'] as String, style: const TextStyle(color: AppColors.text)),
                const Icon(Icons.arrow_drop_down, color: AppColors.text),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
