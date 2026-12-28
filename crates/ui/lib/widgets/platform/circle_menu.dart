import 'dart:math';

import 'package:flutter/material.dart';
import 'package:mizer/consts.dart';
import 'package:mizer/extensions/list_extensions.dart';
import 'package:mizer/platform/contracts/menu.dart';
import 'package:mizer/widgets/hoverable.dart';
import 'package:vector_math/vector_math.dart' show radians;
import 'package:vector_math/vector_math_64.dart' show Vector2;

const double circleContextMenuSize = 80;

class CircleContextMenuPopup extends StatelessWidget {
  final List<int> emptyFields = const [4];

  final Menu menu;

  const CircleContextMenuPopup({super.key, required this.menu});

  @override
  Widget build(BuildContext context) {
    double degreePerItem = 360 / menu.items.length;
    return Container(
      width: circleContextMenuSize * 3,
      height: circleContextMenuSize * 3,
      // clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        border: Border.all(color: Grey500, width: 4),
        // color: Grey900,
        shape: BoxShape.circle,
      ),
      child: Stack(
        alignment: Alignment.center,
        children: menu.items.mapEnumerated((item, i) {
          double angle = radians(i * degreePerItem);
          return Transform(
              transform: Matrix4.identity()
                ..translateByVector2(Vector2(cos(angle), sin(angle)) * 80),
              child: CircleContextMenuButton(item,
                  angle: angle, anglePerPiece: radians(degreePerItem)));
        }).toList(),
      ),
    );
  }
}

class CircleContextMenuButton extends StatelessWidget {
  final MenuBaseItem item;
  final double angle;
  final double anglePerPiece;

  const CircleContextMenuButton(this.item,
      {super.key, required this.angle, required this.anglePerPiece});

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
      {required String title,
      Function()? onTap,
      IconData? icon,
      bool? disabled}) {
    return Hoverable(
        builder: (hovered) {
          var color =
              disabled == true ? Grey900 : (hovered ? Grey700 : Grey500);
          var d = (anglePerPiece / 10);
          var yellow = Color.fromARGB(255, (255.0 * d).floor(), 0, 0);
          return Container(
            width: circleContextMenuSize,
            height: circleContextMenuSize,
            decoration: ShapeDecoration(
              shape: PieShape(
                  angle: angle, anglePerPiece: anglePerPiece, color: color),
            ),
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (icon != null)
                    Icon(icon, color: hovered ? Colors.white : Colors.white54),
                  Text(title, textAlign: TextAlign.center)
                ]),
          );
        },
        onTap: () {
          Navigator.of(context).pop();
          if (onTap != null) {
            onTap();
          }
        },
        disabled: disabled ?? false);
  }
}

class PieShape extends OutlinedBorder {
  final double angle;
  final double anglePerPiece;
  final Color color;

  PieShape(
      {super.side,
      required this.angle,
      required this.anglePerPiece,
      required this.color});

  @override
  OutlinedBorder copyWith({BorderSide? side}) {
    print("copyWith $side");
    return this;
  }

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) {
    return Path()
      ..moveTo(0, 10)
      ..arcTo(rect, angle, anglePerPiece, true)
      ..addArc(
        Rect.fromCircle(
          center: Offset(rect.width / 2, rect.height / 2),
          radius: 10,
        ),
        angle,
        anglePerPiece,
      );
  }

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) {
    print("getOuterPath $anglePerPiece");
    double centerOffset = 0.1;
    var center = rect.topLeft + Offset(rect.width, rect.height) / 2;
    var p = Offset(cos(angle) * rect.width, sin(angle) * rect.height);
    var t = center + Offset(cos(angle - anglePerPiece) * rect.width, sin(angle - anglePerPiece) * rect.height);
    var s = center + Offset(cos(angle + anglePerPiece) * rect.width, sin(angle + anglePerPiece) * rect.height);
    var outerCenterStart = center - Offset(cos(angle - centerOffset) * (rect.width - 10), sin(angle - centerOffset) * (rect.height - 10));
    var outerCenterEnd = center - Offset(cos(angle + centerOffset) * (rect.width - 10), sin(angle + centerOffset) * (rect.height - 10));
    var path = Path()
      // ..moveTo(center.dx - p.dx, center.dy - p.dy)
      ..moveTo(outerCenterStart.dx, outerCenterStart.dy)
      ..arcToPoint(outerCenterEnd, radius: Radius.circular(20), clockwise: false)
      ..lineTo(t.dx, t.dy)
      ..arcToPoint(s, radius: Radius.circular(140));
      // ..arcTo(rect, angle - anglePerPiece, angle, true)
      // ..moveTo(0, 0)
      // ..addOval(Rect.fromCircle(center: Offset(center.dx, center.dy), radius: 10))
      // ..lineTo(cos(angle) * 80, sin(angle) * 80)
      // ..close();

    return path;
  }

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    var path = getOuterPath(rect);
    canvas.drawPath(
        path,
        Paint()
          ..color = this.color
          ..style = PaintingStyle.fill);
    canvas.drawPath(
        path,
        Paint()
          ..color = Grey400
          ..strokeWidth = 4
          ..style = PaintingStyle.stroke);

    // var center = rect.topLeft + Offset(rect.width, rect.height) / 2;
    // print("$angle => ${cos(angle)}");
    // canvas.drawCircle(center, 4, Paint()
    //   ..color = Colors.yellow.shade800
    //   ..style = PaintingStyle.fill);
    // canvas.drawCircle(center + Offset(cos(angle) * rect.width, sin(angle) * rect.height), 4, Paint()
    //   ..color = Colors.green.shade800
    //   ..style = PaintingStyle.fill);
    // canvas.drawCircle(center + Offset(cos(angle - anglePerPiece) * rect.width, sin(angle - anglePerPiece) * rect.height), 4, Paint()
    //   ..color = Colors.purple.shade800
    //   ..style = PaintingStyle.fill);
    // canvas.drawCircle(center + Offset(cos(angle + anglePerPiece) * rect.width, sin(angle + anglePerPiece) * rect.height), 2, Paint()
    //   ..color = Colors.blue.shade800
    //   ..style = PaintingStyle.fill);
    // // canvas.drawCircle(center - Offset(cos(angle) * rect.width, sin(angle) * rect.height), 4, Paint()
    // //   ..color = Colors.orange.shade800
    // //   ..style = PaintingStyle.fill);
    // canvas.drawCircle(center - Offset(cos(angle) * (rect.width - 10), sin(angle) * (rect.height - 10)), 2, Paint()
    //   ..color = Colors.lime
    //   ..style = PaintingStyle.fill);
    // canvas.drawCircle(center - Offset(cos(angle - 0.1) * (rect.width - 10), sin(angle - 0.1) * (rect.height - 10)), 2, Paint()
    //   ..color = Colors.white
    //   ..style = PaintingStyle.fill);
    // canvas.drawCircle(center - Offset(cos(angle + 0.1) * (rect.width - 10), sin(angle + 0.1) * (rect.height - 10)), 2, Paint()
    //   ..color = Colors.black
    //   ..style = PaintingStyle.fill);
  }

  @override
  ShapeBorder scale(double t) {
    print("scale $t");
    return this;
  }
}
