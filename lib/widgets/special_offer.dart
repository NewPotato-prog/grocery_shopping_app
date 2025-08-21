import 'package:flutter/material.dart';
import 'package:grocery_shopping_app/theme.dart';

class SpecialOffer extends StatelessWidget {
  const SpecialOffer({super.key});

  @override
  Widget build(BuildContext context) {
    //TODO : Make it into list view
    /* 
      * Offer object will contain offer, tagline and image fields 
      * Layout probably won't be dynamic... It'll require a separate class / function
     */
    // final img = 'https://wallpaperaccess.com/full/2792583.jpg';
    /* final img =
        'https://midwestcommunity.org/wp-content/uploads/2018/02/Groceries-ThinkstockPhotos-836782690.jpg'; */
    final img =
        'https://www.tastingtable.com/img/gallery/13-most-affordable-grocery-stores-in-2023/l-intro-1679073677.jpg';

    final txtShadow = Shadow(
      color: ThemeColors.shadow2,
      offset: Offset(1, 1),
      blurRadius: 3,
    );
    return Container(
      margin: EdgeInsets.all(5),
      padding: EdgeInsets.all(8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 10,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Special Offers',
              style: Theme.of(context).textTheme.headlineLarge,
            ),
          ),
          Stack(
            children: [
              Opacity(
                opacity: 0.85,
                child: Align(
                  alignment: Alignment.center,
                  child: ClipRRect(
                    borderRadius: BorderRadiusGeometry.circular(30),
                    child: Image.network(
                      img,
                      height: 200,
                      fit: BoxFit.fill,
                      cacheHeight:
                          200 * MediaQuery.of(context).devicePixelRatio.round(),
                    ),
                  ),
                ),
              ),
              Container(
                margin: EdgeInsets.only(left: 14, top: 10),
                alignment: Alignment.center,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text(
                      'Get UpTo 35% Off!',
                      style: Theme.of(
                        context,
                      ).textTheme.headlineLarge!.copyWith(shadows: [txtShadow]),
                    ),
                    Text(
                      '100% guaranteed all fresh grocery items!',
                      softWrap: true,
                      style: Theme.of(
                        context,
                      ).textTheme.bodyMedium!.copyWith(shadows: [txtShadow]),
                    ),
                    Container(
                      margin: EdgeInsets.only(top: 85),
                      alignment: Alignment.center,
                      child: TextButton(
                        // TODO
                        onPressed: () => print('Offers Page'),
                        style: ButtonStyle(
                          backgroundColor: WidgetStateColor.fromMap({
                            WidgetState.any: ThemeColors.primaryGreen,
                          }),
                        ),
                        child: Text(
                          'Shop Now',
                          style: Theme.of(context).textTheme.headlineSmall!
                              .copyWith(color: ThemeColors.primaryWhite),
                        ),
                      ),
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
}
