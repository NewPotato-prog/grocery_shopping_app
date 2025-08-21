import 'package:flutter/material.dart';
import 'package:grocery_shopping_app/models/product_model.dart';
import 'package:grocery_shopping_app/services/product_service.dart';

class OrderCard extends StatefulWidget {
  const OrderCard({super.key, required this.items});

  final List items;

  @override
  State<OrderCard> createState() => _OrderCardState();
}

class _OrderCardState extends State<OrderCard> {
  late final List items;

  @override
  void initState() {
    items = widget.items;
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: 400, minHeight: 20),
      child: ListView.builder(
        shrinkWrap: true,
        itemCount: items.length,
        itemBuilder: (ctx, index) {
          return FutureBuilder(
            future: getProduct(items[index]['pid']),
            builder: (context, asyncSnapshot) {
              if (asyncSnapshot.hasData) {
                final Product? prod = asyncSnapshot.data;
                if (prod == null) {
                  return Text('Error occurred while fetching product details');
                }
                return Container(
                  margin: EdgeInsets.all(4),
                  padding: EdgeInsets.all(8),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            spacing: 10,
                            children: [
                              ConstrainedBox(
                                constraints: BoxConstraints(maxWidth: 80),
                                child: AspectRatio(
                                  aspectRatio: 16 / 9,
                                  child: ClipRRect(
                                    borderRadius: BorderRadiusGeometry.circular(
                                      25,
                                    ),
                                    child: Image.network(
                                      prod.image,
                                      cacheWidth:
                                          100 *
                                          MediaQuery.of(
                                            context,
                                          ).devicePixelRatio.round(),
                                    ),
                                  ),
                                ),
                              ),
                              Text(
                                prod.name,
                                style: Theme.of(
                                  context,
                                ).textTheme.headlineMedium,
                                maxLines: 1,
                                overflow: TextOverflow.fade,
                              ),
                            ],
                          ),
                          Container(
                            padding: EdgeInsets.all(4),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,

                              children: [
                                Text(
                                  '\u20B9${prod.price}',
                                  style: Theme.of(
                                    context,
                                  ).textTheme.headlineMedium,
                                ),
                                Text(
                                  'Qty : ${items[index]['qty']}',
                                  style: Theme.of(context).textTheme.bodyLarge,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              }
              return LinearProgressIndicator();
            },
          );
        },
      ),
    );
  }
}
