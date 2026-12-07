import 'package:gift_box_satisfactory/ui/widgets/dialog/alert_dialog_action.dart';
import 'package:gift_box_satisfactory/ui/widgets/dialog/dialog.dart';
import 'package:gift_box_satisfactory/ui/widgets/dialog/radio_dialog_option.dart';
import 'package:material_ui/material_ui.dart';

class RadioDialog<T extends Object> extends StatefulWidget {
  const RadioDialog({
    required this.title,
    required this.initialValue,
    required this.options,
    super.key,
  });

  final String title;
  final T initialValue;
  final List<RadioDialogOption<T>> options;

  @override
  State<RadioDialog<T>> createState() => _RadioDialogState<T>();
}

class _RadioDialogState<T extends Object> extends State<RadioDialog<T>> {
  late T _selected = widget.initialValue;

  @override
  Widget build(BuildContext context) {
    return CustomDialog.alert(
      title: widget.title,
      content: RadioGroup<T>(
        groupValue: _selected,
        onChanged: (value) => setState(() => _selected = value!),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: widget.options,
        ),
      ),
      actions: [
        const AlertDialogAction.cancel(),
        AlertDialogAction.confirm(result: _selected),
      ],
    );
  }
}
