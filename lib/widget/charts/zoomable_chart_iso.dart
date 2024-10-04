import 'dart:math';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

class ZoomableChartISOIV extends StatefulWidget {
  final ZoomableController controller;
  final Widget Function(double, double, double, double)
      builder; // Aggiungi minY e maxY al builder
  final double initialMinY; // Limiti Y personalizzati
  final double initialMaxY;

  ZoomableChartISOIV({
    required this.controller,
    required this.builder,
    required this.initialMinY,
    required this.initialMaxY,
  });

  @override
  _ZoomableChartState createState() => _ZoomableChartState();
}

class _ZoomableChartState extends State<ZoomableChartISOIV> {
  late double minX;
  late double maxX;
  late double minY;
  late double maxY;

  @override
  void initState() {
    super.initState();

    // Sincronizza minX e maxX tramite il controller
    minX = widget.controller.minXNotifier.value;
    maxX = widget.controller.maxXNotifier.value;

    // Inizializza minY e maxY con i valori personalizzati per questo grafico
    minY = widget.initialMinY;
    maxY = widget.initialMaxY;

    widget.controller.minXNotifier.addListener(_updateMinX);
    widget.controller.maxXNotifier.addListener(_updateMaxX);
    widget.controller.minYNotifier.addListener(_updateMinY);
    widget.controller.maxYNotifier.addListener(_updateMaxY);
  }

  void _updateMinX() {
    setState(() {
      minX = widget.controller.minXNotifier.value;
    });
  }

  void _updateMaxX() {
    setState(() {
      maxX = widget.controller.maxXNotifier.value;
    });
  }

  void _updateMinY() {
    setState(() {
      minY = widget.controller.minYNotifier.value;
    });
  }

  void _updateMaxY() {
    setState(() {
      maxY = widget.controller.maxYNotifier.value;
    });
  }

  @override
  void dispose() {
    widget.controller.minXNotifier.removeListener(_updateMinX);
    widget.controller.maxXNotifier.removeListener(_updateMaxX);
    widget.controller.minYNotifier.removeListener(_updateMinY);
    widget.controller.maxYNotifier.removeListener(_updateMaxY);
    super.dispose();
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

            // Limita minX a -1 come prima
            if (minX < -1) {
              minX = -1;
              maxX = widget.controller.maxXNotifier.value;
            }

            // Scorrimento verticale
            if (signal.scrollDelta.dx.isNegative) {
              minY -= maxY * 0.05;
              maxY += maxY * 0.05;
            } else {
              minY += maxY * 0.05;
              maxY -= maxY * 0.05;
            }

            widget.controller.updateMinMax(minX, maxX);
          });
        }
      },
      child: GestureDetector(
        onHorizontalDragUpdate: (dragUpdDet) {
          setState(() {
            double primDelta = dragUpdDet.primaryDelta ?? 0.0;
            if (primDelta.isNegative) {
              minX += maxX * 0.0051;
              maxX += maxX * 0.0051;
            } else {
              minX -= maxX * 0.0051;
              maxX -= maxX * 0.0051;
            }

            if (minX < -1) {
              minX = -1;
              maxX = widget.controller.maxXNotifier.value;
            }

            widget.controller.updateMinMax(minX, maxX);
          });
        },
        onVerticalDragUpdate: (dragUpdDet) {
          setState(() {
            double primDelta = dragUpdDet.primaryDelta ?? 0.0;
            if (primDelta.isNegative) {
              minY -= maxY * 0.0051;
              maxY -= maxY * 0.0051;
            } else {
              minY += maxY * 0.0051;
              maxY += maxY * 0.0051;
            }

            // Puoi aggiungere un limite per l'asse Y se necessario
          });
        },

        onDoubleTap: () {
          setState(() {
            // Resetta i valori X tramite il controller (sincronizzato per entrambi i grafici)
            widget.controller.reset();

            // Resetta i valori Y solo localmente per questo grafico
            minY = widget.initialMinY;
            maxY = widget.initialMaxY;
          });
        },

        child: widget.builder(
            minX, maxX, minY, maxY), // Passa minY e maxY al builder
      ),
    );
  }
}

class ZoomableController {
  ValueNotifier<double> minXNotifier;
  ValueNotifier<double> maxXNotifier;
  ValueNotifier<double> minYNotifier;
  ValueNotifier<double> maxYNotifier;

  final double initialMinX;
  final double initialMaxX;
  final double initialMinY;
  final double initialMaxY;

  ZoomableController({
    this.initialMinX = -1,
    this.initialMaxX = 80,
    this.initialMinY = 4, // Aggiungi i valori per Y
    this.initialMaxY = 12,
  })  : minXNotifier = ValueNotifier<double>(initialMinX),
        maxXNotifier = ValueNotifier<double>(initialMaxX),
        minYNotifier = ValueNotifier<double>(initialMinY), // Inizializza Y
        maxYNotifier = ValueNotifier<double>(initialMaxY);

  // Metodo per resettare tutti i valori
  void reset() {
    minXNotifier.value = initialMinX;
    maxXNotifier.value = initialMaxX;
    minYNotifier.value = initialMinY;
    maxYNotifier.value = initialMaxY;
  }

  // Metodo per aggiornare solo minX e maxX (scroll orizzontale)
  void updateMinMax(double newMinX, double newMaxX) {
    minXNotifier.value = newMinX;
    maxXNotifier.value = newMaxX;
  }

  // Metodo per aggiornare solo minY e maxY (scroll verticale)
  void updateMinMaxY(double newMinY, double newMaxY) {
    minYNotifier.value = newMinY;
    maxYNotifier.value = newMaxY;
  }
}
