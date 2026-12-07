import 'package:gift_box_satisfactory/ui/i18n/translations.g.dart';
import 'package:gift_box_satisfactory/ui/utils/build_context_extension.dart';
import 'package:material_ui/material_ui.dart';

class const ShopCatalogPurchased({super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final primaryColor = theme.colorScheme.primary;

    return Row(
      mainAxisAlignment: .center,
      spacing: 5,
      children: [
        Icon(
          Icons.check,
          color: primaryColor,
        ),
        Text(
          context.t.pages.shopCatalog.purchased,
          style: theme.textTheme.bodyLarge?.copyWith(
            color: primaryColor,
            fontWeight: .w600,
          ),
        ),
      ],
    );
  }
}
