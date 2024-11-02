import 'package:flutter/material.dart';

class HomeStringsEn {
  // HOME

  static const String welcome = 'Welcome to Gluclas 2.0';
  static const String appDescription =
      'The app that helps monitor BG levels in glucose clamps. Click down below to get started';
  static const String createNewExperiment = 'Create new experiment';
  static const String ongoingExperiment = 'Ongoing experiments';
  static const String stoppedExperiment = 'Stopped experiments';
  static const String deleteStoppedExperiment = 'Delete Stopped experiments';
  static const String confirmDeletion = 'Confirm deletion';
  static const String cancel = 'Cancel';
  static const String confirm = 'Confirm';

  static String experimentDeleted(int experimentID) =>
      'Experiment $experimentID has been deleted';
  static String confirmDeletionMessageWithID(int experimentID) =>
      'Are you sure you want to delete Experiment $experimentID?';
}

class SettingsStringsEn {
  // SETTINGS

  static const String settings = 'Settings';
  static const String selectLanguage = 'Select Language';
  static const String instructions = 'Instructions';
}

class InstructionStringsEn {
  static const String instructions = 'Instructions';

  static const introductionContent =
      "Welcome to Gluclas 2.0, the mobile app for glycemic clamp support, particularly for the ISO-IV clamp. This glycemic clamp consists of tracking the glucose absorption curve of the previously performed OGTT. After entering the patient's blood glucose measurement, the app will suggest, via a PID controller, an intravenous glucose infusion value to be administered to the patient to reach the desired glucose level.";
  static const instructionsManual = "Instruction Manual";
  static const sectionIntroduction = "1. Introduction";
  // Sezione Installazione e Configurazione
  static const sectionInstallation = "2. Installation and Setup";
  static const installationContent =
      "Gluclas 2.0 is designed for mobile devices running the Android operating system. To install the app, download and install the provided APK file. Follow the on-screen instructions to complete the installation and configure the app. Make sure to enable the necessary permissions for accessing storage and network.";

  // Sezione Creazione Esperimento
  static const sectionCreateExperiment = "1. Creating an Experiment";
  static const createExperimentContent = """
  After installing the app and selecting the language, you will be taken to the homepage where you can create a new experiment. You will then proceed to the data entry page (onboarding page), where you can enter patient data, such as patient ID, weight, age, etc. The only required fields are patient ID, weight, and the clamp type (ISO-IV). After this, you will upload the OGTT curve to be followed during the clamp by selecting it from the device. The curve uploaded will be the smoothed version provided by unipd. The final page before the experiment displays the uploaded curve for review.
  """;

  // Sezione Inizio Esperimento
  static const sectionStartExperiment = "2. Starting the Experiment";
  static const startExperimentContent = """
  Once the button is pressed, the experiment begins. It is important to synchronize the start of the experiment (decide when to start, such as at -30, -10, or 0). This is agreed upon before beginning the experiment.
  """;

  // Sezione Inserimento Misura di Glicemia
  static const sectionEnterGlycemia = "3. Entering Glycemia Measurement";
  static const enterGlycemiaContent = """
  When the experiment starts, the user is prompted with a pop-up dialog to enter the glycemia measurement and the time it was taken (0 being the start of the experiment). Once confirmed, the value is displayed on the experiment page, which includes a timer (set to 5 minutes), graphs for glycemia and intravenous glucose, and areas showing the last glycemia and glucose values.
  """;

  // Sezione Inserimento Valore di Glucosio Intravenoso
  static const sectionEnterGlucose = "4. Entering Intravenous Glucose Value";
  static const enterGlucoseContent = """
  To activate the suggestion feature, click the "Suggestion" button located at the bottom left. The button will switch from red (off) to green (on), enabling the app's glucose infusion suggestions. Now after entering the glycemia, the user is presented with another dialog suggesting a value for intravenous glucose to be infused. The user can accept or modify this value. Both the dialogs will remain active for 1 minute, after that they will automatically close. The user can still open them with the "add" button below. The experiment proceeds until stopped via the "stop" button.
  """;

