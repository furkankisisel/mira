import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'nature.dart';

/// A page that begins with a scene behind the clock of the phone. When the
/// page is scrolled, it passes below the clock, not through it.
class ScenePage extends StatefulWidget {
  const ScenePage({
    super.key,
    required this.sky,
    required this.darkSky,
    required this.children,
    this.sceneHeight = 290,
    this.bottom = 40,
    this.onRefresh,
    this.controller,
  });

  /// The colour behind the clock, so that nothing passes through it.
  final Color sky;

  /// Whether the clock has to be white on the scene.
  final bool darkSky;

  /// The scene comes first.
  final List<Widget> children;

  /// How far the scene reaches below the clock.
  final double sceneHeight;
  final double bottom;
  final Future<void> Function()? onRefresh;
  final ScrollController? controller;

  @override
  State<ScenePage> createState() => _ScenePageState();
}

class _ScenePageState extends State<ScenePage> {
  bool _covered = false;
  bool _moved = false;

  @override
  Widget build(BuildContext context) {
    final p = NaturePalette(context);
    final inset = MediaQuery.paddingOf(context);
    Widget list = ListView(
      controller: widget.controller,
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.only(bottom: widget.bottom + inset.bottom),
      children: widget.children,
    );
    if (widget.onRefresh case final refresh?) {
      list = RefreshIndicator(
          onRefresh: refresh, edgeOffset: inset.top, child: list);
    }
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: (_covered ? p.dark : widget.darkSky)
          ? SystemUiOverlayStyle.light
          : SystemUiOverlayStyle.dark,
      child: Stack(
        children: [
          NotificationListener<ScrollUpdateNotification>(
            onNotification: (scroll) {
              if (scroll.metrics.axis != Axis.vertical || scroll.depth != 0) {
                return false;
              }
              final covered = scroll.metrics.pixels > widget.sceneHeight;
              final moved = scroll.metrics.pixels > 24;
              if (covered != _covered || moved != _moved) {
                setState(() {
                  _covered = covered;
                  _moved = moved;
                });
              }
              return false;
            },
            child: list,
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: inset.top,
            child: IgnorePointer(
              child: AnimatedOpacity(
                duration: const Duration(milliseconds: 160),
                opacity: _moved ? 1 : 0,
                child: ColoredBox(color: _covered ? p.background : widget.sky),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// What stands at the top of a scene: the way back, what is shown, and one
/// thing that can be done. Both sides are equally wide, so the middle is the
/// middle of the screen.
class SceneBar extends StatelessWidget {
  const SceneBar(
      {super.key, required this.ink, this.title, this.leading, this.action});
  final Color ink;
  final Widget? title;

  /// Stands where the way back is when there is none.
  final Widget? leading;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Padding(
        padding:
            EdgeInsets.fromLTRB(8, MediaQuery.paddingOf(context).top + 4, 8, 0),
        child: IconButtonTheme(
          data: IconButtonThemeData(
              style: IconButton.styleFrom(foregroundColor: ink, iconSize: 24)),
          child: Row(
            children: [
              SizedBox.square(
                dimension: 48,
                child: leading ??
                    (ModalRoute.canPopOf(context) ?? false
                        ? BackButton(color: ink)
                        : null),
              ),
              Expanded(child: title ?? const SizedBox.shrink()),
              SizedBox.square(dimension: 48, child: action),
            ],
          ),
        ),
      );
}
