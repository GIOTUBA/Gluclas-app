import 'package:flutter/material.dart';
import 'package:gluclas_app/screens/landing.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:gluclas_app/widget/theme_data.dart';

class OnboardingPage extends StatefulWidget {
  @override
  _OnboardingPageState createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final TextEditingController _patientIdController = TextEditingController();
  final TextEditingController _genderController = TextEditingController();
  final TextEditingController _typeOfClampController = TextEditingController();
  final TextEditingController _ageController = TextEditingController();
  final TextEditingController _weightController = TextEditingController();
  final TextEditingController _heightController = TextEditingController();
  final TextEditingController _groupController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    MediaQueryData mediaQueryData = MediaQuery.of(context);
    // Ottieni le dimensioni dello schermo
    Size screenSize = mediaQueryData.size;
    double screenWidth = screenSize.width;
    return Scaffold(
      backgroundColor: GluclasAppThemeData.primaryColor,
      appBar: AppBar(
        backgroundColor: GluclasAppThemeData.primaryColor,
      ),
      body: Padding(
        padding: const EdgeInsets.only(left: 16.0, right: 16, top: 2),
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                margin: const EdgeInsets.symmetric(vertical: 10.0),
                padding: const EdgeInsets.all(8.0),
                decoration: BoxDecoration(
                  color: GluclasAppThemeData
                      .primaryColor, // Cambia il colore di sfondo se necessario
                  borderRadius: BorderRadius.circular(10.0),
                ),
                child: Text(
                  'In the space below, you can provide additional information about the patient that may assist you later in determining the optimal glucose infusion (Patient ID and Type of Clamp are mandatory)',
                  style: TextStyle(
                    fontSize: GluclasAppThemeData.smallFontSize + 1.5,
                    color: GluclasAppThemeData.textColor,
                    fontStyle: FontStyle.italic,
                    letterSpacing:
                        1.2, // Aumenta lo spazio tra le lettere per renderlo più leggibile
                  ),
                ),
              ),
              Container(
                margin: const EdgeInsets.symmetric(vertical: 5.0),
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                decoration: BoxDecoration(
                  color: GluclasAppThemeData.tertiaryColor,
                  borderRadius: BorderRadius.circular(10.0),
                  boxShadow: [
                    BoxShadow(
                      color: GluclasAppThemeData.shadowColor,
                      spreadRadius: 2,
                      blurRadius: 5,
                      offset: const Offset(0, 3), // changes position of shadow
                    ),
                  ],
                ),
                child: TextField(
                  controller: _patientIdController,
                  decoration: InputDecoration(
                    labelText: 'Patient ID',
                    labelStyle: TextStyle(
                        color: GluclasAppThemeData.textColor,
                        fontSize: GluclasAppThemeData.smallFontSize),
                    border: InputBorder.none,
                  ),
                  style: TextStyle(color: GluclasAppThemeData.textColor),
                ),
              ),
              Container(
                margin: const EdgeInsets.symmetric(vertical: 5.0),
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                decoration: BoxDecoration(
                  color: GluclasAppThemeData.tertiaryColor,
                  borderRadius: BorderRadius.circular(10.0),
                  boxShadow: [
                    BoxShadow(
                      color: GluclasAppThemeData.shadowColor,
                      spreadRadius: 2,
                      blurRadius: 5,
                      offset: const Offset(0, 3), // changes position of shadow
                    ),
                  ],
                ),
                child: TextField(
                  controller: _groupController,
                  decoration: InputDecoration(
                    labelText: 'Patient group',
                    labelStyle: TextStyle(color: GluclasAppThemeData.textColor),
                    border: InputBorder.none,
                  ),
                  style: TextStyle(color: GluclasAppThemeData.textColor),
                ),
              ),
              Container(
                margin: const EdgeInsets.symmetric(vertical: 5.0),
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                decoration: BoxDecoration(
                  color: GluclasAppThemeData.tertiaryColor,
                  borderRadius: BorderRadius.circular(10.0),
                  boxShadow: [
                    BoxShadow(
                      color: GluclasAppThemeData.shadowColor,
                      spreadRadius: 2,
                      blurRadius: 5,
                      offset: const Offset(0, 3), // changes position of shadow
                    ),
                  ],
                ),
                child: TextField(
                  controller: _ageController,
                  decoration: InputDecoration(
                    labelText: 'Age (Years)',
                    labelStyle: TextStyle(color: GluclasAppThemeData.textColor),
                    border: InputBorder.none,
                  ),
                  style: TextStyle(color: GluclasAppThemeData.textColor),
                ),
              ),
              Container(
                margin: const EdgeInsets.symmetric(vertical: 5.0),
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                decoration: BoxDecoration(
                  color: GluclasAppThemeData.tertiaryColor,
                  borderRadius: BorderRadius.circular(10.0),
                  boxShadow: [
                    BoxShadow(
                      color: GluclasAppThemeData.shadowColor,
                      spreadRadius: 2,
                      blurRadius: 5,
                      offset: const Offset(0, 3), // changes position of shadow
                    ),
                  ],
                ),
                child: TextField(
                  controller: _weightController,
                  decoration: InputDecoration(
                    labelText: 'Weight (Kg)',
                    labelStyle: TextStyle(color: GluclasAppThemeData.textColor),
                    border: InputBorder.none,
                  ),
                  style: TextStyle(color: GluclasAppThemeData.textColor),
                ),
              ),
              Container(
                margin: const EdgeInsets.symmetric(vertical: 5.0),
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                decoration: BoxDecoration(
                  color: GluclasAppThemeData.tertiaryColor,
                  borderRadius: BorderRadius.circular(10.0),
                  boxShadow: [
                    BoxShadow(
                      color: GluclasAppThemeData.shadowColor,
                      spreadRadius: 2,
                      blurRadius: 5,
                      offset: const Offset(0, 3), // changes position of shadow
                    ),
                  ],
                ),
                child: TextField(
                  controller: _heightController,
                  decoration: InputDecoration(
                    labelText: 'Height (cm)',
                    labelStyle: TextStyle(color: GluclasAppThemeData.textColor),
                    border: InputBorder.none,
                  ),
                  style: TextStyle(color: GluclasAppThemeData.textColor),
                ),
              ),
              Container(
                margin: const EdgeInsets.symmetric(vertical: 5.0),
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                decoration: BoxDecoration(
                  color: GluclasAppThemeData.tertiaryColor,
                  borderRadius: BorderRadius.circular(10.0),
                  boxShadow: [
                    BoxShadow(
                      color: GluclasAppThemeData.shadowColor,
                      spreadRadius: 2,
                      blurRadius: 5,
                      offset: const Offset(0, 3), // changes position of shadow
                    ),
                  ],
                ),
                child: DropdownButtonFormField<String>(
                  decoration: InputDecoration(
                    border: InputBorder.none,
                    labelText: 'Gender',
                    labelStyle: TextStyle(color: GluclasAppThemeData.textColor),
                  ),
                  value: _genderController.text.isNotEmpty
                      ? _genderController.text
                      : null,
                  items: ['Male', 'Female'].map((String gender) {
                    return DropdownMenuItem<String>(
                      value: gender,
                      child: Text(gender,
                          style:
                              TextStyle(color: GluclasAppThemeData.textColor)),
                    );
                  }).toList(),
                  onChanged: (String? value) {
                    setState(() {
                      _genderController.text = value ?? '';
                    });
                  },
                ),
              ),
              Container(
                margin: const EdgeInsets.symmetric(vertical: 5.0),
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                decoration: BoxDecoration(
                  color: GluclasAppThemeData.tertiaryColor,
                  borderRadius: BorderRadius.circular(10.0),
                  boxShadow: [
                    BoxShadow(
                      color: GluclasAppThemeData.shadowColor,
                      spreadRadius: 2,
                      blurRadius: 5,
                      offset: const Offset(0, 3), // changes position of shadow
                    ),
                  ],
                ),
                child: DropdownButtonFormField<String>(
                  decoration: InputDecoration(
                    border: InputBorder.none,
                    labelText: 'Type of Clamp',
                    labelStyle: TextStyle(color: GluclasAppThemeData.textColor),
                  ),
                  value: _typeOfClampController.text.isNotEmpty
                      ? _typeOfClampController.text
                      : null,
                  items: [
                    'Hyperglycemic Clamp',
                    'Euglycemic Clamp',
                    'Hypoglycemic Clamp'
                  ].map((String clamp) {
                    return DropdownMenuItem<String>(
                      value: clamp,
                      child: Text(clamp,
                          style:
                              TextStyle(color: GluclasAppThemeData.textColor)),
                    );
                  }).toList(),
                  onChanged: (String? value) {
                    setState(() {
                      _typeOfClampController.text = value ?? '';
                    });
                  },
                ),
              ),
              const SizedBox(height: 18.0),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: GluclasAppThemeData.tertiaryColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(25.0),
                  ),
                ),
                onPressed: () {
                  String typeOfClamp = _typeOfClampController.text.isNotEmpty
                      ? _typeOfClampController.text
                      : '';

                  String pzId = _patientIdController.text.isNotEmpty
                      ? _patientIdController.text
                      : ''; // Ottenere il valore del "Patient ID"

                  // Verifica se il campo "Patient ID" è stato inserito
                  if (pzId.isNotEmpty) {
                    // Verifica se il campo "Type of Clamp" è stato selezionato
                    if (typeOfClamp.isNotEmpty) {
                      String gender = _genderController.text.isNotEmpty
                          ? _genderController.text
                          : 'Not inserted';

                      // Valida e converte l'età
                      int? age = validateAndParse(_ageController.text);

                      // Valida e converte il peso
                      int? weight = validateAndParse(_weightController.text);

                      // Valida e converte l'altezza
                      int? height = validateAndParse(_heightController.text);

                      // Controlla se ci sono errori
                      // Dentro il onPressed dell'ElevatedButton
                      if (age == null || weight == null || height == null) {
                        if (_ageController.text.isNotEmpty ||
                            _weightController.text.isNotEmpty ||
                            _heightController.text.isNotEmpty) {
                          Fluttertoast.showToast(
                            msg:
                                'Please enter valid numbers for Age, Weight, and Height',
                            toastLength: Toast.LENGTH_SHORT,
                            gravity: ToastGravity.BOTTOM,
                            timeInSecForIosWeb: 1,
                            backgroundColor: GluclasAppThemeData.errorColor,
                            textColor: GluclasAppThemeData.tertiaryColor,
                            fontSize: GluclasAppThemeData.smallFontSize,
                          );
                        }
                        return;
                      }

                      String group = _groupController.text.isNotEmpty
                          ? _groupController.text
                          : 'Not inserted';

                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => LandingPage(
                            pzId: pzId,
                            pzgender: gender,
                            pzage: age,
                            pzweight: weight,
                            pzheight: height,
                            typeofclamp: typeOfClamp,
                            pzgroup: group,
                          ),
                        ),
                      );
                    } else {
                      Fluttertoast.showToast(
                        msg: 'Please select "Type of Clamp"',
                        toastLength: Toast.LENGTH_SHORT,
                        gravity: ToastGravity.BOTTOM,
                        timeInSecForIosWeb: 1,
                        backgroundColor: GluclasAppThemeData.errorColor,
                        textColor: GluclasAppThemeData.tertiaryColor,
                        fontSize: GluclasAppThemeData.smallFontSize,
                      );
                      // Se "Type of Clamp" non è stato selezionato, mostra un messaggio di avviso
                    }
                  } else {
                    Fluttertoast.showToast(
                      msg: 'Please fill in the "Patient ID" field',
                      toastLength: Toast.LENGTH_SHORT,
                      timeInSecForIosWeb: 1,
                      backgroundColor: GluclasAppThemeData.errorColor,
                      textColor: GluclasAppThemeData.tertiaryColor,
                      fontSize: GluclasAppThemeData.smallFontSize,
                    );

                    // Se "Patient ID" non è stato inserito, mostra un messaggio di avviso
                  }
                },
                child: Container(
                  width: screenWidth * 0.5,
                  padding: const EdgeInsets.symmetric(vertical: 16.0),
                  child: Text(
                    'Confirm',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: GluclasAppThemeData.textColor,
                      fontSize: GluclasAppThemeData.mediumFontSize,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    ;
  }

  int? validateAndParse(String text) {
    // Controlla se il testo è vuoto
    if (text.isEmpty) {
      return 0; // Non ci sono errori se il campo è vuoto
    }

    // Prova a convertire il testo in un numero intero
    try {
      return int.parse(text);
    } catch (e) {
      // Se la conversione fallisce, restituisci null per indicare un errore
      return null;
    }
  }
}
