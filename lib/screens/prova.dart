import 'package:flutter/material.dart';
import 'package:gluclas_app/widget/ogtt_data.dart';

void main() {
  // Determina la lunghezza della lista grande
  int lunghezzaListaGrande = ogttData.length;
  print('Lunghezza della lista grande: $lunghezzaListaGrande');

  // Determina la lunghezza di ciascuna lista interna
  for (int i = 0; i < ogttData.length; i++) {
    int lunghezzaListaInterna = ogttData[i].length;
    print('Lunghezza della lista interna $i: $lunghezzaListaInterna');
  }
}
