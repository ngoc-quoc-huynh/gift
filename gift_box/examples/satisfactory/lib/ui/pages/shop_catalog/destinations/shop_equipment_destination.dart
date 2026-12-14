import 'package:gift_box_satisfactory/domain/models/shop_item.dart';
import 'package:gift_box_satisfactory/ui/pages/shop_catalog/destinations/shop_destination.dart';

class const ShopEquipmentDestination({super.key}) extends ShopDestination {
  this
    : super(
        items: const [ShopItem.coffeeCup],
        detailRoute: .shopEquipmentDetail,
      );
}
