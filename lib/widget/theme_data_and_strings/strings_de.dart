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

// INSTRUCTION

class InstructionStringsDe {
  static const String instructions = 'Anweisungen';

  static const introductionContent =
      "Willkommen bei Gluclas 2.0, der mobilen App zur Unterstützung von glykämischen Klammern, insbesondere für die ISO-IV-Klammer. Diese glykämische Klammer besteht darin, die Glukoseaufnahme-Kurve des zuvor durchgeführten OGTT zu verfolgen. Nachdem der Blutzuckerwert des Patienten eingegeben wurde, schlägt die App, über einen PID-Controller, einen intravenösen Glukosewert vor, der dem Patienten verabreicht werden soll, um das gewünschte Blutzuckerniveau zu erreichen.";
  static const instructionsManual = "Anleitungshandbuch";
  static const sectionIntroduction = "1. Einführung";

  // Sezione Installazione e Configurazione
  static const sectionInstallation = "2. Installation und Einrichtung";
  static const installationContent =
      "Gluclas 2.0 ist für mobile Geräte mit dem Android-Betriebssystem konzipiert. Um die App zu installieren, laden Sie die bereitgestellte APK-Datei herunter und installieren Sie sie. Befolgen Sie die Anweisungen auf dem Bildschirm, um die Installation abzuschließen und die App zu konfigurieren. Stellen Sie sicher, dass Sie die erforderlichen Berechtigungen für den Zugriff auf Speicher und Netzwerk aktivieren.";

  // Sezione Creazione Esperimento
  static const sectionCreateExperiment = "3. Erstellen eines Experiments";
  static const createExperimentContent = """
  Nachdem Sie die App installiert und die Sprache ausgewählt haben, gelangen Sie zur Startseite, auf der Sie ein neues Experiment erstellen können. Anschließend gelangen Sie zur Dateneingabeseite (Onboarding-Seite), auf der Sie Patientendaten wie Patienten-ID, Gewicht, Alter usw. eingeben können. Die Pflichtfelder sind die Patienten-ID, das Gewicht und der Typ der Klammer (ISO-IV). Anschließend wird die zu verfolgende OGTT-Kurve während der Klammer vom Gerät hochgeladen. Die hochgeladene Kurve ist die geglättete Version, die von unipd bereitgestellt wurde. Die letzte Seite vor dem Experiment zeigt die hochgeladene Kurve zur Überprüfung an.
  """;

  // Sezione Inizio Esperimento
  static const sectionStartExperiment = "4. Start des Experiments";
  static const startExperimentContent = """
  Sobald der Button gedrückt wird, beginnt das Experiment. Es ist wichtig, den Beginn des Experiments zu synchronisieren (entscheiden Sie, wann das Experiment gestartet werden soll, z.B. bei -30, -10 oder 0). Dies wird vor Beginn des Experiments vereinbart.
  """;

  // Sezione Inserimento Misura di Glicemia
  static const sectionEnterGlycemia = "5. Eingabe der Blutzuckermessung";
  static const enterGlycemiaContent = """
  Wenn das Experiment beginnt, wird der Benutzer mit einem Pop-up-Dialog aufgefordert, den Blutzuckerwert und die Uhrzeit einzugeben, zu der er gemessen wurde (0 ist der Beginn des Experiments). Sobald bestätigt, wird der Wert auf der Experimentseite angezeigt, die einen Timer (auf 5 Minuten eingestellt), Diagramme für Blutzucker und intravenösen Glukosewert und Bereiche zeigt, in denen die letzten Blutzucker- und Glukosewerte angezeigt werden.
  """;

  // Sezione Inserimento Valore di Glucosio Intravenoso
  static const sectionEnterGlucose =
      "6. Eingabe des intravenösen Glukosewertes";
  static const enterGlucoseContent = """
  Um die Vorschlagsfunktion zu aktivieren, klicken Sie auf die Schaltfläche "Vorschlag" unten links. Die Schaltfläche wechselt von Rot (aus) zu Grün (ein), wodurch die Vorschläge der App zur Glukoseinfusion aktiviert werden. Nach der Eingabe des Blutzuckers wird dem Benutzer ein weiterer Dialog angezeigt, in dem ein Wert für die intravenöse Glukoseinfusion vorgeschlagen wird. Der Benutzer kann diesen Wert akzeptieren oder ändern. Beide Dialoge bleiben 1 Minute lang aktiv, danach werden sie automatisch geschlossen. Der Benutzer kann sie weiterhin über die Schaltfläche "Hinzufügen" unten öffnen. Das Experiment läuft weiter, bis es über die Schaltfläche "Stopp" beendet wird.
  """;

  // Sezione Esperimenti in Corso e Fermati
  static const sectionOngoingStoppedExperiments =
      "7. Laufende und gestoppte Experimente";
  static const ongoingStoppedExperimentsContent = """
  Gluclas 2.0 ermöglicht das gleichzeitige Durchführen mehrerer Experimente. Von der Startseite aus können Benutzer auf laufende Experimente über die Schaltfläche "Laufende Experimente" oder auf gestoppte Experimente über die Schaltfläche "Gestoppte Experimente" zugreifen, wo Daten überprüft und als .csv-Datei exportiert werden können. Gestoppte Experimente können über die Schaltfläche "Gestoppte Experimente löschen" gelöscht werden.
  """;

  // Sezione Best Practices
  static const sectionBestPractices = "8. Best Practices";
  static const bestPracticesContent = """
  Für eine sichere und effektive Verwendung von Gluclas 2.0 wird empfohlen, die Blutzuckermessung alle 5 Minuten einzugeben und den Pop-up-Dialog zu befolgen, wenn der Timer abläuft. Die App unterstützt jedoch auch Verzögerungen bei der Dateneingabe und Abweichungen vom normalen 5-Minuten-Messprotokoll.

  Es ist wichtig zu beachten, dass die von der App bereitgestellten intravenösen Glukosewerte nur Vorschläge sind. Die endgültige Entscheidung, ob diese akzeptiert oder geändert werden, liegt immer beim Kliniker.
  """;

  // Sezione Appendice
  static const sectionAppendix = "9. Anhang";
  static const appendixContent = """
  BG = Blutzucker (Blood Glucose)
  GIR = Glukose-Infusionsrate (Glucose Infusion Rate)
  """;

  static const String doNotDelete =
      'WICHTIG: DEINSTALLIEREN SIE DIE ANWENDUNG NICHT VOM MOBILTELEFON';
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
  static const String lastGIR = 'Letzte IV-Glukoseinfusion (ml/h): ';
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
  static const String future = 'Sie haben eine Zeit in der Zukunft eingegeben';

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
  static const String administredGIR = 'Verabreichte Infusion (ml/h)';
  static const String suggestedGIRdata = 'Vorgeschlagene GIR [ml/h]';
  static const String confirmWithoutSpecifying =
      'Wenn Sie ohne Angabe einer alternativen Dosis bestätigen, wird die tatsächliche Dosis die vorgeschlagene sein.';
  static const String insertValidGIR = 'Fehler: GÜLTIGE DOSIS EINTRAGEN';

  //DATA DIALOG
  static const String BGtime = 'BG-Zeit';
  static const String GIRtime = 'GIR-Zeit';
  static const String BG = "BG [mmol/l]";
  static const String administeredGIRdata = 'Verabreichte GIR [ml/h]';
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
  static const String GIR = 'GIR [ml/h]';
  static const String suggestedGIR = 'Vorgeschlagene Infusion';
  static const String administredGIR = 'Verabreichte Infusion';
}
