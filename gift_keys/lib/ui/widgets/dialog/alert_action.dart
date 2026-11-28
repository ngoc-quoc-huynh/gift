import 'package:gift_keys/static/i18n/translations.g.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

sealed class const AlertDialogAction({super.key}) extends StatelessWidget {
  const factory cancel({Key? key}) = _Cancel;

  const factory confirm({
    required Object Function() result,
    Key? key,
  }) = _Confirm;
}

final class const _Cancel({super.key}) extends AlertDialogAction {
  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: () => context.pop(),
      child: Text(context.t.general.cancel),
    );
  }
}

final class const _Confirm({required final Object Function() result, super.key})
    extends AlertDialogAction {
  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: () => context.pop(result.call()),
      child: Text(context.t.general.ok),
    );
  }
}
