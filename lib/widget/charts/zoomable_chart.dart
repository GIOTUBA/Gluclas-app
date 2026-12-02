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
          },
          onHorizontalDragUpdate: (dragUpdDet) {
            setState(() {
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
            });
          },
          // onScaleStart: (details) {
          //   lastMinXValue = minX;
          //   lastMaxXValue = maxX;
          // },
          // onScaleUpdate: (details) {
          //   setState(() {
          //     var horizontalScale = details.horizontalScale;
          //     if (horizontalScale == 1.0) return; // Nessuna modifica

          //     double newMinMaxDistance =
          //         (lastMaxXValue - lastMinXValue) / horizontalScale;
          //     double centerX = (lastMaxXValue + lastMinXValue) / 2;

          //     minX = centerX - newMinMaxDistance / 2;
          //     maxX = centerX + newMinMaxDistance / 2;

          //     if (minX < -1) {
          //       minX = -1;
          //       maxX = minX + newMinMaxDistance;
          //     }

          //     if (maxX > widget.maxX) {
          //       maxX = widget.maxX;
          //       minX = maxX - newMinMaxDistance;
          //     }
          //   });
          // },
          child: widget.builder(minX, maxX),
        ));
  }
}
