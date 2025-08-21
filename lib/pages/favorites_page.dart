import 'package:flutter/material.dart';
import 'package:grocery_shopping_app/providers/app_state.dart';
import 'package:grocery_shopping_app/services/user_service.dart';
import 'package:grocery_shopping_app/widgets/product_card.dart';
import 'package:provider/provider.dart';

class FavoritesPage extends StatefulWidget {
  const FavoritesPage({super.key});

  @override
  State<FavoritesPage> createState() => _FavoritesPageState();
}

class _FavoritesPageState extends State<FavoritesPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 15,
          children: [
            Center(
              child: Text(
                'Favorites',
                style: Theme.of(context).textTheme.headlineLarge,
              ),
            ),
            FutureBuilder(
              future: getFavoritesProducts(context.read<AppState>().token),
              builder: (context, snapshot) {
                if (snapshot.hasData) {
                  final favs = snapshot.data?.items ?? [];
                  final favProds = favs
                      .map((prod) => productCard(context, prod))
                      .toList();
                  return favs.isNotEmpty
                      ? Flexible(
                          child: GridView(
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 2,
                                  childAspectRatio: 0.8,
                                ),
                            semanticChildCount: favProds.length,
                            children: favProds,
                          ),
                        )
                      : Flexible(
                          child: Text(
                            'No item in favorites \u{1F494}',
                            style: Theme.of(context).textTheme.headlineMedium,
                          ),
                        );
                }
                if (snapshot.hasError) {
                  print(snapshot.error);
                  return Text('Error Occurred ');
                }
                return LinearProgressIndicator();
              },
            ),
          ],
        ),
      ),
    );
  }
}
