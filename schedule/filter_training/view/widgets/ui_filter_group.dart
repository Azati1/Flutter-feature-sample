import 'dart:math';

import 'package:flutter/material.dart';
import 'package:ufavolley/generated/l10n.dart';
import 'package:ufavolley/presentation/extensions/context_extensions.dart';
import 'package:ufavolley/presentation/features/home/pages/schedule/filter_training/view/filter_parameter.dart';
import 'package:ufavolley/presentation/features/home/pages/schedule/filter_training/view/widgets/ui_selectable_tile.dart';

class UiFilterGroup<T> extends StatefulWidget {
  const UiFilterGroup({
    super.key,
    required this.title,
    required this.items,
    required this.titleBuilder,
    required this.onChanged,
  });

  final String title;
  final List<FilterParameter<T>> items;
  final String Function(T) titleBuilder;
  final void Function(T, bool) onChanged;

  @override
  State<UiFilterGroup<T>> createState() => _UiFilterGroupState<T>();
}

class _UiFilterGroupState<T> extends State<UiFilterGroup<T>> {
  bool _expanded = false;

  static const _showAllButtonVisibleIfItemsMoreThan = 5;

  @override
  Widget build(BuildContext context) {
    final length = _expanded
        ? widget.items.length
        : widget.items.toList().sublist(0, min(widget.items.length, _showAllButtonVisibleIfItemsMoreThan)).length;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: context.colors.background0,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                widget.title,
                style: context.textStyles.body.copyWith(color: context.colors.background800),
              ),
              const SizedBox(height: 12),
              ...List.generate(length, (index) {
                final item = widget.items.toList()[index];
                return UiSelectableTile(
                  isSelected: item.isSelected,
                  isEnabled: item.isAvailable,
                  onChanged: (v) => widget.onChanged.call(item.parameter, v),
                  title: widget.titleBuilder.call(item.parameter),
                );
              }),
              if (!_expanded && widget.items.length > _showAllButtonVisibleIfItemsMoreThan)
                InkWell(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Text(
                      S.of(context).showAll,
                      style: context.textStyles.body.copyWith(
                        color: context.colors.primary500,
                      ),
                    ),
                  ),
                  onTap: () {
                    setState(() {
                      _expanded = true;
                    });
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }
}
