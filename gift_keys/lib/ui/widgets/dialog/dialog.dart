import 'package:gift_keys/ui/resources/sizes.dart';
import 'package:gift_keys/ui/utils/build_context_extension.dart';
import 'package:gift_keys/ui/widgets/dialog/alert_dialog_action.dart';
import 'package:gift_keys/ui/widgets/dialog/radio_dialog_option.dart';
import 'package:gift_keys/ui/widgets/responsive_box.dart';
import 'package:material_ui/material_ui.dart';

sealed class const CustomDialog({super.key}) extends StatelessWidget {
  const factory alert({
    required String title,
    required Widget content,
    required List<AlertDialogAction> actions,
    Key? key,
  }) = _Alert;

  const factory normal({
    required String title,
    required Widget content,
    required Widget action,
    Key? key,
  }) = _Normal;

  static CustomDialog radio<T extends Object>({
    required String title,
    required T initialValue,
    required List<RadioDialogOption<T>> options,
    Key? key,
  }) => _Radio<T>(
    title: title,
    initialValue: initialValue,
    options: options,
    key: key,
  );

  @protected
  static const titlePadding = EdgeInsets.only(
    top: Sizes.verticalPadding,
    left: Sizes.horizontalPadding,
    right: Sizes.horizontalPadding,
  );

  static const _textPadding = EdgeInsets.symmetric(
    horizontal: Sizes.horizontalPadding,
  );

  @protected
  static const contentPadding = EdgeInsets.only(
    top: Sizes.verticalPadding,
    bottom: Sizes.verticalPadding / 2,
  );
}

final class const _Alert({
  required final String title,
  required final Widget content,
  required final List<AlertDialogAction> actions,
  super.key,
}) extends CustomDialog {
  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      contentPadding: CustomDialog.contentPadding,
      titlePadding: CustomDialog.titlePadding,
      title: Text(title),
      content: ResponsiveBox(
        child: Padding(padding: CustomDialog._textPadding, child: content),
      ),
      actions: actions,
    );
  }
}

final class const _Normal({
  required final String title,
  required final Widget content,
  required final Widget action,
  super.key,
}) extends CustomDialog {
  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      contentPadding: CustomDialog.contentPadding,
      titlePadding: CustomDialog.titlePadding,
      title: Row(
        mainAxisAlignment: .spaceBetween,
        children: [Text(title), const CloseButton()],
      ),
      content: ResponsiveBox(
        child: Padding(padding: CustomDialog._textPadding, child: content),
      ),
      actionsAlignment: .center,
      actionsPadding: context.dialogTheme.actionsPadding?.add(
        const EdgeInsets.only(bottom: Sizes.verticalPadding / 2),
      ),
      actions: [action],
    );
  }
}

final class const _Radio<T extends Object>({
  required final String title,
  required final T initialValue,
  required final List<RadioDialogOption<T>> options,
  super.key,
}) extends CustomDialog {
  @override
  Widget build(BuildContext context) => _RadioBody<T>(
    title: title,
    initialValue: initialValue,
    options: options,
  );
}

class const _RadioBody<T extends Object>({
  required final String title,
  required final T initialValue,
  required final List<RadioDialogOption<T>> options,
}) extends StatefulWidget {
  @override
  State<_RadioBody<T>> createState() => _RadioBodyState<T>();
}

class _RadioBodyState<T extends Object>() extends State<_RadioBody<T>> {
  late T _selected = widget.initialValue;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      contentPadding: CustomDialog.contentPadding,
      titlePadding: CustomDialog.titlePadding,
      title: Text(widget.title),
      content: ResponsiveBox(
        child: RadioGroup<T>(
          onChanged: (value) => setState(() => _selected = value!),
          groupValue: _selected,
          child: Column(
            mainAxisSize: .min,
            children: widget.options,
          ),
        ),
      ),
      actions: [
        const AlertDialogAction.cancel(),
        AlertDialogAction.confirm(result: () => _selected),
      ],
    );
  }
}
