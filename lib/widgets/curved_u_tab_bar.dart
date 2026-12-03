import 'dart:math';
import 'package:flutter/material.dart';

class CurvedUNavBar extends StatefulWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  final List<IconData> icons;
  final Color barColor;
  final Color activeIconColor;
  final Color activeRingColor;
  final Color inactiveIconColor;
  final double barHeight;

  const CurvedUNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
    required this.icons,
    this.barColor = const Color(0xFF02487C),
    this.activeIconColor = const Color(0xFF02487C),
    this.activeRingColor = const Color(0xFF02487C),
    this.inactiveIconColor = Colors.white,
    this.barHeight = 64.0,
  }) : assert(icons.length > 0);

  @override
  State<CurvedUNavBar> createState() => _CurvedUNavBarState();
}

class _CurvedUNavBarState extends State<CurvedUNavBar>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;
  late double _fromIndex;
  late double _toIndex;

  @override
  void initState() {
    super.initState();
    _fromIndex = widget.currentIndex.toDouble();
    _toIndex = widget.currentIndex.toDouble();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _animation = Tween<double>(begin: _fromIndex, end: _toIndex).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOutCubic),
    );
  }

  @override
  void didUpdateWidget(covariant CurvedUNavBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.currentIndex != widget.currentIndex) {
      _fromIndex = _animation.value;
      _toIndex = widget.currentIndex.toDouble();
      _animation = Tween<double>(begin: _fromIndex, end: _toIndex).animate(
        CurvedAnimation(parent: _controller, curve: Curves.easeInOutCubic),
      );
      _controller.forward(from: 0.0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.of(context).padding.bottom;
    final totalBarHeight = widget.barHeight + bottomPadding;

    return LayoutBuilder(
      builder: (context, constraints) {
        final totalWidth = constraints.maxWidth;
        final itemCount = widget.icons.length;
        final itemWidth = totalWidth / itemCount;

        return AnimatedBuilder(
          animation: _animation,
          builder: (context, _) {
            final animIndex = _animation.value;
            final currentX = itemWidth * (animIndex + 0.5);

            return SizedBox(
              height: totalBarHeight,
              width: totalWidth,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  // 1. Blue Bar with smooth "U" Scoop Notch extending through bottom inset
                  Positioned.fill(
                    child: CustomPaint(
                      painter: _CurvedUBarPainter(
                        centerX: currentX,
                        barColor: widget.barColor,
                        depth: 35.0,
                        radiusSpan: 44.0,
                      ),
                    ),
                  ),

                  // 2. Inactive Tab Icons Row (centered vertically in the barHeight area)
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    height: widget.barHeight,
                    child: Row(
                      children: List.generate(itemCount, (index) {
                        final isSelected = index == widget.currentIndex;
                        return Expanded(
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () => widget.onTap(index),
                            child: Center(
                              // Hide the icon under the active floating button
                              child: Opacity(
                                opacity: isSelected ? 0.0 : 1.0,
                                child: Icon(
                                  widget.icons[index],
                                  color: widget.inactiveIconColor,
                                  size: 28,
                                ),
                              ),
                            ),
                          ),
                        );
                      }),
                    ),
                  ),

                  // 3. Floating Active Circular Button (Matching image: White + Blue Ring + Blue Icon)
                  Positioned(
                    left: currentX - 28.0,
                    top: -18.0,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => widget.onTap(widget.currentIndex),
                      child: Container(
                        width: 56.0,
                        height: 56.0,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.18),
                              blurRadius: 8,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Center(
                          child: Container(
                            width: 48.0,
                            height: 48.0,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white,
                              border: Border.all(
                                color: widget.activeRingColor,
                                width: 3.5,
                              ),
                            ),
                            child: Center(
                              child: Icon(
                                widget.icons[widget.currentIndex],
                                color: widget.activeIconColor,
                                size: 26,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

class _CurvedUBarPainter extends CustomPainter {
  final double centerX;
  final Color barColor;
  final double depth;
  final double radiusSpan;

  _CurvedUBarPainter({
    required this.centerX,
    required this.barColor,
    this.depth = 35.0,
    this.radiusSpan = 44.0,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = barColor
      ..style = PaintingStyle.fill;

    final path = Path();
    final xs = centerX - radiusSpan;
    final xe = centerX + radiusSpan;

    path.moveTo(0, 0);

    // Flat line from left edge to start of scoop
    path.lineTo(xs, 0);

    // Left half of "U" scoop: smoothly drops from top edge (y=0) to scoop depth (y=depth)
    path.cubicTo(
      centerX - radiusSpan * 0.55, 0.0,
      centerX - radiusSpan * 0.38, depth,
      centerX, depth,
    );

    // Right half of "U" scoop: smoothly rises from depth (y=depth) back to top edge (y=0)
    path.cubicTo(
      centerX + radiusSpan * 0.38, depth,
      centerX + radiusSpan * 0.55, 0.0,
      xe, 0.0,
    );

    // Flat line from end of scoop to right edge
    path.lineTo(size.width, 0);
    path.lineTo(size.width, size.height);
    path.lineTo(0, size.height);
    path.close();

    // Draw bar background with smooth curve
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _CurvedUBarPainter oldDelegate) {
    return oldDelegate.centerX != centerX ||
        oldDelegate.barColor != barColor ||
        oldDelegate.depth != depth ||
        oldDelegate.radiusSpan != radiusSpan;
  }
}
