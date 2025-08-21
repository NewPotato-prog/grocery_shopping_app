import 'package:grocery_shopping_app/models/categories_model.dart';
import 'package:grocery_shopping_app/providers/app_state.dart';
import 'package:grocery_shopping_app/services/category_service.dart';
import 'package:grocery_shopping_app/theme.dart';
import 'package:provider/provider.dart';
import 'package:flutter/material.dart';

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
              Provider.of<AppState>(context, listen: false).changeCategory(id),
          child: Text('View All', style: TextStyle(color: ThemeColors.grey)),
        ),
      ],
    ),
  );
}

class CategoryList extends StatefulWidget {
  const CategoryList({super.key});

  @override
  State<CategoryList> createState() => _CategoryListState();
}

class _CategoryListState extends State<CategoryList> {
  @override
  void initState() {
    super.initState();
  }

  Widget categoryItem(BuildContext context, Category category) {
    final selected = context.read<AppState>().selectedCatId == category.id;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 5, vertical: 2),
      margin: EdgeInsets.symmetric(horizontal: 5),

      child: Column(
        spacing: 5,
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Container(
            decoration: BoxDecoration(
              color: selected == true
                  ? ThemeColors.primaryGreen
                  : ThemeColors.secondaryWhite,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  offset: Offset(0, 3),
                  color: ThemeColors.shadow1,
                  blurRadius: 0.4,
                ),
              ],
            ),
            child: Container(
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(50),
              ),
              child: Image.asset(
                category.icon,
                width: 50,
                height: 50,
                fit: BoxFit.cover,
              ),
            ),
          ),
          Text(category.name, style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: getAllCategories(),
      builder: (context, snapshot) {
        final categories = snapshot.data;
        if (categories == null) return LinearProgressIndicator();
        // ? Both Implementations are fine I guess... ListView is more flexible however
        return /* Wrap(
          children:
              snapshot.data
                  ?.map(
                    (cat) => TapRegion(
                      onTapInside: (event) =>
                          context.read<AppState>().changeCategory(cat.id),
                      child: categoryItem(context, cat),
                    ),
                  )
                  .toList() ??
              [],
        ); */ ListView.builder(
          shrinkWrap: true,
          itemCount: categories.length,
          scrollDirection: Axis.horizontal,
          itemBuilder: (BuildContext context, int index) {
            final category = categories[index];
            return TapRegion(
              onTapInside: (event) =>
                  context.read<AppState>().changeCategory(category.id),
              child: categoryItem(context, category),
            );
          },
        );
      },
    );
  }
}
