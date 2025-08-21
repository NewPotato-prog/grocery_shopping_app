import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:grocery_shopping_app/models/product_model.dart';
import 'package:grocery_shopping_app/services/product_service.dart';
import 'package:grocery_shopping_app/theme.dart';
import 'package:grocery_shopping_app/widgets/add_to_cart.dart';

Widget productCard(BuildContext context, Product prod) {
  return GestureDetector(
    onTapUp: (event) => context.push('/product/${prod.id}', extra: prod),
    child: Container(
      padding: EdgeInsets.all(8),
      margin: EdgeInsets.all(5),
      width: 180,
      decoration: BoxDecoration(
        color: ThemeColors.secondaryWhite,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            blurRadius: 2,
            color: ThemeColors.shadow1,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        spacing: 2,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AspectRatio(
            aspectRatio: 16 / 9,
            child: ClipRRect(
              borderRadius: BorderRadiusGeometry.circular(10),
              child: Image.network(
                prod.image,
                fit: BoxFit.cover,
                cacheHeight:
                    180 * MediaQuery.of(context).devicePixelRatio.round(),
              ),
            ),
          ),
          Text(prod.name, style: Theme.of(context).textTheme.headlineMedium),
          Text(
            prod.shortDesc,
            style: Theme.of(context).textTheme.bodySmall,
            overflow: TextOverflow.ellipsis,
            maxLines: 2,
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Text(
                    '\u20B9 ${prod.price.toString()}',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  Text(
                    '/${prod.perQty}',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                ],
              ),
              IconButton(
                style: ButtonStyle(
                  backgroundColor: WidgetStateColor.fromMap({
                    WidgetState.any: ThemeColors.primaryBlack,
                  }),
                ),
                onPressed: () {
                  addToCart(context, prod);
                },
                icon: Icon(Icons.add, color: ThemeColors.secondaryWhite),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}

Widget productsContainer(
  BuildContext context,
  String catId, [
  Axis? direction,
]) {
  return FutureBuilder(
    future: getProductByCategory(catId),
    builder: (context, snapshot) {
      if (snapshot.hasData) {
        return SliverToBoxAdapter(
          child: SizedBox(
            height: 300,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              shrinkWrap: true,
              itemCount: snapshot.data!.length,
              itemBuilder: (context, index) {
                return productCard(context, snapshot.data![index]);
              },
            ),
          ),
        );
      } else if (snapshot.hasError) {
        return SliverToBoxAdapter(child: Text('Error Occurred'));
      } else {
        return SliverToBoxAdapter(child: LinearProgressIndicator());
      }
    },
  );
}
