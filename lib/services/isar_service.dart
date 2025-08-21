import 'package:grocery_shopping_app/models/cart_model.dart';
import 'package:grocery_shopping_app/models/product_model.dart';
import 'package:grocery_shopping_app/models/user_model.dart';
import 'package:grocery_shopping_app/services/product_service.dart';
import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';

class IsarService {
  late final Future<Isar> db;

  IsarService() {
    db = openDB();
  }

  Future<Isar> openDB() async {
    final dir = await getApplicationDocumentsDirectory();
    if (Isar.instanceNames.isEmpty) {
      return await Isar.open(
        [UserSchema, CartItemSchema],
        directory: dir.path,
        inspector: true,
      );
    }
    return Isar.getInstance() as Isar;
  }

  Future<List<CartItem>> getCartItems() async {
    final isar = await db;
    List<CartItem> items = [];
    await isar.writeTxn(() async {
      items = await isar.cartItems.where().findAll();
    });

    return items;
  }

  Stream<List<CartItem>> listenToCartItems() async* {
    final isar = await db;
    yield* isar.cartItems.where().watch(fireImmediately: true);
  }

  Future<CartItem?> getItemById(int prodId) async {
    final isar = await db;
    late final CartItem? item;
    await isar.writeTxn(() async {
      item = await isar.cartItems
          .where()
          .filter()
          .prodIdEqualTo(prodId)
          .findFirst();
    });
    return item;
  }

  Stream<double?> listenToSubtotal() async* {
    final cart = await getCartItems();
    double sub = 0;
    for (var item in cart) {
      final prod = await getProduct(item.prodId) as Product;
      sub += prod.price * item.qty;
    }
    yield* Stream.value(sub);
  }

  Future<void> addToCart(int prodId) async {
    final isar = await db;
    final item = await getItemById(prodId);

    await isar.writeTxn(() async {
      if (item != null) item.qty += 1;

      await isar.cartItems.put(item ?? CartItem(prodId: prodId));
    });
  }

  Future<bool> removeFromCart(int prodId) async {
    final isar = await db;
    bool success = false;
    final item = await getItemById(prodId);
    await isar.writeTxn(() async {
      if (item != null) {
        await isar.cartItems.delete(item.id);
        success = true;
      }
    });
    return success;
  }

  Future<void> removeAllFromCart() async {
    final isar = await db;

    isar.writeTxn(() async {
      await isar.cartItems.clear();
    });
  }

  Future<void> incItemQty(int prodId) async {
    final isar = await db;
    final item = await getItemById(prodId);
    await isar.writeTxn(() async {
      if (item != null) {
        item.qty += 1;
        isar.cartItems.put(item);
      }
    });
  }

  Future<void> decItemQty(int prodId) async {
    final isar = await db;
    final item = await getItemById(prodId);
    if (item == null) return;
    await isar.writeTxn(() async {
      item.qty -= 1;
      isar.cartItems.put(item);
    });
  }

  Future<void> addUser(User user) async {
    final isar = await db;
    final oldUser = await getUserWithId(user.uid);
    final userExists = oldUser != null;
    if (userExists) return;
    await isar.writeTxn(() async {
      await isar.users.put(user);
    });
  }

  Future<void> removeUser(User? user) async {
    final isar = await db;
    if (user == null) return;
    await isar.writeTxn(() async {
      isar.users.filter().uidEqualTo(user.uid).deleteAll();
    });
  }

  Future<User?> getUserWithToken(String token) async {
    final isar = await db;
    User? user;
    isar.writeTxn(() async {
      user = await isar.users.where().filter().tokenEqualTo(token).findFirst();
    });
    return user;
  }

  Future<User?> getUserWithId(int uid) async {
    final isar = await db;
    User? user;
    await isar.writeTxn(() async {
      user = await isar.users.where().filter().uidEqualTo(uid).findFirst();
    });

    return user;
  }

  // Returns First User Token
  Future<String?> getToken() async {
    final isar = await db;
    String? tok;
    await isar.writeTxn(() async {
      tok = (await isar.users.where().findFirst())?.token;
      // return tok;
    });
    return tok;
  }

  Future<void> addToFavorites(Id id, int pid) async {
    final isar = await db;
    final user = await isar.users.get(id);
    final favs = user?.favProdIds ?? [];
    if (favs.contains(pid) || user == null) return;

    favs.add(pid);

    user.favProdIds = favs;
    isar.writeTxn(() async {
      isar.users.put(user);
    });
  }

  Future<void> removeFromFavorites(Id id, int pid) async {
    final isar = await db;
    final user = await isar.users.get(id);
    final favs = user?.favProdIds ?? [];
    if (!favs.contains(pid) || user == null) return;

    favs.remove(pid);

    user.favProdIds = favs;
    isar.writeTxn(() async {
      isar.users.put(user);
    });
  }

  Future<List<int>> getFavorites(int id) async {
    final user = await getUserWithId(id);
    return user?.favProdIds ?? [];
  }
}
