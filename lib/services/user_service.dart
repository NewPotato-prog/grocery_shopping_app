import 'package:grocery_shopping_app/models/product_model.dart';
import 'package:grocery_shopping_app/models/user_model.dart';
import 'package:grocery_shopping_app/services/product_service.dart';
import 'package:grocery_shopping_app/utils/constants.dart';

Future<User?> getUser(String? token) async {
  try {
    final res = await dio.get('/user/', options: getAuthOptions(token));
    final user = User.fromJson(res.data);
    return user;
  } catch (e) {
    print('Error Occurred While getting user data $e');
    return null;
  }
}

Future<List> getFavoritesIds(String? token) async {
  try {
    final favs =
        (await dio.get('/user/favorites/', options: getAuthOptions(token))).data
            as List;
    return favs;
  } catch (e) {
    print('Error Occurred while getting favorites Ids : $e');
    return [];
  }
}

Future<Favorites?> getFavoritesProducts(String? token) async {
  try {
    final res = await getFavoritesIds(token);
    final List<Product> favProds = [];
    for (var i = 0; i < res.length; i++) {
      var prod = await getProduct(res[i]['pid']);
      if (prod != null) favProds.add(prod);
    }

    return Favorites(favProds);
  } catch (e) {
    print('Error occurred while fetching favorite product : $e');
    return null;
  }
}

Future<void> deleteUser(String? token) async {
  try {
    await dio.delete('/user', options: getAuthOptions(token));
  } catch (e) {
    print('error Occurred while deleting user : $e');
  }
}

Future<void> addToFavorites(Map<String, dynamic> fav, String token) async {
  try {
    dio.post('/user/favorites', data: fav, options: getAuthOptions(token));
  } catch (e) {
    print('Error Occurred while adding to favs');
  }
}

Future<void> removeFromFavorites(Map<String, dynamic> fav, String token) async {
  try {
    dio.delete('/user/favorites', data: fav, options: getAuthOptions(token));
  } catch (e) {
    print('Error Occurred while removing from favs');
  }
}

Future<Orders?> getOrders(String token) async {
  try {
    final res = (await dio.get(
      '/user/orders/',
      options: getAuthOptions(token),
    )).data;
    return Orders.fromJson(res);
  } catch (e, trace) {
    print('Error occurred while fetching Orders : $e');
    print('Trace : $trace');
    return null;
  }
}

Future<void> placeOrder(order, String? token) async {
  try {
    await dio.post('/user/orders', options: getAuthOptions(token), data: order);
  } catch (e) {
    print('Error occurred while placing order : $e');
  }
}
