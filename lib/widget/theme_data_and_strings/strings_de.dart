import 'package:flutter/material.dart';

class HomeStringsDe {
  // HOME

  static const String welcome = 'Willkommen bei Gluclas 2.0';
  static const String appDescription =
      'Die App, die hilft, BG-Werte bei Glukoseklemmen zu überwachen. Klicken Sie unten, um loszulegen';
  static const String createNewExperiment = 'Neues Experiment erstellen';
  static const String ongoingExperiment = 'Laufende Experimente';
  static const String stoppedExperiment = 'Gestoppte Experimente';
  static const String deleteStoppedExperiment = 'Gestoppte Experimente löschen';
  static const String confirmDeletion = 'Löschung bestätigen';
  static const String cancel = 'Abbrechen';
  static const String confirm = 'Bestätigen';

  static String experimentDeleted(int experimentID) =>
      'Experiment $experimentID wurde gelöscht';
  static String confirmDeletionMessageWithID(int experimentID) =>
      'Sind Sie sicher, dass Sie Experiment $experimentID löschen möchten?';
}

class SettingsStringsDe {
  // SETTINGS

  static const String settings = 'Einstellungen';
  static const String selectLanguage = 'Sprache auswählen';
  static const String instructions = 'Anleitung';
}

class InstructionStringsDe {
  // INSTRUCTION

  static const String instructions = 'Anleitung';
  static const String instructionsContent =
      'Dies ist die Anleitung für die App, die Ihnen hilft, die Glukoseinfusion zu überwachen. Klicken Sie unten, um zu beginnen BLABLABLA';
  static const String instructionsManual = 'Anleitungshandbuch';
}

class OnboardingStringsDe {
  // ONBOARDING

  static const String onboardingDescription =
      'Im folgenden Bereich können Sie zusätzliche Informationen über den Patienten angeben, die Ihnen später bei der Bestimmung der optimalen Glukoseinfusion helfen können (Patienten-ID, Gewicht und Klemmentyp sind obligatorisch)';
  static const String patientID = 'Patienten-ID';
  static const String patientGroup = 'Patientengruppe';
  static const String clampType = 'Klemmentyp';
  static const String age = 'Alter (Jahre)';
  static const String weight = 'Gewicht (Kg)';
  static const String height = 'Größe (cm)';
  static const String gender = 'Geschlecht';
  static const String male = 'Männlich';
  static const String female = 'Weiblich';
  static const String hyperglycemic = 'Hyperglykämische Klemme';
  static const String euglycemic = 'Euglykämische Klemme';
  static const String hypoglycemic = 'Hypoglykämische Klemme';
  static const String isoIV = 'Iso-IV-Klemme';
  static const String confirm = 'Bestätigen';
  static const String typeOfClampNotSelected =
      'Bitte wählen Sie "Klemmentyp" aus';
  static const String patientIDNotFilled =
      'Bitte füllen Sie das Feld "Patienten-ID" aus';
  static const String patientWeightNotFilled =
      'Bitte füllen Sie das Feld "Gewicht" aus';
  static const String enterValidNumbers =
      'Bitte geben Sie gültige Zahlen für Alter, Gewicht und Größe ein';
  static const String notInserted = 'Nicht eingefügt';
  static const String enterReasonableValuesAge =
      'Bitte geben Sie vernünftige Werte für Alter ein';
  static const String enterReasonableValuesWeight =
      'Bitte geben Sie einen vernünftigen Wert für das Gewicht ein';
  static const String enterReasonableValuesHeight =
      'Bitte geben Sie einen vernünftigen Wert für die Größe ein';
}

class LandingStringsDe {
  // LANDING

  static const String whenReady =
      'Wenn Sie bereit sind, drücken Sie bitte die Taste, um ein neues Experiment zu starten';
  static const String uploadFile =
      'Bitte laden Sie die Datei hoch, bevor Sie die ISO-IV-Option auswählen.';
  static const String selectFile = 'Datei auswählen';
  static String selectedFile(String? file) => 'Ausgewählte Datei: $file';
  static const String ogttCurve = 'Bestätigen Sie die OGTT-Kurve?';
  static const String cancel = 'Abbrechen';
  static const String confirm = 'Bestätigen';
  static const String preparingExp = 'Experimentvorbereitung läuft ...';
  static const String thisIsOgtt =
      'Dies ist die OGTT-Kurve, die Sie verfolgen müssen';
}

class ExperimentStringsDe {
  // EXPERIMENT

