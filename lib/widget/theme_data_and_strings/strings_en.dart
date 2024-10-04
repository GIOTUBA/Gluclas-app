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
  // INSTRUCTION

  static const String instructions = 'Instructions';
  static const String instructionsContent =
      'This is the instruction for the app that helps you monitor the glucose infusion. Click down below to get started BLABLABLA';
  static const String instructionsManual = 'Instruction Manual';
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
  static const String lastGIR = 'Last IV glucose infusion (g/min) : ';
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

  //GIR DIALOG

  static const String insertNewGIR = 'Insert glucose infusion';
  static const String suggestedGIR = 'Suggested Infusion';
  static const String glucoseInfusion = 'Glucose infusion: ';
  static const String suggestionOFF = 'Suggestion OFF';
  static const String administredGIR = 'Administered infusion (g/min)';
  static const String confirmWithoutSpecifying =
      'If you confirm without specifying an alternative dose, the effective dose will be the one suggested.';
  static const String insertValidGIR = 'Error: INSERT A VALID DOSE';

  //DATA DIALOG
  static const String BGtime = 'BG time';
  static const String GIRtime = 'GIR time';
  static const String BG = "BG [mmol/l]";
  static const String administeredGIRdata = 'Administered GIR [g/min]';
  static const String suggestedGIRdata = 'Suggested GIR [g/min]';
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
  static const String BG = 'Blood Glucose [mmol/l]';
  static const String time = 'Time [minutes]';
  static const String GIR = 'GIR [g/min]';
  static const String suggestedGIR = 'Suggested Infusion';
  static const String administeredGIR = 'Administered infusion';
}
