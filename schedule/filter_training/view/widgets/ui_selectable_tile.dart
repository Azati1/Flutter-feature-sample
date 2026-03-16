import 'package:flutter/material.dart';
import 'package:ufavolley/presentation/extensions/context_extensions.dart';
import 'package:ufavolley/presentation/ui_kit/widgets/ui_checkbox.dart';

class UiSelectableTile extends StatelessWidget {
  const UiSelectableTile({
    super.key,
    required this.isSelected,
    this.isEnabled = true,
    required this.onChanged,
    required this.title,
  });

  final String title;
  final bool isSelected;
  final bool isEnabled;
  final void Function(bool) onChanged;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => isEnabled ? onChanged.call(!isSelected) : null,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Text(
                title,
                style: context.textStyles.bodyAccent.copyWith(
                  color: isEnabled ? null : context.colors.background700,
                ),
              ),
            ),
            const SizedBox(width: 8),
            UiCheckbox(
              value: isSelected,
              isEnabled: isEnabled,
              onChanged: (v) => onChanged.call(v == true),
            ),
          ],
        ),
      ),
    );
  }
}
