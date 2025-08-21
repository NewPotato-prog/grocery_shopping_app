class Product {
  final int id;
  final String catId;
  final int sellerId;
  final String name;
  final String image;
  final String shortDesc;
  final String desc;
  final num price;
  final String perQty;

  Product({
    required this.id,
    required this.catId,
    required this.sellerId,
    required this.name,
    required this.image,
    required this.shortDesc,
    required this.desc,
    required this.price,
    required this.perQty,
  });

  factory Product.fromJson(Map<String, dynamic> json) => Product(
    id: json['id'],
    name: json['name'],
    shortDesc: json['short_desc'],
    price: json['price'],
    perQty: json['qty_unit'],
    sellerId: json['seller_id'],
    image: json['image'],
    desc: json['desc'],
    catId: json['cat_id'],
  );
}

class Seller {
  final int id;
  final String name;
  final String vendor;
  final String address;
  final String phone;
  final String? website;

  const Seller({
    required this.address,
    required this.vendor,
    required this.phone,
    required this.name,
    required this.id,
    this.website,
  });

  factory Seller.fromJson(Map<String, dynamic> json) => Seller(
    name: json['name'],
    vendor: json['vendor'],
    address: json['address'],
    phone: json['phone'],
    website: json['website'],
    id: json['id'],
  );
}
