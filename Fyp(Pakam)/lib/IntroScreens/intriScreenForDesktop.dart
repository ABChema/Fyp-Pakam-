import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:fyppakam/Pages/Desktop/DesktopHome.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:introduction_screen/introduction_screen.dart';

import '../Model/User_model.dart';
import '../Services/DartService/dartServerCotrollers.dart';
import '../Services/FireStoreDB.dart';
import '../components/CustomButton.dart';
import '../components/CustomTextField.dart';
class Introscreenfordesktop extends StatefulWidget {
  const Introscreenfordesktop({super.key});

  @override
  State<Introscreenfordesktop> createState() => _IntroscreenfordesktopState();
}

class _IntroscreenfordesktopState extends State<Introscreenfordesktop> {
  @override
  final introKey = GlobalKey<IntroductionScreenState>();
  final TextEditingController _dateOfBirthController = TextEditingController();
  final TextEditingController _genderController = TextEditingController();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _brandNameController = TextEditingController();
  final TextEditingController _brandCodeController = TextEditingController();
  final TextEditingController _countryController = TextEditingController();
  final TextEditingController _cityController = TextEditingController();
  double? height;
  double? width;
  final _auth = FirebaseAuth.instance;
  User? user;
  String? _selectedCountry;
  String? _selectedCity;
  String? _selectedGender; // Add this line for gender selection

  final List<String> _countries = [
    "Pakistan",
    "United States",
    "United Kingdom",
    "India"
  ];

  // Add gender options
  final List<String> _genderOptions = [
    "Male",
    "Female"
  ];

  final Map<String, List<String>> _countryCityMap = {
    "Pakistan": ["Lahore", "Karachi", "Islamabad", "Quetta", "Peshawar"],
    "India": ["Delhi", "Mumbai", "Amritsar", "Goa", "Srinagar"],
    "United States": [
      "New York City",
      "Chicago",
      "Los Angeles",
      "Houston",
      "Dallas"
    ],
    "United Kingdom": [
      "London",
      "Boston",
      "Manchester",
      "Liverpool",
      "Bristol"
    ],
  };

