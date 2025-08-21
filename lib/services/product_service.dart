import 'package:grocery_shopping_app/models/product_model.dart';
import 'package:grocery_shopping_app/utils/constants.dart';
import 'package:grocery_shopping_app/utils/sanitize.dart';

Future<List<Product>> getAllProducts() async {
  try {
    final data = (await dio.get('/products')).data as List;
    return generateProductList(data);
  } on Exception catch (e) {
    print('Error occurred : $e');
    return [];
  }
}

Future<Product?> getProduct(int id) async {
  try {
    final data = (await dio.get('/products/$id')).data;
    return generateProduct(data);
  } on Exception catch (e) {
    print('Error occurred : $e');
    return null;
  }
}

Future<List<Product>> getProductByQuery(String query) async {
  try {
    final data = (await dio.get('/products/q/$query')).data;
    return generateProductList(data);
  } on Exception catch (e) {
    print('Error occurred : $e');
    return [];
  }
}

Future<List<Product>> getProductByCategory(String catId) async {
  try {
    final data = (await dio.get('/products/cat/$catId')).data;
    return generateProductList(data);
  } on Exception catch (e) {
    print('Error occurred : $e');
    return [];
  }
}

Future<String?> createProduct(Product data) async {
  try {
    final resp = await dio.post('/products', data: data);
    return resp.statusMessage;
  } on Exception catch (e) {
    print('Error occurred : $e');
    return null;
  }
}

updateProduct(int id, Product data) async {
  try {
    return await dio.patchUri(Uri.dataFromString('products/$id'), data: data);
  } on Exception catch (e) {
    print('Error occurred : $e');
    return null;
  }
}

deleteProduct(int id) async {
  try {
    return await dio.delete('products/$id');
  } on Exception catch (e) {
    print('Error occurred : $e');
    return null;
  }
}
