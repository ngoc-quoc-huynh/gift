import 'package:gift_box_satisfactory/domain/models/shop_item.dart';
import 'package:gift_box_satisfactory/ui/pages/shop_catalog/destinations/shop_destination.dart';

class const ShopSpecialsDestination({super.key}) extends ShopDestination {
  this
    : super(
        items: const [
          ShopItem.ada,
          ShopItem.reset,
          ShopItem.musicTape,
        ],
        detailRoute: .shopSpecialsDetail,
      );
}
