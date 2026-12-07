import 'package:gift_box_satisfactory/domain/models/shop_item_id.dart';
import 'package:gift_box_satisfactory/ui/pages/shop_catalog/destinations/shop_destination.dart';
import 'package:gift_box_satisfactory/ui/router/app_route.dart';

class ShopEquipmentDestination extends ShopDestination {
  const ShopEquipmentDestination({super.key})
    : super(
        ids: const [ShopItemId.coffeeCup],
        detailRoute: AppRoute.shopEquipmentDetail,
      );
}
