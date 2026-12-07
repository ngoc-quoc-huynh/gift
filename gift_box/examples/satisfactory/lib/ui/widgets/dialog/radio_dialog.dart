import 'package:gift_box_satisfactory/ui/widgets/dialog/alert_dialog_action.dart';
import 'package:gift_box_satisfactory/ui/widgets/dialog/dialog.dart';
import 'package:gift_box_satisfactory/ui/widgets/dialog/radio_dialog_option.dart';
import 'package:material_ui/material_ui.dart';

class const RadioDialog<T extends Object>({
  required final String title,
  required final T initialValue,
  required final List<RadioDialogOption<T>> options,
  super.key,
}) extends StatefulWidget {
  @override
  State<RadioDialog<T>> createState() => _RadioDialogState<T>();
}

class _RadioDialogState<T extends Object>() extends State<RadioDialog<T>> {
  late T _selected = widget.initialValue;

  @override
  Widget build(BuildContext context) {
    return CustomDialog.alert(
      title: widget.title,
      content: RadioGroup<T>(
        groupValue: _selected,
        onChanged: (value) => setState(() => _selected = value!),
        child: Column(
          mainAxisSize: .min,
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
