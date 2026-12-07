import 'package:gift_box_satisfactory/domain/models/shop_item_id.dart';
import 'package:gift_box_satisfactory/domain/models/shop_item_meta.dart';
import 'package:gift_box_satisfactory/ui/i18n/translations.g.dart';
import 'package:gift_box_satisfactory/ui/pages/shop_catalog/shop_catalog_purchased.dart';
import 'package:gift_box_satisfactory/ui/router/app_route.dart';
import 'package:gift_box_satisfactory/ui/utils/build_context_extension.dart';
import 'package:gift_box_satisfactory/ui/utils/shop_item_id_extension.dart';
import 'package:gift_box_satisfactory/ui/widgets/asset_image.dart';
import 'package:gift_box_satisfactory/ui/widgets/coupon_display.dart';
import 'package:material_ui/material_ui.dart' hide Route;

class const ShopCatalogItem({
  required final ShopItemMeta meta,
  required final AppRoute detailRoute,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final textTheme = context.textTheme;
    const fontWeight = FontWeight.w600;
    final id = ShopItemId.byId(meta.id);

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 250),
        child: Card(
          child: IgnorePointer(
            ignoring: meta.isPurchased,
            child: InkWell(
              onTap: () => context.goRoute(
                detailRoute,
                pathParameters: {'id': meta.id},
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Stack(
                  clipBehavior: .none,
                  alignment: Alignment.topCenter,
                  children: [
                    Column(
                      spacing: 20,
                      children: [
                        SizedBox(
                          height: id.catalogHeight / 2,
                        ),
                        Text(
                          id.name(context.t),
                          style: textTheme.titleLarge?.copyWith(
                            fontWeight: fontWeight,
                          ),
                          textAlign: .center,
                        ),
                        const Divider(thickness: 2),
                        switch (meta.isPurchased) {
                          false => CouponDisplay.small(amount: meta.price),
                          true => const ShopCatalogPurchased(),
                        },
                      ],
                    ),
                    Positioned(
                      top: -id.catalogHeight / 2,
                      child: CustomAssetImage(
                        asset: id.image,
                        height: id.catalogHeight,
                        isDisabled: meta.isPurchased,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
