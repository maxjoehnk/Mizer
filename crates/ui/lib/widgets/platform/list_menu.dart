
import 'package:flutter/material.dart';
import 'package:mizer/consts.dart';
import 'package:mizer/platform/contracts/menu.dart';
import 'package:mizer/widgets/hoverable.dart';

class ListContextMenuPopup extends StatelessWidget {
  final Menu menu;

  const ListContextMenuPopup({super.key, required this.menu});

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      width: 192,
      height: menu.items.length * 40 + 4,
      decoration: BoxDecoration(
        color: Grey800,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: Grey500, width: 2),
      ),
      child: ListView.builder(
        itemCount: menu.items.length,
        itemBuilder: (context, i) {
          if (i >= menu.items.length) {
            return null;
          }
          return ListContextMenuButton(menu.items[i]);
        },
      ),
    );
  }
}

class ListContextMenuButton extends StatelessWidget {
  final MenuBaseItem item;

  const ListContextMenuButton(this.item, {super.key});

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
          height: 40,
          decoration: BoxDecoration(
            color: disabled == true ? Grey500 : (hovered ? Grey700 : Grey800),
          ),
          child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                SizedBox(
                    width: 48,
                    child: Icon(icon, color: hovered ? Colors.white : Colors.white54)),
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
