import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:grocery_shopping_app/theme.dart';
import 'package:grocery_shopping_app/models/cart_model.dart';
import 'package:grocery_shopping_app/providers/app_state.dart';
import 'package:grocery_shopping_app/services/product_service.dart';

class CartItemCard extends StatefulWidget {
  final CartItem item;
  const CartItemCard({super.key, required this.item});

  @override
  State<CartItemCard> createState() => _CartItemCardState();
}

class _CartItemCardState extends State<CartItemCard> {
  late final CartItem item = widget.item;
  late final String itemShortDesc;
  late final num itemBasePrice;
  late final String itemName;
  late final String itemImg;
  bool hasProduct = false;
  bool gotProduct = false;
  late num itemNetPrice;
  late final int prodId;
  late int itemQty;

  @override
  void initState() {
    prodId = widget.item.prodId;
    itemQty = widget.item.qty;

    getProduct(prodId).then((prod) {
      if (prod == null) {
        setState(() {
          hasProduct = false;
          gotProduct = true;
        });
        return;
      }
      itemName = prod.name;
      itemImg = prod.image;
      itemBasePrice = prod.price;
      itemShortDesc = prod.shortDesc;
      itemNetPrice = itemQty * itemBasePrice;

      setState(() {
        gotProduct = true;
        hasProduct = true;
      });
    });

    super.initState();
  }

  Widget conformationDialog() {
    return AlertDialog(
      title: Text('Remove Item'),
      content: Text('Are you sure you want to remove item from cart?'),
      actions: [
        TextButton(onPressed: () => context.pop(), child: Text('No')),
        TextButton(onPressed: () => context.pop(true), child: Text('Yes')),
      ],
    );
  }

  void incItemQty() {
    setState(() {
      itemQty++;
      itemNetPrice = itemBasePrice * itemQty;
      context.read<AppState>().isar.incItemQty(prodId);
    });
  }

  void decItemQty() async {
    if (itemQty == 1) {
      final remove = await showDialog(
        context: context,
        builder: (context) => conformationDialog(),
      );
      if (remove && mounted) {
        context.read<AppState>().isar.removeFromCart(prodId);
      }
      return;
    }
    setState(() {
      itemQty--;
      itemNetPrice = itemBasePrice * itemQty;
      context.read<AppState>().isar.decItemQty(prodId);
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!gotProduct) return Center(child: CircularProgressIndicator.adaptive());
    if (!hasProduct) {
      return Center(child: Text('Error Occurred while fetching product : ('));
    }
    return Dismissible(
      key: widget.key ?? Key(item.id.toString()),
      onDismissed: (direction) {
        if (direction == DismissDirection.endToStart) {
          context.read<AppState>().isar.removeFromCart(prodId);
        }
      },
      background: Container(color: ThemeColors.secondaryWhite),
      secondaryBackground: Container(
        color: Colors.red,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Container(
              margin: EdgeInsets.symmetric(horizontal: 20),
              padding: EdgeInsets.all(4),
              child: Icon(Icons.delete),
            ),
          ],
        ),
      ),
      child: Container(
        padding: EdgeInsets.all(5),
        margin: EdgeInsets.all(8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          color: ThemeColors.secondaryWhite,
          boxShadow: [
            BoxShadow(
              color: ThemeColors.shadow1.withOpacity(0.2),
              blurRadius: 6,
              spreadRadius: 0.1,
              blurStyle: BlurStyle.normal,
              // offset: Offset(3, 3),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 8,
          children: [
            Container(
              margin: EdgeInsets.all(5),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
              ),
              clipBehavior: Clip.hardEdge,
              child: Image.network(
                itemImg,
                width: 90,
                cacheWidth:
                    90 * MediaQuery.of(context).devicePixelRatio.round(),
              ),
            ),
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Expanded(
                        child: Text(
                          itemName,
                          style: Theme.of(context).textTheme.headlineMedium,
                        ),
                      ),
                      IconButton(
                        style: ButtonStyle(
                          padding: WidgetStatePropertyAll(EdgeInsets.zero),
                        ),
                        iconSize: 20,
                        onPressed: () async {
                          final remove = await showDialog(
                            context: context,
                            builder: (context) => conformationDialog(),
                          );
                          if (remove && context.mounted) {
                            context.read<AppState>().isar.removeFromCart(
                              prodId,
                            );
                          }
                        },
                        icon: Icon(
                          Icons.delete_forever_outlined,
                          color: Colors.orange,
                        ),
                      ),
                    ],
                  ),
                  Text(
                    itemShortDesc,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '\u20B9 $itemNetPrice',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            onPressed: () {
                              decItemQty();
                            },
                            icon: Icon(Icons.remove),
                          ),
                          Text('$itemQty'),
                          IconButton(
                            onPressed: () {
                              incItemQty();
                            },
                            icon: Icon(Icons.add),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
