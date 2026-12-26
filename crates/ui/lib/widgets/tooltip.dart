import 'dart:async';

import 'package:flutter/material.dart';
import 'package:mizer/consts.dart';

// TODO: show tooltip at cursor offset instead of fixed corner
class MizerTooltip extends StatefulWidget {
  final Widget child;
  final WidgetBuilder builder;
  final double maxWidth;
  final double maxHeight;

  const MizerTooltip({super.key, this.maxWidth = 600, this.maxHeight = 300, required this.child, required this.builder});

  @override
  State<MizerTooltip> createState() => _MizerTooltipState();
}

class _MizerTooltipState extends State<MizerTooltip> {
  final OverlayPortalController _controller = OverlayPortalController();
  final LayerLink link = LayerLink();
  bool isOnTarget = false;
  bool isOnTooltip = false;

  Timer? _showTimer;
  Timer? _hideTimer;

  _enterTooltip() {
    if (_showTimer?.isActive == true) {
      return;
    }
    _hideTimer?.cancel();
    _showTimer = Timer(
        Duration(milliseconds: 500), () => setState(() => _controller.show()));
  }

  _leaveTooltip() {
    if (isOnTooltip || isOnTarget) {
      return;
    }
    _showTimer?.cancel();
    _hideTimer = Timer(
        Duration(milliseconds: 500), () => setState(() => _controller.hide()));
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) {
        setState(() {
          isOnTarget = true;
          _enterTooltip();
        });
      },
      onExit: (_) {
        setState(() {
          isOnTarget = false;
          _leaveTooltip();
        });
      },
      child: OverlayPortal(
        controller: _controller,
        overlayChildBuilder: (context) => Align(
          alignment: Alignment.bottomRight,
          child: CompositedTransformFollower(
              link: link,
              child: MouseRegion(
                  onEnter: (_) {
                    setState(() {
                      isOnTooltip = true;
                      _enterTooltip();
                    });
                  },
                  onExit: (_) {
                    setState(() {
                      isOnTooltip = false;
                      _leaveTooltip();
                    });
                  },
                  child: _TooltipContainer(maxWidth: widget.maxWidth, maxHeight: widget.maxHeight, child: widget.builder(context))),
              targetAnchor: Alignment.topLeft,
              followerAnchor: Alignment.bottomRight),
        ),
        child: CompositedTransformTarget(child: widget.child, link: link),
      ),
    );
  }
}

final Color BACKGROUND = Grey900;

class _TooltipContainer extends StatelessWidget {
  final Widget child;
  final double maxWidth;
  final double maxHeight;

  const _TooltipContainer({super.key, required this.maxWidth, required this.maxHeight, required this.child});

  @override
  Widget build(BuildContext context) {
    const border = BorderSide(color: Grey600, width: 2);

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
          color: BACKGROUND,
          border: Border(
            left: border,
            right: border,
            bottom: border,
            top: border,
          ),
          borderRadius: BorderRadius.circular(BORDER_RADIUS),
          boxShadow: [
            BoxShadow(
              blurRadius: 4,
              spreadRadius: 2,
              color: Colors.black26,
              offset: Offset(2, 2),
            )
          ]),
      child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: maxHeight, maxWidth: maxWidth),
          child: child),
    );
  }
}
