import 'package:flutter/material.dart';
import 'package:grocery_shopping_app/models/product_model.dart';
import 'package:grocery_shopping_app/providers/app_state.dart';
import 'package:grocery_shopping_app/theme.dart';
import 'package:provider/provider.dart';

void addToCart(BuildContext context, Product prod) {
  final infoPopup = SnackBar(
    duration: Duration(milliseconds: 1400),
    behavior: SnackBarBehavior.floating,
    content: Center(
      child: Text(
        'Item Added To cart!',
        style: TextStyle(color: ThemeColors.primaryGreen),
      ),
    ),
    backgroundColor: ThemeColors.primaryWhite,
  );
  context.read<AppState>().isar.addToCart(prod.id);
  ScaffoldMessenger.of(context).showSnackBar(infoPopup);
}
