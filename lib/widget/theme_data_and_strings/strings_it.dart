import 'package:flutter/material.dart';

class HomeStringsIt {
  // HOME

  static const String welcome = 'Benvenuto in Gluclas 2.0';
  static const String appDescription =
      'L\'app che aiuta a monitorare i livelli di glicemia nei clamp glicemici. Clicca qui sotto per iniziare';
  static const String createNewExperiment = 'Crea nuovo esperimento';
  static const String ongoingExperiment = 'Esperimenti in corso';
  static const String stoppedExperiment = 'Esperimenti fermati';
  static const String deleteStoppedExperiment = 'Elimina esperimenti fermati';
  static const String confirmDeletion = 'Conferma eliminazione';
  static const String cancel = 'Annulla';
  static const String confirm = 'Conferma';

  static String experimentDeleted(int experimentID) =>
      'L\' Esperimento $experimentID è stato eliminato';
  static String confirmDeletionMessageWithID(int experimentID) =>
      'Sei sicuro di voler eliminare l\'esperimento $experimentID?';
}

class SettingsStringsIt {
  // SETTINGS

  static const String settings = 'Impostazioni';
  static const String selectLanguage = 'Seleziona Lingua';
  static const String instructions = 'Istruzioni';
}

class InstructionStringsIt {
  // INSTRUCTION

  static const String instructions = 'Istruzioni';
  static const String instructionsContent =
      'Questo è il manuale di istruzioni per l\'app che ti aiuta a monitorare l\'infusione di glucosio. Clicca qui sotto per iniziare BLABLABLA';
  static const String instructionsManual = 'Manuale di Istruzioni';
}

class OnboardingStringsIt {
  // ONBOARDING

  static const String onboardingDescription =
      'Nello spazio sottostante, puoi fornire ulteriori informazioni sul paziente che potrebbero aiutarti successivamente a determinare l\'infusione ottimale di glucosio (ID paziente, Peso e Tipo di Clamp sono obbligatori)';
  static const String patientID = 'ID paziente';
  static const String patientGroup = 'Gruppo paziente';
  static const String clampType = 'Tipo di Clamp';
  static const String age = 'Età (anni)';
  static const String weight = 'Peso (kg)';
  static const String height = 'Altezza (cm)';
  static const String gender = 'Genere';
  static const String male = 'Maschio';
  static const String female = 'Femmina';
  static const String hyperglycemic = 'Clamp Iperglicemico';
  static const String euglycemic = 'Clamp Euglicemico';
  static const String hypoglycemic = 'Clamp Ipoglicemico';
  static const String isoIV = 'Clamp Iso-IV';
  static const String confirm = 'Conferma';
  static const String typeOfClampNotSelected = 'Seleziona "Tipo di Clamp"';
  static const String patientIDNotFilled = 'Compila il campo "ID paziente"';
  static const String patientWeightNotFilled = 'Compila il campo "Peso"';
  static const String enterValidNumbers =
      'Inserisci numeri validi per Età, Peso e Altezza';
  static const String notInserted = 'Non inserito';
  static const String enterReasonableValuesAge =
      'Inserisci valori ragionevoli per Età';
  static const String enterReasonableValuesWeight =
      'Inserisci un valore ragionevole per il Peso';
  static const String enterReasonableValuesHeight =
      'Inserisci un valore ragionevole per l\'Altezza';
}

class LandingStringsIt {
  static const String whenReady =
      'Quando sei pronto, premi il pulsante per avviare un nuovo esperimento';
  static const String uploadFile =
      "Carica il file prima di procedere con l'opzione ISO-IV.";
  static const String selectFile = "Seleziona File";
  static String selectedFile(String? file) => 'File selezionato: $file';
  static const String ogttCurve = 'Confermi la curva OGTT?';
  static const String cancel = 'Annulla';
  static const String confirm = 'Conferma';
  static const String preparingExp = 'Preparazione esperimento in corso ...';
  static const String thisIsOgtt = 'Questa è la curva OGTT da seguire';
}

class ExperimentStringsIt {
  // EXPERIMENT

