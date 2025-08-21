import 'package:flutter/material.dart';
import 'package:grocery_shopping_app/models/user_model.dart';
import 'package:grocery_shopping_app/providers/app_state.dart';
import 'package:grocery_shopping_app/services/user_service.dart';
import 'package:grocery_shopping_app/theme.dart';
import 'package:grocery_shopping_app/widgets/back_btn.dart';
import 'package:grocery_shopping_app/widgets/add_to_cart.dart';
import 'package:grocery_shopping_app/widgets/product_card.dart';
import 'package:grocery_shopping_app/models/product_model.dart';
import 'package:grocery_shopping_app/services/seller_service.dart';
import 'package:grocery_shopping_app/services/product_service.dart';
import 'package:grocery_shopping_app/widgets/product_category_list.dart';
import 'package:provider/provider.dart';

class ProductPage extends StatefulWidget {
  final int productId;
  const ProductPage({super.key, required this.productId});

  @override
  State<ProductPage> createState() => _ProductPageState();
}

enum PanelTabs { details, support, reviews }

class MyTabBar extends StatefulWidget {
  final int sellerId;
  final String productDetails;
  const MyTabBar({
    super.key,
    required this.sellerId,
    required this.productDetails,
  });

  @override
  State<MyTabBar> createState() => _MyTabBarState();
}

class _MyTabBarState extends State<MyTabBar> {
  late final String productDetails;
  @override
  void initState() {
    productDetails = widget.productDetails;
    super.initState();
  }

  PanelTabs currentTab = PanelTabs.details;

  void setTab({required PanelTabs destination}) {
    setState(() {
      currentTab = destination;
    });
  }

  Widget tabView() {
    return StreamBuilder(
      stream: Stream.fromFuture(getSeller(widget.sellerId)),
      builder: (context, asyncSnapshot) {
        if (asyncSnapshot.hasData) {
          final seller = asyncSnapshot.data;

          return switch (currentTab) {
            PanelTabs.details => Text(productDetails),
            PanelTabs.support => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                seller!.website == null
                    ? Container()
                    : Text('Website : ${seller.website}'),
                Text('Phone : ${seller.phone}'),
                Text('Address : ${seller.address}'),
              ],
            ),
            PanelTabs.reviews => Text('Reviews'),
          };
        }
        return LinearProgressIndicator();
      },
    );
  }

  Widget tabOption({required String tabTitle, required PanelTabs dest}) {
    final isSelected = currentTab == dest;
    return TextButton(
      style: ButtonStyle(
        backgroundColor: WidgetStatePropertyAll(
          isSelected ? ThemeColors.primaryGreen : ThemeColors.secondaryWhite,
        ),
      ),
      onPressed: () => setTab(destination: dest),
      child: Text(
        tabTitle,
        style: Theme.of(context).textTheme.bodyMedium!.copyWith(
          color: isSelected
              ? ThemeColors.secondaryWhite
              : ThemeColors.primaryGreen,
        ),
      ),
    );
  }

  Widget tabBar() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        tabOption(tabTitle: 'Details', dest: PanelTabs.details),
        tabOption(tabTitle: 'Support', dest: PanelTabs.support),
        tabOption(tabTitle: 'Reviews', dest: PanelTabs.reviews),
      ],
    );
  }

  Widget tab() {
    return Container(
      padding: EdgeInsets.all(5),
      child: Column(
        spacing: 5,
        mainAxisSize: MainAxisSize.min,
        children: [tabBar(), tabView()],
      ),
    );
  }

  @override
  Widget build(context) {
    return tab();
  }
}

class _ProductPageState extends State<ProductPage> {
  bool? isProdFav;
  User? user;
  @override
  void initState() {
    user = context.read<AppState>().user;
    final token = context.read<AppState>().token;
    super.initState();

    if (token != null) {
      getFavoritesIds(token).then((favs) {
        final ids = favs.map((e) => e['pid']);
        setState(() {
          isProdFav = ids.contains(widget.productId);
        });
      });
    }
  }

  void toggleFavorite() {
    if (isProdFav != null && user != null) {
      final fav = {'uid': user?.id, 'pid': widget.productId};
      if (isProdFav == true) {
        setState(() {
          isProdFav = false;
        });
        removeFromFavorites(fav, user?.token ?? '');
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(infoPopup('Item Removed From Favorites', Colors.red));
        return;
      }
      addToFavorites(fav, user?.token ?? '');
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(infoPopup('Item Added To Favorites'));

      setState(() {
        isProdFav = true;
      });
    }
  }

  SnackBar infoPopup(String content, [Color? color]) {
    return SnackBar(
      duration: Duration(milliseconds: 1400),
      behavior: SnackBarBehavior.floating,
      content: Center(
        child: Text(
          content,
          style: TextStyle(color: color ?? ThemeColors.primaryGreen),
        ),
      ),
      backgroundColor: ThemeColors.primaryWhite,
    );
  }

