import 'package:flutter/material.dart';
import 'package:grocery_shopping_app/models/user_model.dart';
import 'package:grocery_shopping_app/services/isar_service.dart';

class AppState extends ChangeNotifier {
  User? user;
  String? token;
  int currentPageIndex = 0;
  String selectedCatId = 'all';
  late final IsarService isar;
  bool hasSetIsar = false;

  /*  AppState() {
    
  } */
  void setToken(String? newToken) {
    if (newToken != null) token = newToken;
    notifyListeners();
  }

  void setIsarService(IsarService? isarService) {
    if (isarService != null && !hasSetIsar) {
      isar = isarService;
      hasSetIsar = true;
    }
  }

  void setUser(User? newUser) {
    if (newUser != null) user = newUser;
    notifyListeners();
  }

  void logout() {
    user = null;
    token = null;
    notifyListeners();
  }

  void changeCategory(String id) {
    selectedCatId = id;
    notifyListeners();
  }

  void setPageIndex(int i) {
    currentPageIndex = i;
    notifyListeners();
  }
}
