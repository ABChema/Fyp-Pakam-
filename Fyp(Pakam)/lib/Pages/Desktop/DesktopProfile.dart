import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../Services/DartService/dartServerCotrollers.dart';
import '../../components/DekstopSidebar.dart';
import '../../components/DesktopAppBarIntroWidget.dart';
import '../../components/DesktopAppbarWidget.dart';
class Desktopprofile extends StatefulWidget {
  const Desktopprofile({super.key});

  @override
  State<Desktopprofile> createState() => _DesktopprofileState();
}


class _DesktopprofileState extends State<Desktopprofile> {
  // Initialize as null instead of empty strings
  String? name;
  String? email;
  String? phone;
  String? dateofbirth;
  String? gender;
  String? country;
  String? city;
  var res;

  // Country and city options
  final List<String> _countries = [
    "Pakistan",
    "United States",
    "United Kingdom",
    "India"
  ];

  // Add gender options
  final List<String> _genderOptions = ["Male", "Female"];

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

  @override
  void initState() {
    super.initState();
    getUserData();
  }

  // Helper function to handle null and empty values
  String getValueOrDefault(dynamic value, String defaultValue) {
    if (value == null || value.toString().trim().isEmpty) {
      return defaultValue;
    }
    return value.toString();
  }

  void getUserData() async {
    // Show a loading indicator while fetching
    // Optional, but good UX
    if (mounted) {
      setState(() {
        // You could set a loading flag here if you want
      });
    }

    res = await Dartservercotrollers()
        .getUserData(FirebaseAuth.instance.currentUser!.uid);
    if (mounted) {
      if (res != null) {
        print("data is fetched: $res");

        // Use the helper function to set values with defaults
        setState(() {
          name = getValueOrDefault(res["name"], "M. Abu Bakar Ghumman");
          email = getValueOrDefault(res["email"], "ghummanabubakar7@gmail.com");
          phone = getValueOrDefault(res["phone"], "Not Provided");
          dateofbirth = getValueOrDefault(res["dateOfBirth"], "2004-05-08");
          gender = getValueOrDefault(res["gender"], "Male");
          country = getValueOrDefault(res["country"], "Pakistan");
          city = getValueOrDefault(res["city"], "Lahore");
        });
      } else {
        // Set default values if no data is fetched
        setState(() {
          name = "M. Abu Bakar Ghumman";
          email = "ghummanabubakar7@gmail.com";
          phone = "Not Provided";
          dateofbirth = "2004-05-08";
          gender = "Male";
          country = "Pakistan";
          city = "Lahore";
        });
      }
    }
  }

  // Function to show edit dialog
  void _showEditDialog() {
    // Controllers for text fields
    final TextEditingController nameController =
    TextEditingController(text: name);
    final TextEditingController phoneController =
    TextEditingController(text: phone);
    final TextEditingController dobController =
    TextEditingController(text: dateofbirth);
    final TextEditingController emailController =
    TextEditingController(text: email);

    String selectedGender = gender ?? "Male";
    String selectedCountry = country ?? "Pakistan";
    String selectedCity = city ?? "Lahore";

    // Ensure selected country exists in the list
    if (!_countries.contains(selectedCountry)) {
      selectedCountry = "Pakistan";
    }

    // Ensure selected city exists for the selected country
    List<String> availableCities =
        _countryCityMap[selectedCountry] ?? ["Lahore"];
    if (!availableCities.contains(selectedCity)) {
      selectedCity = availableCities.first;
    }

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return AlertDialog(
              title: Text(
                "Edit Profile",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              content: Container(
                width: MediaQuery.of(context).size.width * 0.4,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Name Field
                      TextField(
                        controller: nameController,
                        decoration: InputDecoration(
                          labelText: "Name",
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.person),
                        ),
                      ),
                      SizedBox(height: 16),

                      // Email Field (Read-only)
                      TextField(
                        enabled: false,
                        controller: emailController,
                        decoration: InputDecoration(
                          labelText: "Email",
                          hintText: email,
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.email),
                          filled: true,
                          fillColor: Colors.grey[200],
                        ),
                      ),
                      SizedBox(height: 16),

                      // Phone Field
                      TextField(
                        controller: phoneController,
                        decoration: InputDecoration(
                          labelText: "Phone",
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.phone),
                        ),
                      ),
                      SizedBox(height: 16),

                      // Date of Birth Field
                      TextField(
                        controller: dobController,
                        decoration: InputDecoration(
                          labelText: "Date of Birth",
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.calendar_today),
                          hintText: "YYYY-MM-DD",
                        ),
                        readOnly: true, // Make it read-only to prevent typing
                        onTap: () async {
                          DateTime? pickedDate = await showDatePicker(
                            context: context,
                            initialDate: DateTime.tryParse(dobController.text) ?? DateTime.now(),
                            firstDate: DateTime(1900),
                            lastDate: DateTime.now(),
                          );
                          if (pickedDate != null) {
                            dobController.text =
                            "${pickedDate.year}-${pickedDate.month.toString().padLeft(2, '0')}-${pickedDate.day.toString().padLeft(2, '0')}";
                          }
                        },
                      ),
                      SizedBox(height: 16),