  // Sezione Esperimenti in Corso e Fermati
  static const sectionOngoingStoppedExperiments =
      "5. Ongoing and Stopped Experiments";
  static const ongoingStoppedExperimentsContent = """
  Gluclas 2.0 allows multiple experiments to run simultaneously. From the homepage, users can access ongoing experiments through the "Ongoing Experiments" button or stopped experiments through the "Stopped Experiments" button, where data can be reviewed and exported as a .csv file. Experiments can be deleted with the "Delete Stopped Experiments" button.
  """;

  // Sezione Best Practices
  static const sectionBestPractices = "6. Best Practices";
  static const bestPracticesContent = """
  For safe and effective use of Gluclas 2.0, it is recommended to enter the glycemia measurement every 5 minutes, following the request from the pop-up dialog when the timer expires. However, the app supports delays in entering the data and deviations from the normal 5-minute measurement protocol.

  It is important to remember that the intravenous glucose values provided by the app are only suggestions. The final decision to accept or modify them always lies with the clinician.
  """;

  // Sezione Appendice
  static const sectionAppendix = "7. Appendix";
  static const appendixContent = """
  BG = Blood Glucose
  GIR = Glucose Infusion Rate
  """;

  static const String doNotDelete =
      'IMPORTANT: DO NOT UNINSTALL THE APPLICATION FROM THE MOBILE PHONE';
}

class OnboardingStringsEn {
  // ONBOARDING

  static const String onboardingDescription =
      'In the space below, you can provide additional information about the patient that may assist you later in determining the optimal glucose infusion (Patient ID, Weigth and Type of Clamp are mandatory)';
  static const String patientID = 'Patient ID';
  static const String patientGroup = 'Patient Group';
  static const String clampType = 'Type of Clamp';
  static const String age = 'Age (Years)';
  static const String weight = 'Weight (Kg)';
  static const String height = 'Height (cm)';
  static const String gender = 'Gender';
  static const String male = 'Male';
  static const String female = 'Female';
  static const String hyperglycemic = 'Hyperglycemic Clamp';
  static const String euglycemic = 'Euglycemic Clamp';
  static const String hypoglycemic = 'Hypoglycemic Clamp';
  static const String isoIV = 'Iso-IV Clamp';
  static const String confirm = 'Confirm';
  static const String typeOfClampNotSelected = 'Please select "Type of Clamp"';
  static const String patientIDNotFilled =
      'Please fill in the "Patient ID" field';
  static const String patientWeightNotFilled =
      'Please fill in the "Weight" field';
  static const String enterValidNumbers =
      'Please enter valid numbers for Age, Weight, and Height';
  static const String notInserted = 'Not inserted';
  static const String enterReasonableValuesAge =
      'Please enter reasonable values for Age';
  static const String enterReasonableValuesWeight =
      'Please enter a reasonable value for Weight';
  static const String enterReasonableValuesHeight =
      'Please enter a reasonable value for Height';
}

class LandingStringsEn {
  // LANDING

  static const String whenReady =
      'When you are ready, please press the button to start a new experiment';
  static const String uploadFile =
      "Please upload the file before proceeding with the ISO-IV option.";
  static const String selectFile = "Select File";
  static String selectedFile(String? file) => 'Selected file: $file';
  static const String ogttCurve = 'Do you confirm the OGTT curve?';
  static const String cancel = 'Cancel';
  static const String confirm = 'Confirm';
  static const String preparingExp = 'Preparing the experiment ... ';
  static const String thisIsOgtt = 'This is the OGTT curve to track';
}

class ExperimentStringsEn {
  // EXPERIMENT

