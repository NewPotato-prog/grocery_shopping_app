import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:grocery_shopping_app/theme.dart';

Widget backBtn(BuildContext context) {
  return Container(
    margin: EdgeInsets.symmetric(horizontal: 5, vertical: 5),
    padding: EdgeInsets.all(5),
    height: 30,
    width: 30,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: ThemeColors.primaryWhite,
      boxShadow: [
        BoxShadow(
          color: ThemeColors.shadow1,
          offset: Offset(0, 1),
          spreadRadius: 2,
          blurRadius: 4,
        ),
      ],
    ),
    child: IconButton(
      onPressed: () => context.pop(),
      iconSize: 20,
      icon: Icon(Icons.chevron_left),
      padding: EdgeInsets.zero,
    ),
  );
}
