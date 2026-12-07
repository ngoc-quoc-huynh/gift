import 'package:gift_box_satisfactory/domain/models/shop_item_id.dart';
import 'package:gift_box_satisfactory/ui/pages/shop_catalog/destinations/shop_destination.dart';

class const ShopSpecialsDestination({super.key}) extends ShopDestination {
  this
    : super(
        ids: const [
          ShopItemId.ada,
          ShopItemId.musicTape,
          ShopItemId.reset,
        ],
        detailRoute: .shopSpecialsDetail,
      );
}
