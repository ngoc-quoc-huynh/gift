import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gift_box_satisfactory/domain/models/shop_item.dart';
import 'package:gift_box_satisfactory/ui/blocs/purchased_items/purchased_items_cubit.dart';
import 'package:gift_box_satisfactory/ui/pages/shop_catalog/shop_catalog_item.dart';
import 'package:gift_box_satisfactory/ui/resources/sizes.dart';
import 'package:gift_box_satisfactory/ui/router/app_route.dart';
import 'package:material_ui/material_ui.dart';

abstract class const ShopDestination({
  required final List<ShopItem> items,
  required final AppRoute detailRoute,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PurchasedItemsCubit, PurchasedItemsState>(
      builder: (context, state) => switch (state) {
        PurchasedItemsLoadInProgress() => const SizedBox.shrink(),
        PurchasedItemsLoadOnSuccess(items: final purchasedItems) =>
          ListView.builder(
            padding: const EdgeInsets.only(
              left: Sizes.horizontalPadding,
              right: Sizes.horizontalPadding,
              bottom: Sizes.verticalPadding,
              top: Sizes.verticalPadding * 2,
            ),
            itemBuilder: (context, index) => Padding(
              padding: EdgeInsets.only(
                bottom: switch (index == items.length - 1) {
                  false => 50,
                  true => 0,
                },
              ),
              child: ShopCatalogItem(
                item: items[index],
                isPurchased: purchasedItems.contains(items[index]),
                detailRoute: detailRoute,
              ),
            ),
            itemCount: items.length,
          ),
      },
    );
  }
}
