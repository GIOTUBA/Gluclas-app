import 'dart:math';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

class ZoomableChartISOIV extends StatefulWidget {
  final ZoomableController controller;
  final Widget Function(double, double, double, double) builder;
  final double initialMinY;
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

  double zoomLevelX = 1.0; // Livello di zoom per l'asse X
  double zoomLevelY = 1.0; // Livello di zoom per l'asse Y

  @override
  void initState() {
    super.initState();

    // Inizializza minX e maxX con il controller per sincronizzare X
    minX = widget.controller.minXNotifier.value;
    maxX = widget.controller.maxXNotifier.value;

    // Inizializza minY e maxY separatamente per questo grafico (non sincronizzati)
    minY = widget.initialMinY;
    maxY = widget.initialMaxY;

    widget.controller.minXNotifier.addListener(_updateMinX);
    widget.controller.maxXNotifier.addListener(_updateMaxX);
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

  // Funzione per gestire lo zoom sull'asse X separato
  void _handleZoomChangeX(double zoomFactor) {
    setState(() {
      zoomLevelX = zoomFactor;

      // Calcola la nuova distanza orizzontale in base al livello di zoom
      double rangeX =
          (widget.controller.initialMaxX - widget.controller.initialMinX) /
              zoomLevelX;
      double centerX =
          (widget.controller.initialMaxX + widget.controller.initialMinX) / 2;

      minX = centerX - rangeX / 2;
      maxX = centerX + rangeX / 2;

      // Limita minX a non andare sotto il valore iniziale (es: -1)
      if (minX < widget.controller.initialMinX) {
        minX = widget.controller.initialMinX;
        maxX = minX + rangeX;
      }

      widget.controller.updateMinMax(minX, maxX);
    });
  }

  // Funzione per gestire lo zoom verticale (Y) separato
  void _handleZoomChangeY(double zoomFactor) {
    setState(() {
      zoomLevelY = zoomFactor;

      // Calcola la nuova distanza verticale in base al livello di zoom
      double rangeY = (widget.initialMaxY - widget.initialMinY) / zoomLevelY;
      double centerY = (widget.initialMaxY + widget.initialMinY) / 2;

      minY = centerY - rangeY / 2;
      maxY = centerY + rangeY / 2;

      widget.controller.updateMinMaxY(minY, maxY);
    });
  }

  @override
  void dispose() {
    widget.controller.minXNotifier.removeListener(_updateMinX);
    widget.controller.maxXNotifier.removeListener(_updateMaxX);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        // Slider per gestire lo zoom verticale (Y), accanto all'asse delle ordinate
        Column(
          children: [
            Expanded(
              child: RotatedBox(
                quarterTurns: 3, // Ruota lo slider per renderlo verticale
                child: Slider(
                  value: zoomLevelY,
                  min: 1.0,
                  max: 5.0, // Imposta il massimo livello di zoom per Y
                  divisions: 4,
                  onChanged: (double value) {
                    _handleZoomChangeY(
                        value); // Cambia il livello di zoom sull'asse Y
                  },
                ),
              ),
            ),
          ],
        ),
        Expanded(
          child: Column(
            children: [
              // Grafico
              Expanded(
                child: GestureDetector(
                  onHorizontalDragUpdate: (dragUpdDet) {
                    setState(() {
                      double primDelta = dragUpdDet.primaryDelta ?? 0.0;
                      // Scroll orizzontale (sincronizzato tramite il controller)
                      minX -= primDelta * 0.2; // Velocizza il drag orizzontale
                      maxX -= primDelta * 0.2;

                      if (minX < widget.controller.initialMinX) {
                        minX = widget.controller.initialMinX;
                        maxX = widget.controller.initialMaxX;
                      }

                      widget.controller.updateMinMax(minX, maxX);
                    });
                  },
                  onVerticalDragUpdate: (dragUpdDet) {
                    setState(() {
                      double primDelta = dragUpdDet.primaryDelta ?? 0.0;
                      // Calcola la lunghezza attuale dell'intervallo Y
                      double rangeY = maxY - minY;

                      // Adjust the dragging speed based on the range of Y values
                      minY += primDelta * rangeY * 0.005;
                      maxY = minY +
                          rangeY; // Mantieni la distanza costante tra minY e maxY

                      // Limiti verticali
                      if (minY < 0) {
                        minY = 0;
                        maxY =
                            rangeY; // Mantieni il range quando tocchi il limite inferiore
                      }

                      widget.controller.updateMinMaxY(minY, maxY);
                    });
                  },
                  onDoubleTap: () {
                    setState(() {
                      // Resetta i valori X sincronizzati e Y locali
                      widget.controller.reset();
                      minY = widget.initialMinY;
                      maxY = widget.initialMaxY;
                      zoomLevelX = 1.0; // Resetta il livello di zoom X
                      zoomLevelY = 1.0; // Resetta il livello di zoom Y
                    });
                  },
                  child: widget.builder(minX, maxX, minY, maxY),
                ),
              ),
              // Slider per lo zoom orizzontale (X), sotto il grafico
              Slider(
                value: zoomLevelX,
                min: 1.0,
                max: 5.0, // Imposta il massimo livello di zoom per X
                divisions: 4,
                onChanged: (double value) {
                  _handleZoomChangeX(
                      value); // Cambia il livello di zoom sull'asse X
                },
              ),
            ],
          ),
        ),
      ],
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
