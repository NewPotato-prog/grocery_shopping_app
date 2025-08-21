import 'package:flutter/material.dart';
import 'package:grocery_shopping_app/providers/app_state.dart';
import 'package:grocery_shopping_app/theme.dart';
import 'package:provider/provider.dart';

Widget productCategoryHeader(
  BuildContext context, {
  required String categoryName,
  required String id,
}) {
  return Container(
    margin: EdgeInsets.symmetric(horizontal: 5),
    padding: EdgeInsets.all(8),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(categoryName, style: Theme.of(context).textTheme.headlineLarge),
        TextButton(
          onPressed: () =>
              Provider.of<AppState>(context, listen: false).selectedCatId = id,
          child: Text('View All', style: TextStyle(color: ThemeColors.grey)),
        ),
      ],
    ),
  );
}
