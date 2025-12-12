import 'package:flutter/material.dart';

PreferredSizeWidget customAppBar(String title, {List<Widget>? actions}) {
  return AppBar(
    backgroundColor: Colors.green,
    title: Text(
      title,
      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
    ),
    actions: actions,
  );
}
