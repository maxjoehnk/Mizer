
import 'package:flutter/material.dart';
import 'package:mizer/consts.dart';
import 'package:mizer/platform/contracts/menu.dart';
import 'package:mizer/widgets/hoverable.dart';

const double gridContextMenuSize = 80;

class GridContextMenuPopup extends StatelessWidget {
  final List<int> emptyFields = const [4];

  final Menu menu;

  const GridContextMenuPopup({super.key, required this.menu});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: gridContextMenuSize * 3 + 2,
      height: gridContextMenuSize * 3 + 2,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
      ),
      child: GridView.builder(
        itemCount: 9,
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          mainAxisSpacing: 1,
          crossAxisSpacing: 1,
        ),
        itemBuilder: (context, i) {
          if (emptyFields.contains(i)) {
            return Container();
          }
          int j = i;
          for (var value in emptyFields) {
            if (i > value) {
              j--;
            }
          }
          if (j >= menu.items.length) {
            return null;
          }
          return GridContextMenuButton(menu.items[j]);
        },
      ),
    );
  }
}

class GridContextMenuButton extends StatelessWidget {
  final MenuBaseItem item;

  const GridContextMenuButton(this.item, {super.key});

  @override
  Widget build(BuildContext context) {
    if (item is MenuItem) {
      MenuItem menuItem = item as MenuItem;
      return _button(context,
          title: menuItem.label,
          icon: menuItem.icon,
          onTap: menuItem.action,
          disabled: menuItem.disabled);
    }
    if (item is SubMenu) {
      SubMenu menu = item as SubMenu;
      return _button(context, title: menu.title);
    }

    return Container();
  }

  Widget _button(BuildContext context,
      {required String title, Function()? onTap, IconData? icon, bool? disabled}) {
    return Hoverable(
        builder: (hovered) => Container(
          width: gridContextMenuSize,
          height: gridContextMenuSize,
          decoration: BoxDecoration(
            color: disabled == true ? Grey900 : (hovered ? Grey700 : Grey500),
          ),
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (icon != null) Icon(icon, color: hovered ? Colors.white : Colors.white54),
                Text(title, textAlign: TextAlign.center)
              ]),
        ),
        onTap: () {
          Navigator.of(context).pop();
          if (onTap != null) {
            onTap();
          }
        },
        disabled: disabled ?? false);
  }
}