  static const String back = 'back';
  static const String suggestion = 'Suggestion';
  static const String add = 'Add';
  static const String addMeasurement = 'Add Measurement';
  static const String addInfusion = 'Add Infusion';
  static const String stop = 'Stop';
  static const String newMeasurementIn = 'New measurement in ';
  static const String hyperglycemic = 'Hyperglycemic Clamp';
  static const String euglycemic = 'Euglycemic Clamp';
  static const String hypoglycemic = 'Hypoglycemic Clamp';
  static const String isoIV = 'Iso-IV Clamp';
  static const String lastGIR = 'Last IV glucose infusion (ml/h) : ';
  static const String lastBG = 'Last BG measurement (mmol/l) :';
  static const String noGIR = 'No glucose infusion recorded ';
  static const String at = 'At: ';
  static const String noBG = 'No BG measurement recorded    ';
  static const String infusionAlreadyInserted =
      'Error: Infusion already inserted or Measurement missing.';
  static const String experimentStopped = 'Experiment Stopped';
  static const String invalidTimeFormat = 'Invalid time format';
  static const String invalidTimeRange = 'Invalid time range';
  static const String timeFromStart = 'Time from start (minutes)';
  static const String future = 'You inserted a time in the future';

  // DRAWER

  static const String patientID = 'Patient ID';
  static const String patientGroup = 'Patient Group';
  static const String clampType = 'Type of Clamp';
  static const String age = 'Age (Years)';
  static const String weight = 'Weight (Kg)';
  static const String height = 'Height (cm)';
  static const String gender = 'Gender';
  static const String notInserted = 'Not inserted';
  static String experimentNumberWithID(int idExp) => 'Experiment $idExp';
  static String pzAgewithAge(int age) => '$age Years';
  static String pzWeightwithWeight(double weight) => '$weight Kg';
  static String pzHeightwithHeight(double height) => '$height cm';
  static const String seeExpData = "See Experiment Data";
  static const String exportData = "Export Data";

  //BG DIALOG

  static const String insertNewBG = 'Insert a new measurement';
  static const String insertBGValue = 'Insert BG value (mmol/l)';
  static const String insertValue = 'Insert a value!';
  static const String insertTime = 'Insert time (minutes from start)';
  static const String confirm = 'Confirm';
  static const String outOfRange =
      'The glucose value is out of the safe range, check the inserted value';
  static const String fiveMinutes =
      'Blood glucose measurement already inserted in the last 5 minutes, wait for the timer to expire';
  static const String insertValueforBG =
      'Insert a value for the blood glucose measurement';
  static const String insertValidBGValue = 'Error: insert a valid BG value';

  //GIR DIALOG

  static const String insertNewGIR = 'Insert glucose infusion';
  static const String suggestedGIR = 'Suggested Infusion';
  static const String glucoseInfusion = 'Glucose infusion: ';
  static const String suggestionOFF = 'Suggestion OFF';
  static const String administredGIR = 'Administered infusion (ml/h)';
  static const String confirmWithoutSpecifying =
      'If you confirm without specifying an alternative dose, the effective dose will be the one suggested.';
  static const String insertValidGIRValue = 'Error: insert a valid GIR value';
  static const String insertGIR = 'Insert GIR value ';

  //DATA DIALOG
  static const String BGtime = 'BG time';
  static const String GIRtime = 'GIR time';
  static const String BG = "BG [mmol/l]";
  static const String administeredGIRdata = 'Administered GIR [ml/h]';
  static const String suggestedGIRdata = 'Suggested GIR [ml/h]';
  static const String experimentData = "Experiment Data";
  static const String loadingError = 'Error loading data';
  static const String noData = 'No data available';
  static const String close = 'Close';
  static const String ogttValue = 'OGTT BG value [mmol/l]';
}

class ConfirmationDialogsStringsEn {
// CONFIRMATION DIALOGS

// BACK TO HOME
  static const String backToHome = 'Back to Home';
  static const String sureBack = 'Are you sure you want to go back to home?';
  static const String yes = 'Yes';
  static const String cancel = 'Cancel';

// STOP EXPERIMENT
  static const String stopExperiment = 'Stop Experiment';
  static const String sureStop =
      'Are you sure you want to stop the experiment? If you confirm you will not be able to add new measurements or infusions.';
  static const String stop = 'Stop';
}

class ChartsTitlesStringsEn {
  static const String BG = 'BG [mmol/l]';
  static const String time = 'Time [minutes]';
  static const String GIR = 'GIR [ml/h]';
  static const String suggestedGIR = 'Suggested Infusion';
  static const String administeredGIR = 'Administered infusion';
}
