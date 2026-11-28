import 'package:gift_box_satisfactory/domain/models/shop_item_id.dart';
import 'package:gift_box_satisfactory/ui/pages/shop_catalog/destinations/body.dart';
import 'package:gift_box_satisfactory/ui/router/route.dart';

class ShopSpecialsDestination extends ShopDestination {
  const ShopSpecialsDestination({super.key})
    : super(
        ids: const [
          ShopItemId.ada,
          ShopItemId.musicTape,
          ShopItemId.reset,
        ],
        detailRoute: AppRoute.shopSpecialsDetail,
      );
}
