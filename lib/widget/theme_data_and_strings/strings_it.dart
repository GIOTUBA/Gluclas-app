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
  static const String instructions = 'Istruzioni';

  static const introductionContent =
      "Benvenuto in Gluclas 2.0, l'app mobile per il supporto durante i clamp glicemici, in particolare per il clamp ISO-IV. Questo clamp glicemico consiste nel seguire la curva di assorbimento di glucosio del OGTT eseguito in precedenza. Dopo aver inserito il valore della glicemia del paziente, l'app suggerirà, tramite un controllore PID, un valore di glucosio intravenoso da somministrare al paziente per raggiungere il livello glicemico desiderato.";
  static const instructionsManual = "Manuale di Istruzioni";
  static const sectionIntroduction = "1. Introduzione";

  // Sezione Installazione e Configurazione
  static const sectionInstallation = "2. Installazione e Configurazione";
  static const installationContent =
      "Gluclas 2.0 è progettata per dispositivi mobili con sistema operativo Android. Per installare l'app, scarica e installa il file APK fornito. Segui le istruzioni sullo schermo per completare l'installazione e configurare l'app. Assicurati di abilitare i permessi necessari per l'accesso alla memoria e alla rete.";

  // Sezione Creazione Esperimento
  static const sectionCreateExperiment = "3. Creazione di un Esperimento";
  static const createExperimentContent = """
  Dopo aver installato l'app e scelto la lingua, si verrà indirizzati alla homepage dove è possibile creare un nuovo esperimento. Successivamente, si passa alla pagina di inserimento dati (onboarding page), dove è possibile inserire i dati del paziente, come l'ID del paziente, il peso, l'età, ecc. I campi obbligatori sono l'ID del paziente, il peso e il tipo di clamp (ISO-IV). Successivamente, si caricherà la curva OGTT da seguire durante il clamp, selezionandola dal dispositivo. La curva caricata sarà la versione smussata fornita da unipd. L'ultima pagina prima dell'esperimento mostra la curva caricata per la revisione.
  """;

  // Sezione Inizio Esperimento
  static const sectionStartExperiment = "4. Inizio dell'Esperimento";
  static const startExperimentContent = """
  Una volta premuto il pulsante, l'esperimento inizia. È importante sincronizzare l'inizio dell'esperimento (decidere quando iniziare, ad esempio a -30, -10 o 0). Questo viene concordato prima dell'inizio dell'esperimento.
  """;

  // Sezione Inserimento Misura di Glicemia
  static const sectionEnterGlycemia = "5. Inserimento della Misura di Glicemia";
  static const enterGlycemiaContent = """
  Quando l'esperimento inizia, viene mostrato un pop-up dialog per inserire la misura della glicemia e l'ora in cui è stata presa (0 è l'inizio dell'esperimento). Una volta confermato, il valore viene visualizzato nella pagina dell'esperimento, che include un timer (impostato su 5 minuti), grafici per la glicemia e il glucosio intravenoso, e le aree che mostrano gli ultimi valori di glicemia e glucosio.
  """;

  // Sezione Inserimento Valore di Glucosio Intravenoso
  static const sectionEnterGlucose =
      "6. Inserimento del Valore di Glucosio Intravenoso";
  static const enterGlucoseContent = """
  Per attivare la funzione di suggerimento, fai clic sul pulsante "Suggerimento" situato in basso a sinistra. Il pulsante passerà da rosso (off) a verde (on), attivando i suggerimenti dell'app per l'infusione di glucosio. Dopo aver inserito la glicemia, viene presentato un altro dialog che suggerisce un valore di glucosio intravenoso da infondere. L'utente può accettare o modificare questo valore. Entrambi i dialog resteranno attivi per 1 minuto, dopodiché si chiuderanno automaticamente. L'utente può riaprirli tramite il pulsante "Aggiungi" in basso. L'esperimento prosegue fino a quando viene interrotto tramite il pulsante "Stop".
  """;

  // Sezione Esperimenti in Corso e Fermati
  static const sectionOngoingStoppedExperiments =
      "7. Esperimenti in Corso e Fermati";
  static const ongoingStoppedExperimentsContent = """
  Gluclas 2.0 consente di eseguire più esperimenti contemporaneamente. Dalla homepage, gli utenti possono accedere agli esperimenti in corso tramite il pulsante "Esperimenti in Corso" o agli esperimenti fermati tramite il pulsante "Esperimenti Fermati", dove i dati possono essere visualizzati ed esportati come file .csv. Gli esperimenti fermati possono essere eliminati tramite il pulsante "Cancella Esperimenti Fermati".
  """;

  // Sezione Best Practices
  static const sectionBestPractices = "8. Best Practices";
  static const bestPracticesContent = """
  Per un utilizzo sicuro ed efficace di Gluclas 2.0, è consigliato inserire la misura della glicemia ogni 5 minuti, seguendo la richiesta del pop-up dialog quando il timer scade. Tuttavia, l'app supporta ritardi nell'inserimento dei dati e deviazioni dal normale protocollo di misurazione ogni 5 minuti.

  È importante ricordare che i valori di glucosio intravenoso forniti dall'app sono solo suggerimenti. La decisione finale se accettarli o modificarli spetta sempre al clinico.
  """;

  // Sezione Appendice
  static const sectionAppendix = "9. Appendice";
  static const appendixContent = """
  BG = Glicemia (Blood Glucose)
  GIR = Tasso di Infusione di Glucosio (Glucose Infusion Rate)
  """;
  static const String doNotDelete =
      'IMPORTANTE: NON DISINSTALLARE QUESTA APPLICAZIONE DAL DISPOSITIVO MOBILE';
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
  static const String lastGIR = 'Ultima infusione di glucosio (ml/h) : ';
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
  static const String future = 'Hai inserito un tempo nel futuro';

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
  static const String administredGIR = 'Infusione somministrata (ml/h)';
  static const String confirmWithoutSpecifying =
      'Se confermi senza specificare un valore alternativo, l\' infusione effettiva sarà quella suggerita.';
  static const String insertValidGIR = 'Errore: INSERISCI UNA VALORE VALIDO';

  //DATA DIALOG
  static const String BGtime = 'Tempo BG';
  static const String GIRtime = 'Tempo GIR';
  static const String BG = "BG [mmol/l]";
  static const String administeredGIRdata = 'GIR somministrato [ml/h]';
  static const String suggestedGIRdata = 'GIR suggerito [ml/h]';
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
  static const String GIR = 'GIR [ml/h]';
  static const String suggestedGIR = 'Infusione  Suggerita';
  static const String administredGIR = 'Infusione Somministrata';
}
