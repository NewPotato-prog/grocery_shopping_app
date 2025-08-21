import 'package:flutter/material.dart';
import 'package:grocery_shopping_app/services/user_service.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:grocery_shopping_app/theme.dart';
import 'package:grocery_shopping_app/pages/home.dart';
import 'package:grocery_shopping_app/pages/cart_page.dart';
import 'package:grocery_shopping_app/pages/login_page.dart';
import 'package:grocery_shopping_app/pages/orders_page.dart';
import 'package:grocery_shopping_app/pages/signup_page.dart';
import 'package:grocery_shopping_app/pages/product_page.dart';
import 'package:grocery_shopping_app/pages/accounts_page.dart';
import 'package:grocery_shopping_app/providers/app_state.dart';
import 'package:grocery_shopping_app/pages/favorites_page.dart';
import 'package:grocery_shopping_app/services/isar_service.dart';
import 'package:grocery_shopping_app/widgets/navigation_bar.dart';

void main() async {
  Widget floatingActionButton(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: BoxBorder.all(color: ThemeColors.grey),
      ),
      child: Container(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: BoxBorder.all(color: ThemeColors.secondaryWhite),
        ),
        child: IconButton(
          onPressed: () => context.pushNamed('cart'),
          style: ButtonStyle(
            backgroundColor: WidgetStateColor.fromMap({
              WidgetState.any: ThemeColors.primaryGreen,
            }),
            foregroundColor: WidgetStateColor.fromMap({
              WidgetState.any: ThemeColors.primaryWhite,
            }),
            iconSize: WidgetStatePropertyAll(35),
          ),
          icon: Icon(Icons.shopping_cart_outlined),
        ),
      ),
    );
  }

  runApp(
    MultiProvider(
      providers: [ChangeNotifierProvider(create: (context) => AppState())],
      builder: (context, child) {
        return Selector<AppState, String?>(
          selector: (ctx, state) => state.token,
          builder: (context, value, child) {
            // Things to do at app start up
            context.read<AppState>().setIsarService(IsarService());
            context.read<AppState>().isar.getToken().then((onToken) {
              if (!context.mounted || onToken == null) return;
              context.read<AppState>().setToken(onToken);
              // Set user
              getUser(onToken).then((onUser) {
                if (context.mounted && onUser != null) {
                  onUser.token = onToken;
                  context.read<AppState>().setUser(onUser);
                }
              });
            });
            final router = GoRouter(
              routes: <RouteBase>[
                GoRoute(
                  path: '/',
                  name: 'login',
                  redirect: (context, state) {
                    if (value != null) {
                      return '/home';
                    } else {
                      return '/';
                    }
                  },
                  pageBuilder: (context, state) {
                    return MaterialPage(child: LoginPage());
                  },
                ),
                GoRoute(
                  path: '/signup',
                  name: 'signup',
                  pageBuilder: (context, state) =>
                      MaterialPage(child: SignupPage()),
                ),
                GoRoute(
                  path: '/home',
                  name: 'home',
                  pageBuilder: (context, state) {
                    return MaterialPage(
                      child: Scaffold(
                        body: SafeArea(
                          child:
                              [
                                Home(),
                                FavoritesPage(),
                                Placeholder(), // For sized box in navigation bar...
                                OrdersPage(),
                                AccountsPage(),
                              ][context.select<AppState, int>(
                                (state) => state.currentPageIndex,
                              )],
                        ),
                        bottomNavigationBar: SafeArea(child: MyNavigationBar()),
                        floatingActionButton: floatingActionButton(context),
                        floatingActionButtonLocation:
                            FloatingActionButtonLocation.miniCenterDocked,
                        resizeToAvoidBottomInset:
                            false, // To hide floating button when keyboard appears
                      ),
                    );
                  },
                ),
                GoRoute(
                  path: '/product/:id',
                  name: 'product',
                  pageBuilder: (context, state) {
                    int productId = int.parse(state.pathParameters['id'] ?? '');
                    return MaterialPage(
                      child: ProductPage(productId: productId),
                    );
                  },
                ),
                GoRoute(
                  path: '/cart',
                  name: 'cart',
                  pageBuilder: (context, state) =>
                      MaterialPage(child: CartPage()),
                ),
              ],
            );
            return MaterialApp.router(
              debugShowCheckedModeBanner: false,
              routerConfig: router,
              theme: Themes.lightTheme,
            );
          },
        );
      },
    ),
  );
}
