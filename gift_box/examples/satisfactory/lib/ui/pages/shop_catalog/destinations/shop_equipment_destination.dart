import 'package:gift_box_satisfactory/domain/models/shop_item_id.dart';
import 'package:gift_box_satisfactory/ui/pages/shop_catalog/destinations/shop_destination.dart';

class const ShopEquipmentDestination({super.key}) extends ShopDestination {
  this
    : super(
        ids: const [ShopItemId.coffeeCup],
        detailRoute: .shopEquipmentDetail,
      );
}
