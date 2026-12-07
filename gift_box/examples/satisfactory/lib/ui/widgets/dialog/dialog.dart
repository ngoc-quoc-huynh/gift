import 'package:gift_box_satisfactory/ui/resources/sizes.dart';
import 'package:gift_box_satisfactory/ui/widgets/dialog/alert_dialog_action.dart';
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
}

class const _Alert({
  required final String title,
  required final Widget content,
  required final List<AlertDialogAction> actions,
  super.key,
}) extends CustomDialog {
  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(title),
      titlePadding: _titlePadding,
      content: content,
      contentPadding: _contentPadding,
      actions: actions,
    );
  }

  static const _titlePadding = EdgeInsets.only(
    top: Sizes.verticalPadding,
    left: Sizes.horizontalPadding,
    right: Sizes.horizontalPadding,
  );
  static const _contentPadding = EdgeInsets.only(
    top: Sizes.verticalPadding,
    bottom: Sizes.verticalPadding / 2,
  );
}

class const _Normal({
  required final String title,
  required final Widget content,
  required final Widget action,
  super.key,
}) extends CustomDialog {
  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Row(
        crossAxisAlignment: .start,
        children: [
          Expanded(
            child: Text(title),
          ),
          const CloseButton(),
        ],
      ),
      content: content,
      actionsAlignment: .center,
      actions: [action],
    );
  }
}
