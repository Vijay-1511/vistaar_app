import 'package:flutter/material.dart';

PreferredSizeWidget customAppBar(String title, {List<Widget>? actions}) {
  return AppBar(
    title: Text(title),
    actions: actions,
  );
}
