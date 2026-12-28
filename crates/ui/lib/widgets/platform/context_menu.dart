import 'package:flutter/material.dart';
import 'package:mizer/platform/platform.dart';
import 'package:mizer/widgets/popup/popup_route.dart';

import 'circle_menu.dart';
import 'list_menu.dart';

class ContextMenu extends StatelessWidget {
  final Widget? child;
  final Menu menu;
  final bool grid;

  const ContextMenu({this.child, required this.menu, this.grid = false, Key? key})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onSecondaryTapDown: (details) => Navigator.of(context).push(grid
          ? MizerPopupRoute(
              position: details.globalPosition,
              center: true,
              size: Size.square(circleContextMenuSize * 3 + 2),
              child: CircleContextMenuPopup(menu: menu))
          : MizerPopupRoute(
              position: details.globalPosition, child: ListContextMenuPopup(menu: menu))),
      child: child,
    );
  }
}
