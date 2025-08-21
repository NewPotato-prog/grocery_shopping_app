import 'package:grocery_shopping_app/models/categories_model.dart';
import 'package:grocery_shopping_app/utils/constants.dart';

Future<List<Category>> getAllCategories() async {
  try {
    final data = (await dio.get('/categories')).data as List;
    final categories = data.map((cat) => Category.fromJson(cat)).toList();
    return categories;
  } on Exception catch (e) {
    print('Error occurred : $e');
    return [];
  }
}

Future<Category?> getCategory(String id) async {
  try {
    final data = (await dio.get('/categories/$id')).data;
    final cat = Category.fromJson(data);
    return cat;
  } on Exception catch (e) {
    print('Error occurred : $e');
    return null;
  }
}
