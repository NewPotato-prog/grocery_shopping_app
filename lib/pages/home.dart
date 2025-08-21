import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:grocery_shopping_app/theme.dart';
import 'package:grocery_shopping_app/models/user_model.dart';
import 'package:grocery_shopping_app/providers/app_state.dart';
import 'package:grocery_shopping_app/widgets/product_card.dart';
import 'package:grocery_shopping_app/widgets/category_list.dart';
import 'package:grocery_shopping_app/widgets/special_offer.dart';
import 'package:grocery_shopping_app/services/product_service.dart';
import 'package:grocery_shopping_app/services/category_service.dart';

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  Widget topBar(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(top: 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          UserProfile(),
          IconButton(
            onPressed: () {
              // Show notification dialog and animate
            },
            icon: Icon(
              Icons.notifications_none_outlined /* color: Colors.white */,
            ),
            style: ButtonStyle(
              padding: WidgetStatePropertyAll(EdgeInsets.zero),
              backgroundColor: WidgetStateColor.fromMap({
                WidgetState.any: ThemeColors.primaryWhite,
              }),
              foregroundColor: WidgetStateColor.fromMap({
                WidgetState.any: ThemeColors.primaryBlack,
              }),
            ),
          ),
        ],
      ),
    );
  }

  Widget searchBar() {
    return TapRegion(
      onTapOutside: (event) => FocusManager.instance.primaryFocus!.unfocus(),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: 48),
        child: SearchAnchor.bar(
          isFullScreen: false,
          onClose: () => FocusManager.instance.primaryFocus!.unfocus(),
          barHintText: 'Search here...',
          suggestionsBuilder: (context, controller) async {
            final searchResults = await getProductByQuery(controller.text);
            return List<Widget>.generate(
              searchResults.length,
              (int index) => Center(
                child: TextButton(
                  onPressed: () =>
                      context.push('/product/${searchResults[index].id}'),
                  child: Text(searchResults[index].name),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget appHeader(BuildContext context) {
    return Stack(
      alignment: Alignment.bottomCenter,
      children: [
        Container(
          padding: EdgeInsets.all(8),
          margin: EdgeInsets.only(bottom: 50),
          decoration: BoxDecoration(
            color: ThemeColors.primaryBlack,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(15),
              topRight: Radius.circular(15),
              bottomLeft: Radius.circular(40),
              bottomRight: Radius.circular(40),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: 15,
            children: [
              topBar(context),
              searchBar(),
              // Some extra space for bg color
              SizedBox(height: 30),
            ],
          ),
        ),
        Container(
          height: 95,
          margin: EdgeInsets.symmetric(horizontal: 5, vertical: 3),
          padding: EdgeInsets.all(5),
          child: CategoryList(),
        ),
      ],
    );
  }

  final TextEditingController controller = TextEditingController();

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final selectedCatId = context.select<AppState, String>(
      (value) => value.selectedCatId,
    );
    return CustomScrollView(
      slivers: [
        SliverList(
          delegate: SliverChildListDelegate([
            appHeader(context),
            selectedCatId == 'all' ? SpecialOffer() : Container(),
          ]),
        ),
        selectedCatId == 'all'
            ? FutureBuilder(
                future: (getAllCategories()),
                builder: (context, catSnapshot) {
                  if (catSnapshot.hasData) {
                    return SliverList.builder(
                      itemCount: catSnapshot.data!.length,
                      itemBuilder: (context, index) {
                        final catData = catSnapshot.data![index];
                        return FutureBuilder(
                          future: getProductByCategory(catData.id),
                          builder: (context, prodSnap) {
                            if (prodSnap.hasData) {
                              final data = prodSnap.data;
                              if (data == null) {
                                return Text('No Products found');
                              }
                              final prods = data
                                  .map((prod) => productCard(context, prod))
                                  .toList();
                              return Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  productCategoryHeader(
                                    context,
                                    categoryName: catData.name,
                                    id: catData.id,
                                  ),
                                  Wrap(children: prods.sublist(0, 4)),
                                ],
                              );
                            }
                            return LinearProgressIndicator();
                          },
                        );
                      },
                    );
                  }
                  return SliverToBoxAdapter(child: LinearProgressIndicator());
                },
              )
            : FutureBuilder(
                future: getProductByCategory(selectedCatId),
                builder: (context, snapshot) {
                  if (snapshot.hasData) {
                    return SliverToBoxAdapter(
                      child: Wrap(
                        alignment: WrapAlignment.center,
                        spacing: 5,
                        children: snapshot.data!
                            .map((prod) => productCard(context, prod))
                            .toList(),
                      ),
                    );
                  } else if (snapshot.hasError) {
                    return SliverToBoxAdapter(child: Text('Error Occurred'));
                  }
                  return SliverToBoxAdapter(child: LinearProgressIndicator());
                },
              ),
      ],
    );
  }
}

class UserProfile extends StatefulWidget {
  const UserProfile({super.key});

  @override
  State<UserProfile> createState() => _UserProfileState();
}

class _UserProfileState extends State<UserProfile> {
  User? user;

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    user ??= context.select<AppState, User?>((state) => state.user);
    if (user != null) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 10,
        children: [
          ClipOval(
            child: Image.network(
              user?.pic ?? 'https://httpbin.org/image',
              height: 40,
              width: 40,
              cacheHeight: 40 * MediaQuery.of(context).devicePixelRatio.round(),
              cacheWidth: 40 * MediaQuery.of(context).devicePixelRatio.round(),
            ),
          ),

          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Welcome',
                style: Theme.of(context).textTheme.bodySmall!.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w300,
                ),
              ),
              Text(
                user!.name,
                style: Theme.of(
                  context,
                ).textTheme.headlineSmall!.copyWith(color: Colors.white),
              ),
            ],
          ),
        ],
      );
    }
    return CircularProgressIndicator();
  }
}