  static const String back = 'Indietro';
  static const String suggestion = 'Suggerimento';
  static const String add = 'Aggiungi';
  static const String addMeasurement = 'Aggiungi Misurazione';
  static const String addInfusion = 'Aggiungi Infusione';
  static const String stop = 'Stop';
  static const String newMeasurementIn = 'Nuova misurazione in ';
  static const String hyperglycemic = 'Clamp Iperglicemico';
  static const String euglycemic = 'Clamp Euglicemico';
  static const String hypoglycemic = 'Clamp Ipoglicemico';
  static const String isoIV = 'Clamp Iso-IV';
  static const String lastGIR = 'Ultima infusione di glucosio (g/min) : ';
  static const String lastBG = 'Ultima misurazione di glicemia (mmol/l) :';
  static const String noGIR =
      'Nessuna infusione di glucosio intravenoso registrata ';
  static const String at = 'Alle: ';
  static const String noBG = 'Nessuna misurazione di glicemia registrata    ';
  static const String infusionAlreadyInserted =
      'Errore: Infusione già inserita o misurazione mancante.';
  static String experimentStopped = 'Esperimento Fermato';
  static const String invalidTimeFormat = 'Formato orario non valido';
  static const String invalidTimeRange = 'Intervallo orario non valido';
  static const String timeFromStart = 'Tempo dall\'inizio (minuti)';

  // DRAWER

  static const String patientID = 'ID paziente';
  static const String patientGroup = 'Gruppo paziente';
  static const String clampType = 'Tipo di Clamp';
  static const String age = 'Età (anni)';
  static const String weight = 'Peso (Kg)';
  static const String height = 'Altezza (cm)';
  static const String gender = 'Genere';
  static const String notInserted = 'Non inserito';
  static String experimentNumberWithID(int idExp) => 'Esperimento $idExp';
  static String pzAgewithAge(int age) => '$age Anni';
  static String pzWeightwithWeight(double weight) => '$weight Kg';
  static String pzHeightwithHeight(double height) => '$height cm';
  static const String seeExpData = "Vedi Dati Esperimento";
  static const String exportData = "Esporta Dati";

  // BG DIALOG

  static const String insertNewBG = 'Inserisci una nuova misurazione';
  static const String insertBGValue = 'Inserisci valore glicemia (mmol/l)';
  static const String insertValue = 'Inserisci un valore!';
  static const String insertTime = 'Inserisci tempo (minuti dall\'inizio)';
  static const String confirm = 'Conferma';
  static const String outOfRange =
      'Il valore della glicemia è fuori dall\'intervallo di sicurezza, controlla il valore inserito';
  static const String fiveMinutes =
      'Misurazione glicemica già inserita negli ultimi 5 minuti, attendi la scadenza del timer';
  static const String insertValueforBG =
      'Inserisci un valore per la misurazione della glicemia';

  // GIR DIALOG

  static const String insertNewGIR = 'Inserisci infusione di glucosio';
  static const String suggestedGIR = 'Infusione  suggerita';
  static const String glucoseInfusion = 'Infusione di glucosio: ';
  static const String suggestionOFF = 'Suggerimento OFF';
  static const String administredGIR = 'Infusione somministrata (g/min)';
  static const String confirmWithoutSpecifying =
      'Se confermi senza specificare un valore alternativo, l\' infusione effettiva sarà quella suggerita.';
  static const String insertValidGIR = 'Errore: INSERISCI UNA VALORE VALIDO';

  //DATA DIALOG
  static const String BGtime = 'Tempo BG';
  static const String GIRtime = 'Tempo GIR';
  static const String BG = "BG [mmol/l]";
  static const String administeredGIRdata = 'GIR somministrato [g/min]';
  static const String suggestedGIRdata = 'GIR suggerito [g/min]';
  static const String experimentData = "Dati Esperimento";
  static const String loadingError = "Errore nel caricamento dei dati";
  static const String noData = "Nessun dato disponibile";
  static const String close = 'Chiudi';
  static const String ogttValue = 'Valore BG OGTT [mmol/l]';
}

class ConfirmationDialogsStringsIt {
// CONFIRMATION DIALOGS

// BACK TO HOME
  static const String backToHome = 'Torna alla Home';
  static const String sureBack = 'Sei sicuro di voler tornare alla home?';
  static const String yes = 'Sì';
  static const String cancel = 'Annulla';

// STOP EXPERIMENT
  static const String stopExperiment = 'Ferma Esperimento';
  static const String sureStop =
      'Sei sicuro di voler fermare l\'esperimento? Se confermi, non potrai aggiungere nuove misurazioni o infusioni.';
  static const String stop = 'Ferma';
}

class ChartsTitlesStringsIt {
  static const String BG = 'Glicemia [mmol/l]';
  static const String time = 'Tempo [minuti]';
  static const String GIR = 'GIR [g/min]';
  static const String suggestedGIR = 'Infusione  Suggerita';
  static const String administredGIR = 'Infusione Somministrata';
}
