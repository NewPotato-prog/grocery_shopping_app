import 'package:flutter/material.dart';

class Category extends ChangeNotifier {
  final String name;
  final String icon;
  final String id;

  Category({required this.name, required this.icon, required this.id});

  factory Category.fromJson(Map<String, dynamic> json) =>
      Category(id: json['id'], name: json['name'], icon: json['icon']);

  Map<String, dynamic> toJson() => {'name': name, 'id': id, 'icon': icon};
}
