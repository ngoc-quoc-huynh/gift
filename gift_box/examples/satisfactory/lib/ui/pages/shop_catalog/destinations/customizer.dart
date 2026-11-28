import 'package:gift_box_satisfactory/domain/models/shop_item_id.dart';
import 'package:gift_box_satisfactory/ui/pages/shop_catalog/destinations/body.dart';
import 'package:gift_box_satisfactory/ui/router/route.dart';

class ShopCustomizerDestination extends ShopDestination {
  const ShopCustomizerDestination({super.key})
    : super(
        ids: const [ShopItemId.darkMode, ShopItemId.germanDrive],
        detailRoute: AppRoute.shopCustomizerDetail,
      );
}
