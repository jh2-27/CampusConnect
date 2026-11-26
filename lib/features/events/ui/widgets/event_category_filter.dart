import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

class EventCategoryFilter extends StatelessWidget {
  const EventCategoryFilter({
    super.key,
    required this.selectedCategory,
    required this.onCategorySelected,
  });

  final String selectedCategory;
  final ValueChanged<String> onCategorySelected;

  static const categories = [
    'All',
    'Today',
    'Study',
    'Sports',
    'Social',
    'Gaming',
    'Club',
    'Fitness',
  ];

  @override
  Widget build(BuildContext context) {
    final colors = ShadTheme.of(context).colorScheme;

    return SizedBox(
      height: 42,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        scrollDirection: Axis.horizontal,
        itemCount: categories.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final category = categories[index];
          final selected = selectedCategory == category;

          return ChoiceChip(
            label: Text(category),
            selected: selected,
            showCheckmark: false,
            onSelected: (_) => onCategorySelected(category),
            backgroundColor: colors.muted,
            selectedColor: colors.foreground.withValues(alpha: 0.65),
            labelStyle: TextStyle(
              color: selected
                  ? Colors.white
                  : colors.foreground.withValues(alpha: 0.78),
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
              side: BorderSide(
                color: selected
                    ? Colors.transparent
                    : colors.foreground.withValues(alpha: 0.1),
              ),
            ),
          );
        },
      ),
    );
  }
}
