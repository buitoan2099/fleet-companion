import 'package:fleet_companion/shared/extensions/extensions.dart';
import 'package:fleet_companion/shared/theme/app_dimens.dart';
import 'package:fleet_companion/shared/ui/widgets/radio_card.dart';
import 'package:flutter/material.dart';

/// Một lựa chọn trong [ChoiceSheet].
typedef ChoiceOption<T> = ({T value, String title, String? subtitle});

/// Nội dung bottom sheet chọn-một: tiêu đề, gợi ý, các
/// `RadioCard`, nút "Áp dụng".
///
/// Lựa chọn chỉ là tạm trong sheet; **Áp dụng** mới gọi [onApply] rồi đóng.
/// Kéo xuống / chạm nền mờ → đóng, không đổi gì.
class ChoiceSheet<T> extends StatefulWidget {
  const ChoiceSheet({
    required this.title,
    required this.options,
    required this.selected,
    required this.onApply,
    this.hint,
    super.key,
  });

  final String title;
  final String? hint;
  final List<ChoiceOption<T>> options;
  final T selected;
  final ValueChanged<T> onApply;

  @override
  State<ChoiceSheet<T>> createState() => _ChoiceSheetState<T>();
}

class _ChoiceSheetState<T> extends State<ChoiceSheet<T>> {
  late T _picked = widget.selected;

  @override
  Widget build(BuildContext context) {
    final text = context.textTheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.md,
      children: [
        // Gợi ý "cách trên −6" so với gap 12 → nhóm riêng gap 6.
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 6,
          children: [
            Text(widget.title, style: text.titleLarge?.copyWith(fontSize: 20)),
            if (widget.hint case final hint?) Text(hint, style: text.bodySmall),
          ],
        ),
        for (final option in widget.options)
          RadioCard(
            title: option.title,
            subtitle: option.subtitle,
            selected: option.value == _picked,
            onTap: () => setState(() => _picked = option.value),
          ),
        // Nút cách trên 6 (cộng gap 12).
        Padding(
          padding: const EdgeInsets.only(top: 6),
          child: SizedBox(
            height: 56,
            child: FilledButton(
              onPressed: () {
                widget.onApply(_picked);
                Navigator.of(context).pop();
              },
              child: Text(context.lang.commonApply),
            ),
          ),
        ),
      ],
    );
  }
}
