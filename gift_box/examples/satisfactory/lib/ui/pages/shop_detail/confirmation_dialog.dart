import 'package:gift_box_satisfactory/static/i18n/translations.g.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class ShopItemConfirmationDialog extends StatelessWidget {
  const ShopItemConfirmationDialog({
    required this.name,
    required this.price,
    super.key,
  });

  final String name;
  final int price;

  static Future<bool> show({
    required BuildContext context,
    required String name,
    required int price,
  }) async {
    final hasBought = await showDialog<bool>(
      context: context,
      builder: (_) => ShopItemConfirmationDialog(
        price: price,
        name: name,
      ),
    );

    return hasBought ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final translations = context.t.pages.shopItem.confirmationDialog;
    return AlertDialog(
      title: Text(
        translations.title(name: name),
      ),
      content: Text(
        translations.content(
          price: price,
          name: name,
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => context.pop(false),
          child: Text(translations.cancel),
        ),
        TextButton(
          onPressed: () => context.pop(true),
          child: Text(translations.buy),
        ),
      ],
    );
  }
}
