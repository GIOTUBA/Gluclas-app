import 'dart:math';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

class ZoomableChart extends StatefulWidget {
  ZoomableChart({
    Key? key,
    required this.maxX,
    required this.builder,
  }) : super(key: key);

  final double maxX;
  final Widget Function(double, double) builder;

  @override
  State<ZoomableChart> createState() => _ZoomableChartState();
}

class _ZoomableChartState extends State<ZoomableChart> {
  late double minX;
  late double maxX;

  late double lastMaxXValue;
  late double lastMinXValue;

  @override
  void initState() {
    super.initState();
    minX = -1;
    maxX = widget.maxX;
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
        onPointerSignal: (signal) {
          if (signal is PointerScrollEvent) {
            setState(() {
              if (signal.scrollDelta.dy.isNegative) {
                minX += maxX * 0.05;
                maxX -= maxX * 0.05;
              } else {
                minX -= maxX * 0.05;
                maxX += maxX * 0.05;
              }
            });
          }
        },
        child: GestureDetector(
          onDoubleTap: () {
            setState(() {
              minX = -1;
              maxX = widget.maxX;
            });
          },
          onHorizontalDragStart: (details) {
            lastMinXValue = minX;
            lastMaxXValue = maxX;
            // print("start: $lastMinXValue, $lastMaxXValue");
          },
          onHorizontalDragUpdate: (dragUpdDet) {
            setState(() {
              print(dragUpdDet.primaryDelta);
              double primDelta = dragUpdDet.primaryDelta ?? 0.0;
              if (primDelta != 0) {
                if (primDelta.isNegative) {
                  minX += maxX * 0.0051;
                  maxX += maxX * 0.0051;
                } else {
                  minX -= maxX * 0.0051;
                  maxX -= maxX * 0.0051;
                }
              }

              if (minX < -1) {
                minX = -1;
                maxX = widget.maxX;
              }

              // print("maxX=$maxX, minX=$minX,widget.maxX=$widget.maxX");
            });
          },
          child: widget.builder(minX, maxX),
        ));
  }
}