  PageViewModel _welcomePage() {
    return PageViewModel(
      title: "Welcome",
      body: "Let's get started!\n"
          "Build your business with us",

      image: Center(
        child:Image.asset(
          'assets/logo.png',
          height: 400,
        ),
      ),
      decoration: PageDecoration(
        titleTextStyle: TextStyle(fontSize: 28.0, fontWeight: FontWeight.bold),
        bodyTextStyle: TextStyle(fontSize: 16.0),
        imagePadding: EdgeInsets.only(top: 40),
        //footerPadding:height>=700?EdgeInsets.only(left: 100,right: 100):EdgeInsets.only(left: 50,right: 50)
      ),
      footer: Align(
        alignment: Alignment.center, // or .bottomCenter
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
          child: SizedBox(
            width: width! >= 700 ? 600 : width! * 0.8,
            child: ElevatedButton(
              onPressed: () => introKey.currentState?.next(),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                minimumSize: const Size(200, 50),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8.0),
                ),
              ),
              child: const Text(
                "Next",
                style: TextStyle(fontSize: 16),
              ),
            ),
          ),
        ),
      ),
    );
  }

  PageViewModel _detailsPage() {
    return PageViewModel(
      title: "Personal Information",

      //  body: "Please provide your details to continue",
      bodyWidget: Container(
        width: width! >= 1200 ? 800 : (width! >= 700 ? 700 : width! * 0.9),
        decoration: BoxDecoration(
            border: Border.all(width: 2)
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 20),

              // Row 1: Name and Phone
              Row(
                children: [
                  // Name Field
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Name",
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.grey[700],
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Customtextfield(
                            label: "Enter name",
                            controller: _nameController,
                            keyboardType: TextInputType.text),
                      ],
                    ),
                  ),
                  const SizedBox(width: 20),
                  // Phone Field
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Phone",
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.grey[700],
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Customtextfield(
                            label: "Enter Phone",
                            controller: _phoneController,
                            keyboardType: TextInputType.phone),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              // Row 2: Date of Birth and Country
              Row(
                children: [
                  // Date of Birth Field
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Date of Birth",
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.grey[700],
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 5),
                        TextField(
                          controller: _dateOfBirthController,
                          readOnly: true,
                          onTap: () async {
                            DateTime? pickedDate = await showDatePicker(
                              context: context,
                              initialDate: DateTime(2000),
                              firstDate: DateTime(1900),
                              lastDate: DateTime.now(),
                            );
                            if (pickedDate != null) {
                              _dateOfBirthController.text =
                              "${pickedDate.day}/${pickedDate.month}/${pickedDate.year}";
                            }
                          },
                          decoration: InputDecoration(
                            hintText: "Select your date of birth",
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: BorderSide(color: Colors.grey[400]!),
                            ),
                            filled: true,
                            fillColor: Colors.grey[100],
                            contentPadding:
                            const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                            suffixIcon: const Icon(Icons.calendar_today, size: 20),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 20),
                  // Country Field
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Country",
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.grey[700],
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 5),
                        DropdownButtonFormField<String>(
                          decoration: InputDecoration(
                            hintText: "Select your country",
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: BorderSide(color: Colors.grey[400]!),
                            ),
                            filled: true,
                            fillColor: Colors.grey[100],
                            contentPadding:
                            const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                          ),
                          value: _selectedCountry,
                          items: _countries.map((country) {
                            return DropdownMenuItem<String>(
                              value: country,
                              child: Text(country),
                            );
                          }).toList(),
                          onChanged: (value) {
                            setState(() {
                              _selectedCountry = value;
                              _selectedCity = null;
                            });
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              // Row 3: City and Gender
              Row(
                children: [
                  // City Field
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "City",
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.grey[700],
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 5),
                        DropdownButtonFormField<String>(
                          decoration: InputDecoration(
                            hintText: "Select your city",
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: BorderSide(color: Colors.grey[400]!),
                            ),
                            filled: true,
                            fillColor: Colors.grey[100],
                            contentPadding:
                            const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                          ),
                          value: _selectedCity,
                          items: (_selectedCountry != null
                              ? _countryCityMap[_selectedCountry] ?? []
                              : [])
                              .map((city) => DropdownMenuItem<String>(
                            value: city,
                            child: Text(city),
                          ))
                              .toList(),
                          onChanged: (value) {
                            setState(() {
                              _selectedCity = value;
                            });
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 20),
                  // Gender Field
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Gender",
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.grey[700],
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 5),
                        DropdownButtonFormField<String>(
                          decoration: InputDecoration(
                            hintText: "Select your gender",
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: BorderSide(color: Colors.grey[400]!),
                            ),
                            filled: true,
                            fillColor: Colors.grey[100],
                            contentPadding:
                            const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                          ),
                          value: _selectedGender,
                          items: _genderOptions.map((gender) {
                            return DropdownMenuItem<String>(
                              value: gender,
                              child: Text(gender),
                            );
                          }).toList(),
                          onChanged: (value) {
                            setState(() {
                              _selectedGender = value;
                            });
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 30),
              SizedBox(
                child: Custombutton(
                  label: "Confirm Details",
                  radius: 10,
                  onPressed: () {
                    if (_dateOfBirthController.text.isEmpty ||
                        _selectedGender == null ||
                        _phoneController.text.isEmpty ||
                        _nameController.text.isEmpty ||
                        _selectedCountry == null ||
                        _selectedCity == null) {
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                        content: Text("Please fill all the Fields"),
                        backgroundColor: Colors.red,
                      ));
                      return;
                    }
                    introKey.currentState?.next();
                  },
                ),
              ),
            ],
          ),
        ),
      ),
      decoration: PageDecoration(
        footerFlex: 0,
        titleTextStyle: TextStyle(
          fontSize: 28.0,
          fontWeight: FontWeight.bold,
          color: Theme.of(context).primaryColor,
        ),
        bodyTextStyle: TextStyle(
          fontSize: 16.0,
          color: Colors.grey[600],
        ),
        imagePadding: const EdgeInsets.only(top: 40),
        contentMargin: const EdgeInsets.symmetric(horizontal: 16),
        titlePadding: const EdgeInsets.only(left: 20, right: 20, top: 70),
        bodyPadding: const EdgeInsets.only(bottom: 24),
        pageColor: Colors.white,
      ),
    );
  }

  PageViewModel _affiliatesDetails() {
    return PageViewModel(
      title: "Best Affiliates partner in Pakistan",
      decoration: PageDecoration(
        titleTextStyle: TextStyle(fontSize: 28.0, fontWeight: FontWeight.bold),
        bodyTextStyle: TextStyle(fontSize: 16.0),
        footerPadding: EdgeInsets.only(bottom: 80),
        imagePadding: EdgeInsets.only(top: 40),
        footerFlex: 0,
        contentMargin: EdgeInsets.symmetric(horizontal: 16),
        bodyAlignment: Alignment.center,
        // This is key for vertical centering
        //bodyFlex: 0, // Gives more space to the body
        titlePadding: EdgeInsets.only(bottom: 20), // Better title spacing
      ),
      bodyWidget: Container(
        width: width!>=700?500:width!*0.8,
        decoration: BoxDecoration(
            border: Border.all(width: 2)
        ),
        padding: EdgeInsets.symmetric(horizontal: 20,vertical: 20),
        child: Column(
          //        mainAxisSize: MainAxisSize.min, // Important for centering
          children: [
            SizedBox(height: 15),
            Text("Free access to many tools"),
            SizedBox(height: 40),
            Custombutton(
                label: "Lets get started",
                radius: 10,
                onPressed: () async {
                  if(user!=null){
                    UserModel newUser = UserModel(
                        name: _nameController.text.toString(),
                        email: user!.email,
                        // password: "pp",
                        phone: _phoneController.text.toString(),
                        dateOfBirth: _dateOfBirthController.text.toString(),
                        gender: _selectedGender.toString(), // Changed from _genderController.text.toString()
                       // brandName: _brandNameController.text.toString(),
                        //brandCode: _brandCodeController.text.toString(),
                        city: _selectedCity.toString(),
                        country:_selectedCountry.toString()

                    );
                    await Dartservercotrollers().storeUserData(user!.uid, newUser);
                    await Firestoredb().createUserData(newUser);
                    Get.offAll(Desktophome());
                  }

                }),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    height = MediaQuery.of(context).size.height;
    width = MediaQuery.of(context).size.width;
    user = _auth.currentUser;
    return Scaffold(
      body: IntroductionScreen(
        key: introKey,
        pages: [
          _welcomePage(),
          _detailsPage(),
          _affiliatesDetails(),
        ],
        onDone: () {
          // Navigate or save data
          showDialog(
            context: context,
            builder: (_) => AlertDialog(
              title: const Text("Your Info"),
              content: Text(
                "DOB: ${_dateOfBirthController.text}\n"
                    "Gender: $_selectedGender\n" // Changed from _genderController.text
                    "Country: $_selectedCountry\n"
                    "City: $_selectedCity",
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text("OK"),
                )
              ],
            ),
          );
        },
        showSkipButton: false,
        showNextButton: false,
        showDoneButton: false,
        //showBackButton: true,
        next: const Icon(Icons.arrow_forward),
        back: const Icon(Icons.arrow_back),
        done: const Text("Done", style: TextStyle(fontWeight: FontWeight.w600)),
        dotsDecorator: DotsDecorator(
          size: const Size(10.0, 10.0),
          color: Colors.black,
          activeColor: Colors.grey,
          activeSize: const Size(40.0, 10.0),
          activeShape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(25.0),
          ),
        ),

        dotsContainerDecorator: ShapeDecoration(
          color: Colors.transparent,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(10.0)),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _dateOfBirthController.dispose();
    _genderController.dispose();
    _nameController.dispose();
    _phoneController.dispose();
    _brandNameController.dispose();
    _brandCodeController.dispose();
    super.dispose();
  }
}
