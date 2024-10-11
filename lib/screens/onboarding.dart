import 'package:flutter/material.dart';
import 'package:gluclas_app/language_provider.dart';
import 'package:gluclas_app/screens/landing.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:gluclas_app/screens/smoothing.dart';
import 'package:gluclas_app/screens/upload_file.dart';
import 'package:gluclas_app/widget/theme_data_and_strings/strings_de.dart';
import 'package:gluclas_app/widget/theme_data_and_strings/strings_it.dart';
import 'package:gluclas_app/widget/theme_data_and_strings/theme_data.dart';
import 'package:gluclas_app/widget/theme_data_and_strings/strings_en.dart';
import 'package:provider/provider.dart';

// This is the onboarding page, where the user gives information about the patient, patientID and type of clamp are mandatory for the experiment to start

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
    final languageProvider =
        Provider.of<LanguageProvider>(context, listen: false);
    final isEnglish = languageProvider.currentLanguage == 'en';
    final isItalian = languageProvider.currentLanguage == 'it';
    final isGerman = languageProvider.currentLanguage == 'de';

    // screen dimensions
    final screenSize = MediaQuery.of(context).size;
    final screenWidth = screenSize.width;
    final screenHeight = screenSize.height;

    //
    return Scaffold(
      backgroundColor: GluclasAppThemeData.primaryColor,
      appBar: AppBar(
        backgroundColor: GluclasAppThemeData.primaryColor,
      ),
      body: Padding(
        padding: EdgeInsets.only(
            left: screenHeight / 784 * 16.0,
            right: screenHeight / 784 * 16,
            top: screenHeight / 784 * 2),
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                margin:
                    EdgeInsets.symmetric(vertical: screenHeight / 784 * 10.0),
                padding: EdgeInsets.all(screenHeight / 784 * 8.0),
                decoration: BoxDecoration(
                  color: GluclasAppThemeData
                      .primaryColor, // Cambia il colore di sfondo se necessario
                  borderRadius:
                      BorderRadius.circular(screenHeight / 784 * 10.0),
                ),
                child: Text(
                  isEnglish
                      ? OnboardingStringsEn.onboardingDescription
                      : isItalian
                          ? OnboardingStringsIt.onboardingDescription
                          : OnboardingStringsDe.onboardingDescription,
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
                margin:
                    EdgeInsets.symmetric(vertical: screenHeight / 784 * 5.0),
                padding:
                    EdgeInsets.symmetric(horizontal: screenHeight / 784 * 16.0),
                decoration: BoxDecoration(
                  color: GluclasAppThemeData.tertiaryColor,
                  borderRadius:
                      BorderRadius.circular(screenHeight / 784 * 10.0),
                  boxShadow: [
                    BoxShadow(
                      color: GluclasAppThemeData.shadowColor,
                      spreadRadius: 2,
                      blurRadius: 5,
                      offset: Offset(0,
                          screenHeight / 784 * 3), // changes position of shadow
                    ),
                  ],
                ),

                // patientID text field

                child: TextField(
                  controller: _patientIdController,
                  decoration: InputDecoration(
                    labelText: isEnglish
                        ? OnboardingStringsEn.patientID
                        : isItalian
                            ? OnboardingStringsIt.patientID
                            : OnboardingStringsDe.patientID,
                    labelStyle: TextStyle(
                        color: GluclasAppThemeData.textColor,
                        fontSize: GluclasAppThemeData.smallFontSize),
                    border: InputBorder.none,
                  ),
                  style: TextStyle(color: GluclasAppThemeData.textColor),
                ),
              ),
              Container(
                margin:
                    EdgeInsets.symmetric(vertical: screenHeight / 784 * 5.0),
                padding:
                    EdgeInsets.symmetric(horizontal: screenHeight / 784 * 16.0),
                decoration: BoxDecoration(
                  color: GluclasAppThemeData.tertiaryColor,
                  borderRadius:
                      BorderRadius.circular(screenHeight / 784 * 10.0),
                  boxShadow: [
                    BoxShadow(
                      color: GluclasAppThemeData.shadowColor,
                      spreadRadius: 2,
                      blurRadius: 5,
                      offset: Offset(0,
                          screenHeight / 784 * 3), // changes position of shadow
                    ),
                  ],
                ),

                // patientGroup text field

                child: TextField(
                  controller: _groupController,
                  decoration: InputDecoration(
                    labelText: isEnglish
                        ? OnboardingStringsEn.patientGroup
                        : isItalian
                            ? OnboardingStringsIt.patientGroup
                            : OnboardingStringsDe.patientGroup,
                    labelStyle: TextStyle(color: GluclasAppThemeData.textColor),
                    border: InputBorder.none,
                  ),
                  style: TextStyle(color: GluclasAppThemeData.textColor),
                ),
              ),
              Container(
                margin:
                    EdgeInsets.symmetric(vertical: screenHeight / 784 * 5.0),
                padding:
                    EdgeInsets.symmetric(horizontal: screenHeight / 784 * 16.0),
                decoration: BoxDecoration(
                  color: GluclasAppThemeData.tertiaryColor,
                  borderRadius: BorderRadius.circular(10.0),
                  boxShadow: [
                    BoxShadow(
                      color: GluclasAppThemeData.shadowColor,
                      spreadRadius: 2,
                      blurRadius: 5,
                      offset: Offset(0, 3), // changes position of shadow
                    ),
                  ],
                ),

                // age text field

                child: TextField(
                  controller: _ageController,
                  decoration: InputDecoration(
                    labelText: isEnglish
                        ? OnboardingStringsEn.age
                        : isItalian
                            ? OnboardingStringsIt.age
                            : OnboardingStringsDe.age,
                    labelStyle: TextStyle(color: GluclasAppThemeData.textColor),
                    border: InputBorder.none,
                  ),
                  style: TextStyle(color: GluclasAppThemeData.textColor),
                ),
              ),
              Container(
                margin:
                    EdgeInsets.symmetric(vertical: screenHeight / 784 * 5.0),
                padding:
                    EdgeInsets.symmetric(horizontal: screenHeight / 784 * 16.0),
                decoration: BoxDecoration(
                  color: GluclasAppThemeData.tertiaryColor,
                  borderRadius:
                      BorderRadius.circular(screenHeight / 784 * 10.0),
                  boxShadow: [
                    BoxShadow(
                      color: GluclasAppThemeData.shadowColor,
                      spreadRadius: 2,
                      blurRadius: 5,
                      offset: Offset(0,
                          screenHeight / 784 * 3), // changes position of shadow
                    ),
                  ],
                ),

                // weight text field

                child: TextField(
                  controller: _weightController,
                  decoration: InputDecoration(
                    labelText: isEnglish
                        ? OnboardingStringsEn.weight
                        : isItalian
                            ? OnboardingStringsIt.weight
                            : OnboardingStringsDe.weight,
                    labelStyle: TextStyle(color: GluclasAppThemeData.textColor),
                    border: InputBorder.none,
                  ),
                  style: TextStyle(color: GluclasAppThemeData.textColor),
                ),
              ),
              Container(
                margin:
                    EdgeInsets.symmetric(vertical: screenHeight / 784 * 5.0),
                padding:
                    EdgeInsets.symmetric(horizontal: screenHeight / 784 * 16.0),
                decoration: BoxDecoration(
                  color: GluclasAppThemeData.tertiaryColor,
                  borderRadius:
                      BorderRadius.circular(screenHeight / 784 * 10.0),
                  boxShadow: [
                    BoxShadow(
                      color: GluclasAppThemeData.shadowColor,
                      spreadRadius: 2,
                      blurRadius: 5,
                      offset: Offset(0,
                          screenHeight / 784 * 3), // changes position of shadow
                    ),
                  ],
                ),

                // height text field

                child: TextField(
                  controller: _heightController,
                  decoration: InputDecoration(
                    labelText: isEnglish
                        ? OnboardingStringsEn.height
                        : isItalian
                            ? OnboardingStringsIt.height
                            : OnboardingStringsDe.height,
                    labelStyle: TextStyle(color: GluclasAppThemeData.textColor),
                    border: InputBorder.none,
                  ),
                  style: TextStyle(color: GluclasAppThemeData.textColor),
                ),
              ),
              Container(
                margin:
                    EdgeInsets.symmetric(vertical: screenHeight / 784 * 5.0),
                padding:
                    EdgeInsets.symmetric(horizontal: screenHeight / 784 * 16.0),
                decoration: BoxDecoration(
                  color: GluclasAppThemeData.tertiaryColor,
                  borderRadius:
                      BorderRadius.circular(screenHeight / 784 * 10.0),
                  boxShadow: [
                    BoxShadow(
                      color: GluclasAppThemeData.shadowColor,
                      spreadRadius: 2,
                      blurRadius: 5,
                      offset: Offset(0,
                          screenHeight / 784 * 3), // changes position of shadow
                    ),
                  ],
                ),

                // gender dropdown

                child: DropdownButtonFormField<String>(
                  decoration: InputDecoration(
                    border: InputBorder.none,
                    labelText: isEnglish
                        ? OnboardingStringsEn.gender
                        : isItalian
                            ? OnboardingStringsIt.gender
                            : OnboardingStringsDe.gender,
                    labelStyle: TextStyle(color: GluclasAppThemeData.textColor),
                  ),
                  value: _genderController.text.isNotEmpty
                      ? _genderController.text
                      : null,
                  items: [
                    isEnglish
                        ? OnboardingStringsEn.male
                        : isItalian
                            ? OnboardingStringsIt.male
                            : OnboardingStringsDe.male,
                    isEnglish
                        ? OnboardingStringsEn.female
                        : isItalian
                            ? OnboardingStringsIt.female
                            : OnboardingStringsDe.female
                  ].map((String gender) {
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

              // type of clamp dropdown

              Container(
                  margin:
                      EdgeInsets.symmetric(vertical: screenHeight / 784 * 5.0),
                  padding: EdgeInsets.symmetric(
                      horizontal: screenHeight / 784 * 16.0),
                  decoration: BoxDecoration(
                    color: GluclasAppThemeData.tertiaryColor,
                    borderRadius:
                        BorderRadius.circular(screenHeight / 784 * 10.0),
                    boxShadow: [
                      BoxShadow(
                        color: GluclasAppThemeData.shadowColor,
                        spreadRadius: 2,
                        blurRadius: 5,
                        offset: Offset(
                            0,
                            screenHeight /
                                784 *
                                3), // changes position of shadow
                      ),
                    ],
                  ),
                  child: DropdownButtonFormField<String>(
                    decoration: InputDecoration(
                      border: InputBorder.none,
                      labelText: isEnglish
                          ? OnboardingStringsEn.clampType
                          : isItalian
                              ? OnboardingStringsIt.clampType
                              : OnboardingStringsDe.clampType,
                      labelStyle:
                          TextStyle(color: GluclasAppThemeData.textColor),
                    ),
                    value: _typeOfClampController.text.isNotEmpty
                        ? _typeOfClampController.text
                        : null,
                    items: [
                      isEnglish
                          ? OnboardingStringsEn.hyperglycemic
                          : isItalian
                              ? OnboardingStringsIt.hyperglycemic
                              : OnboardingStringsDe.hyperglycemic,
                      isEnglish
                          ? OnboardingStringsEn.euglycemic
                          : isItalian
                              ? OnboardingStringsIt.euglycemic
                              : OnboardingStringsDe.euglycemic,
                      isEnglish
                          ? OnboardingStringsEn.hypoglycemic
                          : isItalian
                              ? OnboardingStringsIt.hypoglycemic
                              : OnboardingStringsDe.hypoglycemic,
                      isEnglish
                          ? OnboardingStringsEn.isoIV
                          : isItalian
                              ? OnboardingStringsIt.isoIV
                              : OnboardingStringsDe.isoIV,
                    ].map((String clamp) {
                      // Disabilita i primi 3 tipi di clamp
                      bool isDisabled =
                          clamp == OnboardingStringsEn.hyperglycemic ||
                              clamp == OnboardingStringsEn.euglycemic ||
                              clamp == OnboardingStringsEn.hypoglycemic ||
                              clamp == OnboardingStringsIt.hyperglycemic ||
                              clamp == OnboardingStringsIt.euglycemic ||
                              clamp == OnboardingStringsIt.hypoglycemic ||
                              clamp == OnboardingStringsDe.hyperglycemic ||
                              clamp == OnboardingStringsDe.euglycemic ||
                              clamp == OnboardingStringsDe.hypoglycemic;

                      return DropdownMenuItem<String>(
                        value: clamp,
                        enabled:
                            !isDisabled, // Disabilita le opzioni se è uno dei primi 3 clamp
                        child: Text(
                          clamp,
                          style: TextStyle(
                            color: isDisabled
                                ? Colors
                                    .grey // Grigio per gli elementi disabilitati
                                : GluclasAppThemeData.textColor,
                          ),
                        ),
                      );
                    }).toList(),
                    onChanged: (String? value) {
                      if (value != null &&
                          value != OnboardingStringsEn.hyperglycemic &&
                          value != OnboardingStringsEn.euglycemic &&
                          value != OnboardingStringsEn.hypoglycemic &&
                          value != OnboardingStringsDe.hyperglycemic &&
                          value != OnboardingStringsDe.euglycemic &&
                          value != OnboardingStringsDe.hypoglycemic &&
                          value != OnboardingStringsIt.hyperglycemic &&
                          value != OnboardingStringsIt.euglycemic &&
                          value != OnboardingStringsIt.hypoglycemic) {
                        setState(() {
                          _typeOfClampController.text = value;
                        });
                      }
                    },
                  )),

              SizedBox(height: screenHeight / 784 * 18.0),

              // Confirm button, if the patientID and type of clamp are not filled, a toast message will be shown

              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: GluclasAppThemeData.tertiaryColor,
                  shape: RoundedRectangleBorder(
                    borderRadius:
                        BorderRadius.circular(screenHeight / 784 * 25.0),
                  ),
                ),
                onPressed: () {
                  String typeOfClamp = _typeOfClampController.text.isNotEmpty
                      ? _typeOfClampController.text
                      : '';

                  String pzId = _patientIdController.text.isNotEmpty
                      ? _patientIdController.text
                      : ''; // Ottenere il valore del "Patient ID"

                  String pzWeight = _weightController.text.isNotEmpty
                      ? _weightController.text
                      : '';

// Verifica se il campo "Patient ID" è stato inserito
                  if (pzId.isNotEmpty) {
                    // Verifica se il campo "Type of Clamp" è stato selezionato
                    if (typeOfClamp.isNotEmpty) {
                      // Verifica se il peso è stato inserito
                      if (pzWeight.isNotEmpty) {
                        String gender = _genderController.text.isNotEmpty
                            ? _genderController.text
                            : isEnglish
                                ? OnboardingStringsEn.notInserted
                                : isItalian
                                    ? OnboardingStringsIt.notInserted
                                    : OnboardingStringsDe.notInserted;

                        // Valida e converte l'età
                        int? age = validateAndParse_int(_ageController.text);

                        // Valida e converte il peso
                        double? weight =
                            validateAndParse_double(_weightController.text);

                        // Valida e converte l'altezza
                        double? height =
                            validateAndParse_double(_heightController.text);

                        // Controlla se ci sono errori
                        if (age == null || weight == null || height == null) {
                          if (_ageController.text.isNotEmpty ||
                              _weightController.text.isNotEmpty ||
                              _heightController.text.isNotEmpty) {
                            Fluttertoast.showToast(
                              msg: isEnglish
                                  ? OnboardingStringsEn.enterValidNumbers
                                  : isItalian
                                      ? OnboardingStringsIt.enterValidNumbers
                                      : OnboardingStringsDe.enterValidNumbers,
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

                        if (age != -1 && (age < 0 || age > 120)) {
                          Fluttertoast.showToast(
                            msg: isEnglish
                                ? OnboardingStringsEn.enterReasonableValuesAge
                                : isItalian
                                    ? OnboardingStringsIt
                                        .enterReasonableValuesAge
                                    : OnboardingStringsDe
                                        .enterReasonableValuesAge,
                            toastLength: Toast.LENGTH_SHORT,
                            gravity: ToastGravity.BOTTOM,
                            timeInSecForIosWeb: 1,
                            backgroundColor: GluclasAppThemeData.errorColor,
                            textColor: GluclasAppThemeData.tertiaryColor,
                            fontSize: GluclasAppThemeData.smallFontSize,
                          );
                          return;
                        }

                        if (weight != -1 && (weight < 30 || weight > 300)) {
                          Fluttertoast.showToast(
                            msg: isEnglish
                                ? OnboardingStringsEn
                                    .enterReasonableValuesWeight
                                : isItalian
                                    ? OnboardingStringsIt
                                        .enterReasonableValuesWeight
                                    : OnboardingStringsDe
                                        .enterReasonableValuesWeight,
                            toastLength: Toast.LENGTH_SHORT,
                            gravity: ToastGravity.BOTTOM,
                            timeInSecForIosWeb: 1,
                            backgroundColor: GluclasAppThemeData.errorColor,
                            textColor: GluclasAppThemeData.tertiaryColor,
                            fontSize: GluclasAppThemeData.smallFontSize,
                          );
                          return;
                        }

                        if (height != -1 && (height < 50 || height > 250)) {
                          Fluttertoast.showToast(
                            msg: isEnglish
                                ? OnboardingStringsEn
                                    .enterReasonableValuesHeight
                                : isItalian
                                    ? OnboardingStringsIt
                                        .enterReasonableValuesHeight
                                    : OnboardingStringsDe
                                        .enterReasonableValuesHeight,
                            toastLength: Toast.LENGTH_SHORT,
                            gravity: ToastGravity.BOTTOM,
                            timeInSecForIosWeb: 1,
                            backgroundColor: GluclasAppThemeData.errorColor,
                            textColor: GluclasAppThemeData.tertiaryColor,
                            fontSize: GluclasAppThemeData.smallFontSize,
                          );
                          return;
                        }

                        String group = _groupController.text.isNotEmpty
                            ? _groupController.text
                            : isEnglish
                                ? OnboardingStringsEn.notInserted
                                : isItalian
                                    ? OnboardingStringsIt.notInserted
                                    : OnboardingStringsDe.notInserted;

                        if (typeOfClamp == OnboardingStringsEn.isoIV ||
                            typeOfClamp == OnboardingStringsIt.isoIV ||
                            typeOfClamp == OnboardingStringsDe.isoIV) {
                          // Navigator.push(
                          //   context,
                          //   MaterialPageRoute(
                          //     builder: (context) => SmoothingPage(
                          //       pzId: pzId,
                          //       pzgender: gender,
                          //       pzage: age,
                          //       pzweight: weight,
                          //       pzheight: height,
                          //       typeofclamp: typeOfClamp,
                          //       pzgroup: group,
                          //     ),
                          //   ),
                          // );
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => UploadFilePage(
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
                        }
                      } else {
                        Fluttertoast.showToast(
                          msg: isEnglish
                              ? OnboardingStringsEn.patientWeightNotFilled
                              : isItalian
                                  ? OnboardingStringsIt.patientWeightNotFilled
                                  : OnboardingStringsDe.patientWeightNotFilled,
                          toastLength: Toast.LENGTH_SHORT,
                          gravity: ToastGravity.BOTTOM,
                          timeInSecForIosWeb: 1,
                          backgroundColor: GluclasAppThemeData.errorColor,
                          textColor: GluclasAppThemeData.tertiaryColor,
                          fontSize: GluclasAppThemeData.smallFontSize,
                        );
                      }
                    } else {
                      Fluttertoast.showToast(
                        msg: isEnglish
                            ? OnboardingStringsEn.typeOfClampNotSelected
                            : isItalian
                                ? OnboardingStringsIt.typeOfClampNotSelected
                                : OnboardingStringsDe.typeOfClampNotSelected,
                        toastLength: Toast.LENGTH_SHORT,
                        gravity: ToastGravity.BOTTOM,
                        timeInSecForIosWeb: 1,
                        backgroundColor: GluclasAppThemeData.errorColor,
                        textColor: GluclasAppThemeData.tertiaryColor,
                        fontSize: GluclasAppThemeData.smallFontSize,
                      );
                    }
                  } else {
                    Fluttertoast.showToast(
                      msg: isEnglish
                          ? OnboardingStringsEn.patientIDNotFilled
                          : isItalian
                              ? OnboardingStringsIt.patientIDNotFilled
                              : OnboardingStringsDe.patientIDNotFilled,
                      toastLength: Toast.LENGTH_SHORT,
                      timeInSecForIosWeb: 1,
                      backgroundColor: GluclasAppThemeData.errorColor,
                      textColor: GluclasAppThemeData.tertiaryColor,
                      fontSize: GluclasAppThemeData.smallFontSize,
                    );
                  }
                },
                child: Container(
                  width: screenWidth * 0.5,
                  padding:
                      EdgeInsets.symmetric(vertical: screenHeight / 784 * 16.0),
                  child: Text(
                    isEnglish
                        ? OnboardingStringsEn.confirm
                        : isItalian
                            ? OnboardingStringsIt.confirm
                            : OnboardingStringsDe.confirm,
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

  // function to validate and parse the text entered in the text field
  int? validateAndParse_int(String text) {
    // Controlla se il testo è vuoto
    if (text.isEmpty) {
      return -1; // Non ci sono errori se il campo è vuoto
    }

    // Prova a convertire il testo in un numero intero
    try {
      return int.parse(text);
    } catch (e) {
      // Se la conversione fallisce, restituisci null per indicare un errore
      return null;
    }
  }

  double? validateAndParse_double(String text) {
    // Controlla se il testo è vuoto
    if (text.isEmpty) {
      return -1; // Non ci sono errori se il campo è vuoto
    }

    // Prova a convertire il testo in un numero intero
    try {
      return double.parse(text);
    } catch (e) {
      // Se la conversione fallisce, restituisci null per indicare un errore
      return null;
    }
  }
}
