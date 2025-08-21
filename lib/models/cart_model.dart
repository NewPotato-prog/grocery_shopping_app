import 'package:isar/isar.dart';

part 'cart_model.g.dart';

@collection
class CartItem {
  Id id = Isar.autoIncrement;
  final int prodId;
  int qty;

  CartItem({required this.prodId, this.qty = 1});

  factory CartItem.fromJson(Map<String, dynamic> json) =>
      CartItem(prodId: json['pid'] ?? json['id'], qty: json['qty']);

  Map<String, dynamic> toJson() => {'pid': prodId, 'qty': qty};

  void increaseQty() {
    qty += 1;
  }

  void decreaseQty() {
    qty -= 1;
  }
}
