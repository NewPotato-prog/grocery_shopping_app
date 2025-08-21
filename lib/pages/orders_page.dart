import 'package:flutter/material.dart';
import 'package:grocery_shopping_app/models/user_model.dart';
import 'package:grocery_shopping_app/providers/app_state.dart';
import 'package:grocery_shopping_app/services/user_service.dart';
import 'package:grocery_shopping_app/theme.dart';
import 'package:grocery_shopping_app/widgets/order_card.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

class OrdersPage extends StatefulWidget {
  const OrdersPage({super.key});

  @override
  State<OrdersPage> createState() => _OrdersPageState();
}

class _OrdersPageState extends State<OrdersPage> {
  Widget orderTextRow(
    String title,
    String value, {
    TextStyle? titleStyle,
    TextStyle? valueStyle,
  }) {
    return Row(
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.bodyMedium?.merge(titleStyle),
        ),
        Text(
          value,
          style: Theme.of(context).textTheme.bodySmall?.merge(valueStyle),
        ),
      ],
    );
  }

  int? selectedPid;
  Widget orderInfo(Order order) {
    final orderDate = DateFormat(
      "MMM dd, yyyy",
    ).format(DateTime.parse(order.date ?? ''));

    final isSelected = selectedPid == order.id;

    return TapRegion(
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        padding: EdgeInsets.all(4),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(15),
          color: ThemeColors.secondaryWhite,
          boxShadow: [
            BoxShadow(
              color: ThemeColors.shadow1.withValues(alpha: 0.2),
              blurRadius: 10,
              spreadRadius: 0.2,
            ),
          ],
        ),
        child: Center(
          child: Column(
            spacing: 5,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    orderTextRow(
                      '',
                      orderDate,
                      valueStyle: TextStyle(
                        inherit: true,
                        color: ThemeColors.grey,
                      ),
                    ),
                    IconButton(
                      onPressed: () {
                        setState(() {
                          selectedPid = !isSelected ? order.id : null;
                        });
                      },
                      style: ButtonStyle(
                        padding: WidgetStatePropertyAll(EdgeInsets.zero),
                        backgroundColor: WidgetStatePropertyAll(
                          isSelected
                              ? ThemeColors.secondaryWhite
                              : ThemeColors.primaryWhite,
                        ),
                      ),
                      isSelected: isSelected,
                      selectedIcon: Icon(Icons.arrow_drop_up),
                      icon: Icon(Icons.arrow_drop_down),
                    ),
                  ],
                ),
              ),

              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  orderTextRow(
                    'Status : ',
                    order.status ?? '',
                    valueStyle: TextStyle(
                      color: ThemeColors.primaryGreen,
                      inherit: true,
                    ),
                  ),
                ],
              ),

              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 18.0,
                  vertical: 10,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  // spacing: 30,
                  children: [
                    orderTextRow('Order ID : ', order.id.toString()),
                    orderTextRow('Items : ', '${order.items.length}'),
                  ],
                ),
              ),
              isSelected ? OrderCard(items: order.items) : Container(),
            ],
          ),
        ),
      ),
    );
  }

  FutureBuilder<Orders?> ordersList() {
    return FutureBuilder(
      future: getOrders(context.read<AppState>().token ?? ''),
      builder: (context, snapshot) {
        if (snapshot.hasData) {
          final orders = snapshot.data?.orders;
          if (orders == null || orders.isEmpty) {
            return Flexible(child: Text('No Orders Yet \u2639'));
          }
          return Flexible(
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: orders.length,
              itemBuilder: (context, index) {
                final order = orders[index];
                return orderInfo(order);
              },
            ),
          );
        }
        return ConstrainedBox(
          constraints: BoxConstraints(maxHeight: 20),
          child: CircularProgressIndicator.adaptive(),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: 15,
          children: [
            Center(
              child: Text(
                'Your Orders',
                style: Theme.of(context).textTheme.headlineLarge,
              ),
            ),
            ordersList(),
          ],
        ),
      ),
    );
  }
}
