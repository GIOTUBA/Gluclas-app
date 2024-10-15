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

  // Livelli di zoom e relativi range
  final List<double> zoomLevels = [240, 120, 60, 30, 15]; // Definisci i range
  double zoomLevelX = 2.5; // Livello di zoom iniziale (centrale = 60)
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
    widget.controller.zoomLevelXNotifier.addListener(_syncZoomLevels);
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

  void _syncZoomLevels() {
    setState(() {
      zoomLevelX = widget.controller.zoomLevelXNotifier.value;
    });
  }

  // Funzione per gestire lo zoom sull'asse X separato
  void _handleZoomChangeX(double zoomFactor) {
    setState(() {
      zoomLevelX = zoomFactor;

      // Determina il range basato sul livello di zoom corrente
      int zoomIndex =
          ((zoomFactor - 1.0) / (5.0 - 1.0) * (zoomLevels.length - 1)).round();
      double rangeX = zoomLevels[zoomIndex];

      // Mantieni il centro del grafico costante
      double centerX = (minX + maxX) / 2;

      minX = centerX - rangeX / 2;
      maxX = centerX + rangeX / 2;

      // Limita minX a non andare sotto il valore iniziale
      if (minX < widget.controller.initialMinX) {
        minX = widget.controller.initialMinX;
        maxX = minX + rangeX;
      }

      // Limita maxX a non andare oltre il valore massimo
      if (maxX > widget.controller.maxZoomOutX) {
        maxX = widget.controller.maxZoomOutX;
        minX = maxX - rangeX;
      }

      widget.controller.updateMinMax(minX, maxX);
      widget.controller.updateZoomLevelX(
          zoomLevelX); // Sincronizza il livello di zoom tra i grafici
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

      // Imposta il limite inferiore a -0.5 anziché 0
      if (minY < -0.15 * 600) {
        minY = -0.15 * 600;
        maxY = minY + rangeY;
      }

      if (maxY > 20 * 600) {
        maxY = 20 * 600;
        minY = maxY - rangeY;
      }

      widget.controller.updateMinMaxY(minY, maxY);
    });
  }

  @override
  void dispose() {
    widget.controller.minXNotifier.removeListener(_updateMinX);
    widget.controller.maxXNotifier.removeListener(_updateMaxX);
    widget.controller.zoomLevelXNotifier
        .removeListener(_syncZoomLevels); // Rimuove il listener per il sync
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
                child: SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    trackHeight: 4.0, // Altezza del track
                    thumbShape: RoundSliderThumbShape(
                        enabledThumbRadius: 8.0), // Dimensione del thumb
                    overlayShape: RoundSliderOverlayShape(
                        overlayRadius:
                            10.0), // Dimensione dell'overlay quando si tocca il thumb
                  ),
                  child: Slider(
                    value: zoomLevelY,
                    min: 1.0,
                    max: 3.0, // Imposta il massimo livello di zoom per Y
                    divisions: 2,
                    onChanged: (double value) {
                      _handleZoomChangeY(
                          value); // Cambia il livello di zoom sull'asse Y
                    },
                  ),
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

                      // Calcola la lunghezza attuale dell'intervallo X
                      double rangeX = maxX - minX;

                      // Scroll orizzontale mantenendo il livello di zoom
                      minX -= primDelta * 0.2;
                      maxX = minX + rangeX;

                      // Se si supera il limite minimo, blocca a -1
                      if (minX < widget.controller.initialMinX) {
                        minX = widget.controller.initialMinX;
                        maxX = minX + rangeX;
                      }

                      // Non limitare più a 60, permette di andare oltre
                      // L'unico limite è il minimo che parte da -1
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
                      maxY = minY + rangeY;

                      // Limiti verticali
                      if (minY < -0.15 * 600) {
                        minY = -0.15 * 600;
                        maxY = minY + rangeY;
                      }

                      if (maxY > 20 * 600) {
                        maxY = 20 * 600;
                        minY = maxY - rangeY;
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
                      zoomLevelX =
                          2.5; // Resetta il livello di zoom X (centrale)
                      zoomLevelY = 1.0; // Resetta il livello di zoom Y
                    });
                  },
                  child: widget.builder(minX, maxX, minY, maxY),
                ),
              ),
              // Slider per lo zoom orizzontale (X), sotto il grafico
              SliderTheme(
                data: SliderTheme.of(context).copyWith(
                  trackHeight: 4.0, // Altezza del track
                  thumbShape: RoundSliderThumbShape(
                      enabledThumbRadius: 8.0), // Dimensione del thumb
                  overlayShape: RoundSliderOverlayShape(
                      overlayRadius: 10.0), // Dimensione dell'overlay
                ),
                child: Slider(
                  value: zoomLevelX,
                  min: 1.0,
                  max: 5.0, // Imposta il massimo livello di zoom per X
                  divisions: 4, // 2 step per zoom in e 2 step per zoom out
                  onChanged: (double value) {
                    _handleZoomChangeX(
                        value); // Cambia il livello di zoom sull'asse X
                  },
                ),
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
  ValueNotifier<double>
      zoomLevelXNotifier; // Aggiunto per sincronizzare lo zoom tra i grafici

  final double initialMinX;
  final double initialMaxX;
  final double maxZoomOutX; // Limite massimo per lo zoom out
  final double initialMinY;
  final double initialMaxY;

  ZoomableController({
    this.initialMinX = -11,
    this.initialMaxX = 60,
    this.maxZoomOutX = 250, // Nuovo parametro per il limite massimo di zoom out
    this.initialMinY = 4 * 600,
    this.initialMaxY = 12 * 600,
  })  : minXNotifier = ValueNotifier<double>(initialMinX),
        maxXNotifier = ValueNotifier<double>(initialMaxX),
        minYNotifier = ValueNotifier<double>(initialMinY),
        maxYNotifier = ValueNotifier<double>(initialMaxY),
        zoomLevelXNotifier =
            ValueNotifier<double>(2.5); // Parti con livello di zoom centrale

  // Metodo per resettare tutti i valori
  void reset() {
    minXNotifier.value = initialMinX;
    maxXNotifier.value = initialMaxX;
    minYNotifier.value = initialMinY;
    maxYNotifier.value = initialMaxY;
    zoomLevelXNotifier.value =
        2.5; // Resetta anche il livello di zoom X (centrale)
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

  // Metodo per aggiornare il livello di zoom X
  void updateZoomLevelX(double zoomLevelX) {
    zoomLevelXNotifier.value = zoomLevelX;
  }
}
