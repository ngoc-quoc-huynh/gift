import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gift_keys/ui/blocs/value/value_cubit.dart';
import 'package:gift_keys/ui/resources/sizes.dart';
import 'package:gift_keys/ui/utils/build_context_extension.dart';
import 'package:gift_keys/ui/widgets/dialog/alert_action.dart';
import 'package:gift_keys/ui/widgets/dialog/radio_option.dart';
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
    required List<RadioDialogOption<T>> options,
    Key? key,
  }) => _Radio<T>(title: title, options: options, key: key);

  @protected
  static const titlePadding = EdgeInsets.only(
    top: Sizes.verticalPadding,
    left: Sizes.horizontalPadding,
    right: Sizes.horizontalPadding,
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
      content: ResponsiveBox(child: content),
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
      content: ResponsiveBox(child: content),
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
  required final List<RadioDialogOption<T>> options,
  super.key,
}) extends CustomDialog {
  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      contentPadding: CustomDialog.contentPadding,
      titlePadding: CustomDialog.titlePadding,
      title: Text(title),
      content: ResponsiveBox(
        child: BlocBuilder<ValueCubit<T>, T>(
          builder: (context, option) => RadioGroup<T>(
            onChanged: (value) => context.read<ValueCubit<T>>().update(value!),
            groupValue: option,
            child: Column(
              mainAxisSize: .min,
              children: options,
            ),
          ),
        ),
      ),
      actions: [
        const AlertDialogAction.cancel(),
        AlertDialogAction.confirm(
          result: () => context.read<ValueCubit<T>>().state,
        ),
      ],
    );
  }
}
