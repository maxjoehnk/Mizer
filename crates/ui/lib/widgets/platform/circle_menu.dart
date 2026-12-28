
import 'package:flutter/material.dart';
import 'package:mizer/consts.dart';
import 'package:mizer/extensions/list_extensions.dart';
import 'package:mizer/platform/contracts/menu.dart';
import 'package:mizer/widgets/hoverable.dart';

const double gridContextMenuSize = 80;

class CircleContextMenuPopup extends StatelessWidget {
  final List<int> emptyFields = const [4];

  final Menu menu;

  const CircleContextMenuPopup({super.key, required this.menu});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: gridContextMenuSize * 3,
      height: gridContextMenuSize * 3,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.all(Radius.circular(gridContextMenuSize * 3)),
      ),
      child: CustomMultiChildLayout(delegate: CircleMenuLayoutDelegate(menu.items.length),
        children: menu.items.mapEnumerated((item, i) => LayoutId(id: i, child: CircleContextMenuButton(item))).toList(),
      ),
    );
  }
}

class CircleContextMenuButton extends StatelessWidget {
  final MenuBaseItem item;

  const CircleContextMenuButton(this.item, {super.key});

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

class CircleMenuLayoutDelegate extends MultiChildLayoutDelegate {
  final int length;

  CircleMenuLayoutDelegate(this.length);

  @override
  void performLayout(Size size) {
    // TODO: implement performLayout
  }

  @override
  bool shouldRelayout(covariant CircleMenuLayoutDelegate oldDelegate) {
    return oldDelegate.length != length;
  }
}