  Widget productInfo(Product? product) {
    if (product == null) return Container();
    return Container(
      margin: EdgeInsets.only(top: 5),
      padding: EdgeInsets.all(2),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 5,
        children: [
          ClipRRect(
            borderRadius: BorderRadiusGeometry.circular(20),
            child: Image.network(product.image, height: 200),
          ),
          Text(
            product.name,
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
          ),

          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: IntrinsicHeight(
              child: FutureBuilder(
                future: getSeller(product.sellerId),
                builder: (context, asyncSnapshot) {
                  if (asyncSnapshot.hasData) {
                    final seller = asyncSnapshot.data;

                    return Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      mainAxisSize: MainAxisSize.max,
                      spacing: 5,
                      children: [
                        Container(
                          padding: EdgeInsets.all(3),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(50),
                            color: ThemeColors.primaryGreen,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,

                            children: [
                              Icon(
                                Icons.star,
                                color: ThemeColors.secondaryWhite,
                              ),
                              Text(
                                '4.5  ',
                                style: TextStyle(
                                  color: ThemeColors.primaryWhite,
                                ),
                              ),
                            ],
                          ),
                        ),
                        VerticalDivider(
                          color: ThemeColors.grey,
                          width: 1,
                          indent: 4,
                          endIndent: 4,
                          radius: BorderRadius.all(Radius.circular(10)),
                        ),
                        Text(
                          'Seller : ${seller!.name}',
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                        VerticalDivider(
                          color: ThemeColors.grey,
                          width: 1,
                          indent: 4,
                          endIndent: 4,
                          radius: BorderRadius.all(Radius.circular(10)),
                        ),
                        Text(
                          'Vendor : ${seller.vendor}',
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                      ],
                    );
                  }
                  if (asyncSnapshot.hasError) {
                    return Text('Error Occurred');
                  }
                  return SizedBox(
                    width: MediaQuery.of(context).size.width,
                    height: 200,
                    child: LinearProgressIndicator(),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: getProduct(widget.productId),
      builder: (context, asyncSnapshot) {
        if (asyncSnapshot.hasData) {
          final product = asyncSnapshot.data;
          return Scaffold(
            body: SafeArea(
              child: CustomScrollView(
                slivers: [
                  SliverToBoxAdapter(
                    child: Container(
                      margin: EdgeInsets.symmetric(horizontal: 5),
                      padding: EdgeInsets.all(5),
                      decoration: BoxDecoration(
                        color: ThemeColors.secondaryWhite,
                      ),
                      child: Stack(
                        alignment: Alignment.topLeft,
                        children: [
                          Column(
                            // mainAxisSize: MainAxisSize.min,
                            children: [
                              productInfo(product),

                              Divider(thickness: 2, indent: 4, endIndent: 4),

                              MyTabBar(
                                productDetails: product!.desc,
                                sellerId: product.sellerId,
                              ),

                              Divider(thickness: 2, indent: 4, endIndent: 4),

                              productCategoryHeader(
                                context,
                                categoryName: 'You Might Also Like',
                                id: product.catId,
                              ),
                            ],
                          ),
                          Align(
                            alignment: Alignment.bottomLeft,
                            child: backBtn(context),
                          ),
                          isProdFav == null
                              ? CircularProgressIndicator()
                              : Align(
                                  alignment: Alignment.bottomRight,
                                  child: IconButton(
                                    onPressed: () => toggleFavorite(),
                                    icon: Icon(
                                      isProdFav == true && isProdFav != null
                                          ? Icons.favorite
                                          : Icons.favorite_border,
                                      color: ThemeColors.primaryGreen,
                                    ),
                                  ),
                                ),
                        ],
                      ),
                    ),
                  ),
                  productsContainer(
                    context,
                    asyncSnapshot.data!.catId,
                    Axis.horizontal,
                  ),
                ],
              ),
            ),
            floatingActionButton: IconButton(
              style: ButtonStyle(
                backgroundColor: WidgetStatePropertyAll(
                  ThemeColors.primaryGreen,
                ),
              ),
              onPressed: () => addToCart(context, product),
              icon: Icon(Icons.add, color: ThemeColors.secondaryWhite),
            ),
            floatingActionButtonLocation:
                FloatingActionButtonLocation.centerDocked,
          );
        } else if (asyncSnapshot.hasError) {
          print(asyncSnapshot.error);
          return Text('Error Occurred');
        }
        return Container(
          decoration: BoxDecoration(color: ThemeColors.primaryWhite),
          child: Center(child: CircularProgressIndicator()),
        );
      },
    );
  }
}
