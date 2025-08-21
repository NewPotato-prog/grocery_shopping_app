import 'package:grocery_shopping_app/models/product_model.dart';

List<Product> generateProductList(List data) {
  return data.map((prod) => Product.fromJson(prod)).toList();
}

Product generateProduct(dynamic data) {
  return Product.fromJson(data);
}