                      // Gender Dropdown
                      DropdownButtonFormField<String>(
                        value: selectedGender,
                        decoration: InputDecoration(
                          labelText: "Gender",
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.person_outline),
                        ),
                        items: _genderOptions.map((String value) {
                          return DropdownMenuItem<String>(
                            value: value,
                            child: Text(value),
                          );
                        }).toList(),
                        onChanged: (String? newValue) {
                          setStateDialog(() {
                            selectedGender = newValue!;
                          });
                        },
                      ),
                      SizedBox(height: 16),

                      // Country Dropdown
                      DropdownButtonFormField<String>(
                        value: selectedCountry,
                        decoration: InputDecoration(
                          labelText: "Country",
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.flag),
                        ),
                        items: _countries.map((country) {
                          return DropdownMenuItem<String>(
                            value: country,
                            child: Text(country),
                          );
                        }).toList(),
                        onChanged: (String? newValue) {
                          setStateDialog(() {
                            selectedCountry = newValue!;
                            List<String> cities =
                                _countryCityMap[selectedCountry] ?? [""];
                            selectedCity =
                            cities.isNotEmpty ? cities.first : "";
                          });
                        },
                      ),
                      SizedBox(height: 16),

                      // City Dropdown
                      DropdownButtonFormField<String>(
                        value: selectedCity,
                        decoration: InputDecoration(
                          labelText: "City",
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.location_city),
                        ),
                        items: (_countryCityMap[selectedCountry] ?? [])
                            .map((String city) {
                          return DropdownMenuItem<String>(
                            value: city,
                            child: Text(city),
                          );
                        }).toList(),
                        onChanged: (String? newValue) {
                          setStateDialog(() {
                            selectedCity = newValue!;
                          });
                        },
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                  child: Text("Cancel"),
                ),
                ElevatedButton(
                  onPressed: () async {
                    if (nameController.text.trim().isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text("Name is required")),
                      );
                      return;
                    }

                    Map<String, dynamic> updateData = {
                      "name": nameController.text.trim(),
                      "phone": phoneController.text.trim(),
                      "dateOfBirth": dobController.text.trim(),
                      "gender": selectedGender,
                      "country": selectedCountry,
                      "city": selectedCity,
                    };

                    showDialog(
                      context: context,
                      barrierDismissible: false,
                      builder: (BuildContext context) {
                        return Center(child: CircularProgressIndicator());
                      },
                    );

                    try {
                      bool success = await Dartservercotrollers().updateUserData(
                        FirebaseAuth.instance.currentUser!.uid,
                        updateData,
                      );

                      // Close loading dialog
                      Navigator.of(context, rootNavigator: true).pop();

                      if (success) {
                        // Close the edit dialog
                        Navigator.of(context).pop();

                        // Refetch data to update the main page
                        getUserData();

                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text("Profile updated successfully!"),
                            backgroundColor: Colors.green,
                          ),
                        );
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                                "Failed to update profile. Please try again."),
                            backgroundColor: Colors.red,
                          ),
                        );
                      }
                    } catch (e) {
                      Navigator.of(context, rootNavigator: true).pop();
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text("An error occurred: $e"),
                          backgroundColor: Colors.red,
                        ),
                      );
                    }
                  },
                  child: Text("Update"),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2, // CORRECTED: Set length to 2
      child: Scaffold(
        body: Container(
          margin: EdgeInsets.symmetric(horizontal: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              DesktopandWebappbarwidget(),
              SizedBox(height: 20),
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 2,
                      child: Container(
                        height: MediaQuery.of(context).size.height * 0.85,
                        padding: EdgeInsets.only(left: 5, right: 5, top: 10),
                        margin: EdgeInsets.only(bottom: 10),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(width: 1),
                        ),
                        child: SingleChildScrollView(
                          child: Desktopsidebar(),
                        ),
                      ),
                    ),
                    SizedBox(width: 20),
                    Expanded(
                      flex: 8,
                      child: Container(
                        height: MediaQuery.of(context).size.height * 0.85,
                        margin: EdgeInsets.only(bottom: 5),
                        padding: EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(width: 1),
                        ),
                        child: SingleChildScrollView(
                          scrollDirection: Axis.vertical,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.start,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              DesktopandWebappbarintrowidget(),
                              SizedBox(height: 20),
                              Container(
                                padding: EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 20),
                                decoration: BoxDecoration(
                                  color: Color(0xFFF5F5F5),
                                  borderRadius:
                                  BorderRadiusDirectional.circular(10),
                                  border: Border.all(width: 1),
                                ),
                                child: Row(
                                  children: [
                                    CircleAvatar(
                                      radius: 30,
                                      backgroundColor: Colors.transparent,
                                      child: Image.asset(
                                        "assets/images/profileImage.png",
                                        height: 158,
                                        width: 158,
                                      ),
                                    ),
                                    SizedBox(width: 10),
                                    Column(
                                      crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          name ?? "Loading...",
                                          style: TextStyle(
                                            fontSize: 18,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        Text(
                                          email ?? "Loading...",
                                          style: TextStyle(fontSize: 15),
                                        ),
                                      ],
                                    ),
                                    Spacer(),
                                    IconButton(
                                      onPressed: _showEditDialog,
                                      icon: Icon(Icons.edit, size: 40),
                                    )
                                  ],
                                ),
                              ),
                              SizedBox(height: 10),
                              TabBar(
                                indicatorColor: Colors.black,
                                labelColor: Colors.black,
                                unselectedLabelColor: Colors.grey,
                                tabs: [
                                  Tab(text: "About"),
                                  Tab(text: "Bio Data"),
                                ],
                              ),
                              Container(
                                margin: EdgeInsets.only(bottom: 10),
                                height:
                                MediaQuery.of(context).size.height * 0.5,
                                child: TabBarView(
                                  children: [
                                    // ABOUT TAB
                                    Container(
                                      margin: EdgeInsets.only(top: 12),
                                      padding: EdgeInsets.all(12),
                                      decoration: BoxDecoration(
                                        color: Color(0xFFF5F5F5),
                                        borderRadius:
                                        BorderRadius.circular(12),
                                        border: Border.all(
                                            color: Colors.grey.shade400),
                                      ),
                                      child: Column(
                                        crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'Contact Information',
                                            style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 18,
                                            ),
                                          ),
                                          SizedBox(height: 20),
                                          _personalDetailRow(
                                            Icons.email_outlined,
                                            email ?? "Not Provided",
                                            'Email',
                                            context,
                                          ),
                                          _personalDetailRow(
                                            Icons.phone,
                                            phone ?? "Not Provided",
                                            'Phone',
                                            context,
                                          ),
                                        ],
                                      ),
                                    ),

                                    // BIO DATA TAB
                                    Container(
                                      margin: EdgeInsets.only(top: 12),
                                      padding: EdgeInsets.all(12),
                                      decoration: BoxDecoration(
                                        color: Color(0xFFF5F5F5),
                                        borderRadius:
                                        BorderRadius.circular(12),
                                        border: Border.all(
                                            color: Colors.grey.shade400),
                                      ),
                                      child: SingleChildScrollView(
                                        child: Column(
                                          crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              'Personal Detail',
                                              style: TextStyle(
                                                fontWeight: FontWeight.bold,
                                                fontSize: 18,
                                              ),
                                            ),
                                            SizedBox(height: 20),
                                            _personalDetailRow(
                                              Icons.calendar_today_outlined,
                                              dateofbirth ?? "Not Provided",
                                              'Date of Birth',
                                              context,
                                            ),
                                            _personalDetailRow(
                                              Icons.male,
                                              gender ?? 'Not Provided',
                                              'Gender',
                                              context,
                                            ),
                                            _personalDetailRow(
                                              Icons.flag,
                                              country ?? "Not Provided",
                                              'Country',
                                              context,
                                            ),
                                            _personalDetailRow(
                                              Icons.location_city,
                                              city ?? 'Not Provided',
                                              'City',
                                              context,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Helper widget for personal detail rows
Widget _personalDetailRow(IconData icon, String subtitle, String title, BuildContext context) {
  return Padding(
    padding: const EdgeInsets.only(bottom: 12.0),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 30),
        SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                subtitle,
                style: TextStyle(
                  color: Colors.grey.shade600,
                  fontSize: 14,
                ),
              ),
              SizedBox(height: 4),
              Divider(
                thickness: 2,
                color: Colors.black,
                endIndent: MediaQuery.of(context).size.width * 0.3,
              ),
            ],
          ),
        ),
      ],
    ),
  );
}