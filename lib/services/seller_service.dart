import 'package:grocery_shopping_app/models/product_model.dart';
import 'package:grocery_shopping_app/utils/constants.dart';

Future<List<Seller>> getAllSellers() async {
  try {
    final data = (await dio.get('/sellers')).data as List;
    final sellers = data.map((seller) => Seller.fromJson(seller)).toList();
    return sellers;
  } on Exception catch (e) {
    print('Error occurred : $e');
    return [];
  }
}

Future<Seller?> getSeller(int id) async {
  try {
    final data = (await dio.get('/sellers/$id')).data;
    final seller = Seller.fromJson(data);
    return seller;
  } on Exception catch (e) {
    print('Error occurred : $e');
    return null;
  }
}
