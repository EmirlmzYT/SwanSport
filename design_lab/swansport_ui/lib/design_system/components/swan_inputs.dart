import 'package:flutter/material.dart';
import '../tokens/swan_color_tokens.dart';
import '../tokens/swan_layout_tokens.dart';

/// Standart arama girişi.
class SwanSearchField extends StatelessWidget {
  const SwanSearchField({
    super.key,
    required this.hint,
    this.controller,
    this.onChanged,
    this.onClear,
  });

  final String hint;
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    final c = context.swanColors;
    return TextField(
      controller: controller,
      onChanged: onChanged,
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: Icon(Icons.search, size: 19, color: c.textMuted),
        suffixIcon: controller != null && controller!.text.isNotEmpty
            ? IconButton(
                icon: Icon(Icons.close, size: 17, color: c.textMuted),
                onPressed: () {
                  controller!.clear();
                  onClear?.call();
                  onChanged?.call('');
                },
              )
            : null,
      ),
    );
  }
}

/// Standart kulüp seçici dropdown.
class SwanClubSelector extends StatelessWidget {
  const SwanClubSelector({
    super.key,
    required this.clubs,
    required this.selectedId,
    required this.onChanged,
    this.compact = false,
  });

  final List<({String id, String name, String branch})> clubs;
  final String selectedId;
  final ValueChanged<String> onChanged;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final c = context.swanColors;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: compact ? 8 : 10, vertical: compact ? 2 : 4),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: SwanRadiusTokens.control,
        border: Border.all(color: c.border),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: selectedId,
          isDense: true,
          borderRadius: SwanRadiusTokens.control,
          dropdownColor: c.surfaceElevated,
          icon: Icon(Icons.unfold_more, size: 18, color: c.textSecondary),
          items: [
            for (final club in clubs)
              DropdownMenuItem<String>(
                value: club.id,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.shield_outlined, size: 16, color: c.brandPrimary),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        club.name,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.labelLarge,
                      ),
                    ),
                  ],
                ),
              ),
          ],
          onChanged: (v) {
            if (v != null) onChanged(v);
          },
        ),
      ),
    );
  }
}

/// Filtre çip çubuğu.
class SwanFilterChipBar<T> extends StatelessWidget {
  const SwanFilterChipBar({
    super.key,
    required this.items,
    required this.selected,
    required this.onChanged,
  });

  final List<({T value, String label})> items;
  final T selected;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.swanColors;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final item in items) ...[
            ChoiceChip(
              label: Text(item.label),
              selected: item.value == selected,
              onSelected: (_) => onChanged(item.value),
              selectedColor: c.selectedBg,
              backgroundColor: c.surface,
              labelStyle: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: item.value == selected ? c.selectedText : c.textSecondary,
              ),
              side: BorderSide(
                color: item.value == selected ? c.selectedBorder : c.border,
              ),
              shape: RoundedRectangleBorder(borderRadius: SwanRadiusTokens.control),
              showCheckmark: false,
            ),
            const SizedBox(width: 8),
          ],
        ],
      ),
    );
  }
}