  static const String back = 'Zurück';
  static const String suggestion = 'Vorschlag';
  static const String add = 'Hinzufügen';
  static const String addMeasurement = 'Messung hinzufügen';
  static const String addInfusion = 'Infusion hinzufügen';
  static const String stop = 'Stoppen';
  static const String newMeasurementIn = 'Neue Messung in ';
  static const String hyperglycemic = 'Hyperglykämische Klemme';
  static const String euglycemic = 'Euglykämische Klemme';
  static const String hypoglycemic = 'Hypoglykämische Klemme';
  static const String isoIV = 'Iso-IV-Klemme';
  static const String lastGIR = 'Letzte IV-Glukoseinfusion (g/min): ';
  static const String lastBG = 'Letzte BG-Messung (mmol/l):';
  static const String noGIR = 'Keine Glukoseinfusion aufgezeichnet ';
  static const String at = 'Um: ';
  static const String noBG = 'Keine BG-Messung aufgezeichnet ';
  static const String infusionAlreadyInserted =
      'Fehler: Infusion bereits eingefügt oder Messung fehlt.';
  static String experimentStopped = 'Experiment gestoppt';
  static const String invalidTimeFormat = 'Ungültiges Zeitformat';
  static const String invalidTimeRange = 'Ungültiger Zeitbereich';
  static const String timeFromStart = 'Zeit ab Start (minuten)';

  // DRAWER

  static const String patientID = 'Patienten-ID';
  static const String patientGroup = 'Patientengruppe';
  static const String clampType = 'Klemmentyp';
  static const String age = 'Alter (Jahre)';
  static const String weight = 'Gewicht (Kg)';
  static const String height = 'Größe (cm)';
  static const String gender = 'Geschlecht';
  static const String notInserted = 'Nicht eingefügt';
  static String experimentNumberWithID(int idExp) => 'Experiment $idExp';
  static String pzAgewithAge(int age) => '$age Jahre';
  static String pzWeightwithWeight(double weight) => '$weight Kg';
  static String pzHeightwithHeight(double height) => '$height cm';
  static const String seeExpData = 'Experimentdaten anzeigen';
  static const String exportData = 'Daten exportieren';

  //BG DIALOG

  static const String insertNewBG = 'Neue Messung einfügen';
  static const String insertBGValue = 'BG-Wert einfügen (mmol/l)';
  static const String insertValue = 'Wert einfügen!';
  static const String insertTime = 'Zeit einfügen (Minuten ab Start)';
  static const String confirm = 'Bestätigen';
  static const String outOfRange =
      'Der Glukosewert liegt außerhalb des sicheren Bereichs, überprüfen Sie den eingegebenen Wert';
  static const String fiveMinutes =
      'Blutglukosemessung bereits in den letzten 5 Minuten eingefügt, warten Sie, bis der Timer abläuft';
  static const String insertValueforBG =
      'Wert für die Blutglukosemessung einfügen';

  //GIR DIALOG

  static const String insertNewGIR = 'Glukoseinfusion einfügen';
  static const String suggestedGIR = 'Vorgeschlagene Infusion';
  static const String glucoseInfusion = 'Glukoseinfusion: ';
  static const String suggestionOFF = 'Vorschlag AUS';
  static const String administredGIR = 'Verabreichte Infusion (g/min)';
  static const String suggestedGIRdata = 'Vorgeschlagene GIR [g/min]';
  static const String confirmWithoutSpecifying =
      'Wenn Sie ohne Angabe einer alternativen Dosis bestätigen, wird die tatsächliche Dosis die vorgeschlagene sein.';
  static const String insertValidGIR = 'Fehler: GÜLTIGE DOSIS EINTRAGEN';

  //DATA DIALOG
  static const String BGtime = 'BG-Zeit';
  static const String GIRtime = 'GIR-Zeit';
  static const String BG = "BG [mmol/l]";
  static const String administeredGIRdata = 'Verabreichte GIR [g/min]';
  static const String experimentData = 'Experimentdaten';
  static const String loadingError = 'Fehler beim Laden der Daten';
  static const String noData = 'Keine Daten';
  static const String close = 'Schließen';
  static const String ogttValue = 'OGTT BG-Wert [mmol/l]';
}

class ConfirmationDialogsStringsDe {
// CONFIRMATION DIALOGS

// BACK TO HOME
  static const String backToHome = 'Zurück zur Startseite';
  static const String sureBack =
      'Sind Sie sicher, dass Sie zur Startseite zurückkehren möchten?';
  static const String yes = 'Ja';
  static const String cancel = 'Abbrechen';

// STOP EXPERIMENT
  static const String stopExperiment = 'Experiment stoppen';
  static const String sureStop =
      'Sind Sie sicher, dass Sie das Experiment stoppen möchten? Wenn Sie bestätigen, können Sie keine neuen Messungen oder Infusionen hinzufügen.';
  static const String stop = 'Stoppen';
}

class ChartsTitlesStringsDe {
  static const String BG = 'Blutglukose [mmol/l]';
  static const String time = 'Zeit [Minuten]';
  static const String GIR = 'GIR [g/min]';
  static const String suggestedGIR = 'Vorgeschlagene Infusion';
  static const String administredGIR = 'Verabreichte Infusion';
}
