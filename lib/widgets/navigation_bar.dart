import 'package:flutter/material.dart';
import 'package:grocery_shopping_app/providers/app_state.dart';
import 'package:provider/provider.dart';

class MyNavigationBar extends StatefulWidget {
  const MyNavigationBar({super.key});

  @override
  State<MyNavigationBar> createState() => _MyNavigationBarState();
}

class _MyNavigationBarState extends State<MyNavigationBar> {
  final Map<int, String> pages = {
    0: '/',
    1: '/favorites',
    2: '/orders',
    // because of sized box in between...
    4: '/account',
  };
  Widget navBarLayout() {
    final currentPageIndex = context.select<AppState, int>(
      (state) => state.currentPageIndex,
    );
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 8),
      child: NavigationBar(
        selectedIndex: currentPageIndex,
        onDestinationSelected: (value) {
          if (currentPageIndex == value) return;
          context.read<AppState>().setPageIndex(value);
        },
        destinations: [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.favorite_outline),
            selectedIcon: Icon(Icons.favorite),
            label: 'Favorites',
          ),
          SizedBox(width: 40),
          NavigationDestination(
            icon: Icon(Icons.note_outlined),
            selectedIcon: Icon(Icons.note),
            label: 'Orders',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Account',
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return navBarLayout();
  }
}

class NavOption extends StatefulWidget {
  final int id;
  final Icon icon;
  final bool? isSelected;
  final String? label;
  const NavOption({
    super.key,
    required this.id,
    required this.icon,
    this.isSelected,
    this.label,
  });

  @override
  State<NavOption> createState() => _NavOptionState();
}

class _NavOptionState extends State<NavOption> {
  late final Icon icon;
  late final bool isSelected;
  late final String label;

  @override
  void initState() {
    icon = widget.icon;
    isSelected = widget.isSelected ?? false;
    label = widget.label ?? '';
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(onPressed: () => {}, icon: icon),
        label == '' ? Container() : Text(label),
      ],
    );
  }
}
