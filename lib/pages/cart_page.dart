import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:grocery_shopping_app/models/user_model.dart';
import 'package:grocery_shopping_app/providers/app_state.dart';
import 'package:grocery_shopping_app/services/isar_service.dart';
import 'package:grocery_shopping_app/services/user_service.dart';
import 'package:grocery_shopping_app/theme.dart';
import 'package:grocery_shopping_app/widgets/back_btn.dart';
import 'package:grocery_shopping_app/widgets/cart_item_card.dart';
import 'package:grocery_shopping_app/widgets/components.dart';
import 'package:provider/provider.dart';

class CartPage extends StatefulWidget {
  const CartPage({super.key});

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  void confirmOrder() async {
    final dialog = AlertDialog.adaptive(
      title: Text('Order Confirmation'),
      content: Text(
        'Your total purchase amounts to ${((await isar.listenToSubtotal().first) ?? 0) + shippingFee}, do you wish you proceed with this order? ',
      ),
      actions: [
        TextButton(onPressed: () => context.pop(false), child: Text('No')),
        TextButton(onPressed: () => context.pop(true), child: Text('Yes')),
      ],
    );

    if (!mounted) return;

    final bool? confirm = await showDialog(
      context: context,
      builder: (ctx) => dialog,
    );

    final orderItems = await isar.getCartItems();
    if (confirm == false || confirm == null || !mounted) return;

    final order = Order(items: orderItems).toJson();

    placeOrder(order, context.read<AppState>().token);

    isar.removeAllFromCart();

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(infoSnackbar('Your order has been placed!'));
  }

  Widget checkoutToolBar(double subtotal) {
    final double total = subtotal + shippingFee;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 5, vertical: 5),
      margin: EdgeInsets.all(2),
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(40)),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 5,
        children: [
          Flexible(
            child: Container(
              // padding: EdgeInsets.all(3),
              margin: EdgeInsets.only(bottom: 3),
              child: TextField(
                onTapOutside: (event) =>
                    FocusManager.instance.primaryFocus!.unfocus(),
                decoration: InputDecoration(
                  contentPadding: EdgeInsets.symmetric(horizontal: 14),
                  filled: true,
                  hintText: 'Enter Promo Code',
                  fillColor: ThemeColors.shadow1,
                  suffixIcon: Container(
                    padding: EdgeInsets.all(5),
                    child: TextButton(
                      style: ButtonStyle(
                        padding: WidgetStatePropertyAll(
                          EdgeInsets.symmetric(vertical: 8, horizontal: 12),
                        ),
                        backgroundColor: WidgetStatePropertyAll(
                          ThemeColors.secondaryBlack,
                        ),
                      ),
                      onPressed: () => print('Validate promo code'),
                      child: Text(
                        'Apply Code',
                        style: Theme.of(context).textTheme.bodySmall!.copyWith(
                          color: ThemeColors.secondaryWhite,
                        ),
                      ),
                    ),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(50),
                    borderSide: BorderSide.none,
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(50),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Subtotal', style: Theme.of(context).textTheme.bodyMedium),
              Text(
                '\u20B9$subtotal',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
            ],
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Shipping Fee',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              Text(
                '\u20B9$shippingFee',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
            ],
          ),
          Divider(),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Total', style: Theme.of(context).textTheme.headlineMedium),
              Text(
                '\u20B9$total',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
            ],
          ),
          Container(
            width: double.infinity,
            margin: EdgeInsets.only(top: 5),
            decoration: BoxDecoration(
              color: ThemeColors.primaryGreen,
              shape: BoxShape.rectangle,
              borderRadius: BorderRadius.circular(50),
              boxShadow: [
                BoxShadow(
                  color: ThemeColors.shadow1,
                  offset: Offset(0, 1),
                  spreadRadius: 3,
                  blurRadius: 2,
                ),
              ],
            ),
            child: TextButton(
              style: ButtonStyle(
                backgroundColor: WidgetStatePropertyAll(
                  ThemeColors.primaryGreen,
                ),
              ),
              onPressed: () => confirmOrder(),
              child: Text(
                'Proceed to Payment',
                style: TextStyle(color: Colors.white),
              ),
            ),
          ),
        ],
      ),
    );
  }

  late final IsarService isar;
  final double shippingFee = 50.0;

  @override
  void initState() {
    isar = context.read<AppState>().isar;
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ThemeColors.primaryWhite,
      body: SafeArea(
        child: Container(
          margin: EdgeInsets.symmetric(horizontal: 5),
          padding: EdgeInsets.all(5),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Stack(
                children: [
                  Container(
                    margin: EdgeInsets.only(top: 8),
                    child: Center(
                      child: Text(
                        'Your Cart',
                        style: Theme.of(context).textTheme.headlineLarge,
                      ),
                    ),
                  ),
                  backBtn(context),
                ],
              ),
              StreamBuilder(
                stream: isar.listenToCartItems(),
                builder: (context, asyncSnapshot) {
                  if (asyncSnapshot.hasData) {
                    final items = asyncSnapshot.data;
                    return (items == null || items.isEmpty)
                        ? Center(
                            child: Text(
                              'No items in cart :(',
                              style: Theme.of(context).textTheme.headlineMedium,
                            ),
                          )
                        : Flexible(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Expanded(
                                  child: ListView.builder(
                                    scrollDirection: Axis.vertical,
                                    shrinkWrap: true,
                                    itemCount: items.length,
                                    itemBuilder: (context, index) {
                                      return CartItemCard(
                                        key: ValueKey(items[index].id),
                                        item: items[index],
                                      );
                                    },
                                  ),
                                ),
                                StreamBuilder(
                                  stream: isar.listenToSubtotal(),
                                  builder: (context, snapshot) {
                                    if (snapshot.hasData) {
                                      return checkoutToolBar(
                                        snapshot.data ?? 0,
                                      );
                                    }
                                    return Center(
                                      child:
                                          CircularProgressIndicator.adaptive(),
                                    );
                                  },
                                ),
                              ],
                            ),
                          );
                  }
                  return Center(child: CircularProgressIndicator.adaptive());
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
