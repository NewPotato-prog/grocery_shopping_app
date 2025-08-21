import 'dart:convert';
import 'package:grocery_shopping_app/models/product_model.dart';
import 'package:isar/isar.dart';

part 'user_model.g.dart';

@collection
class User {
  Id? id = Isar.autoIncrement;
  late int uid;
  late String name;
  late String? pic;
  late String email;
  late String phone;
  late String? token;
  List<int> ordersId;
  List<int> favProdIds;

  User({
    required this.uid,
    required this.name,
    required this.pic,
    required this.email,
    required this.phone,
    required this.token,
    List<int>? getOrdersId,
    List<int>? getFavProdIds,
  }) : ordersId = getOrdersId ?? [],
       favProdIds = getFavProdIds ?? [];

  factory User.fromJson(Map<String, dynamic> json) => User(
    uid: json['id'],
    name: json['name'],
    pic: json['pic'],
    email: json['email'],
    phone: json['phone'],
    getOrdersId: json['orders'],
    getFavProdIds: json['favorites'],
    token: json['token'],
  );
}

class Order {
  final int? id;
  final List items; // [{count: int, pid : int}]
  final String? status;
  final String? date;

  const Order({this.id, required this.items, this.status, this.date});

  factory Order.fromJson(Map<String, dynamic> json) {
    final items = jsonDecode(jsonDecode(json['items']));
    return Order(
      id: json['id'],
      items: items,
      status: json['status'],
      date: json['created_at'],
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'items': jsonEncode(items),
    'status': status,
    'date': date,
  };
}

class Orders {
  final List<Order> orders;

  const Orders(this.orders);

  factory Orders.fromJson(List ordersList) =>
      Orders(ordersList.map((ord) => Order.fromJson(ord)).toList());

  String toJson() => jsonEncode(orders);
}

class Favorites {
  final List<Product> items;

  const Favorites(this.items);

  factory Favorites.fromJson(Map<String, dynamic> json) =>
      Favorites(json['items']);
}
