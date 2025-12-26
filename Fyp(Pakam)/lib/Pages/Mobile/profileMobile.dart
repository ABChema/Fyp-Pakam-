import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../Services/DartService/dartServerCotrollers.dart';
import '../../components/CustomDrawerMobile.dart';
import '../../components/mobileAppBarWidget.dart';
import '../../components/mobileAppbarIntroWidget.dart';

// 1. Converted to a StatefulWidget to handle state changes
class profileMobile extends StatefulWidget {
  profileMobile({super.key});

  @override
  State<profileMobile> createState() => _profileMobileState();
}

class _profileMobileState extends State<profileMobile> {
  final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();

  // 2. Copied all state variables from WebProfile
  String? name;
  String? email;
  String? phone;
  String? dateofbirth;
  String? gender;
  String? country;
  String? city;
  var res;

  // 3. Copied all helper data and options from WebProfile
  final List<String> _countries = [
    "Pakistan",
    "United States",
    "United Kingdom",
    "India"
  ];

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

  // 4. Added initState and the data fetching logic
  @override
  void initState() {
    super.initState();
    getUserData();
  }

  String getValueOrDefault(dynamic value, String defaultValue) {
    if (value == null || value.toString().trim().isEmpty) {
      return defaultValue;
    }
    return value.toString();
  }

  void getUserData() async {
    if (!mounted) return;
    res = await Dartservercotrollers()
        .getUserData(FirebaseAuth.instance.currentUser!.uid);
    if (mounted) {
      if (res != null) {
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

  // 5. Copied the entire edit dialog logic from WebProfile
  void _showEditDialog() {
    final TextEditingController nameController = TextEditingController(text: name);
    final TextEditingController phoneController = TextEditingController(text: phone);
    final TextEditingController dobController = TextEditingController(text: dateofbirth);
    final TextEditingController emailController = TextEditingController(text: email);

    String selectedGender = gender ?? "Male";
    String selectedCountry = country ?? "Pakistan";
    String selectedCity = city ?? "Lahore";

    if (!_countries.contains(selectedCountry)) {
      selectedCountry = "Pakistan";
    }
    List<String> availableCities = _countryCityMap[selectedCountry] ?? ["Lahore"];
    if (!availableCities.contains(selectedCity)) {
      selectedCity = availableCities.first;
    }

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return AlertDialog(
              title: Text("Edit Profile", style: TextStyle(fontWeight: FontWeight.bold)),
              content: Container(
                // Removed fixed width for better mobile responsiveness
                width: double.maxFinite,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextField(
                        controller: nameController,
                        decoration: InputDecoration(labelText: "Name", border: OutlineInputBorder(), prefixIcon: Icon(Icons.person)),
                      ),
                      SizedBox(height: 16),
                      TextField(
                        enabled: false,
                        controller: emailController,
                        decoration: InputDecoration(labelText: "Email", hintText: email, border: OutlineInputBorder(), prefixIcon: Icon(Icons.email), filled: true, fillColor: Colors.grey[200]),
                      ),
                      SizedBox(height: 16),
                      TextField(
                        controller: phoneController,
                        decoration: InputDecoration(labelText: "Phone", border: OutlineInputBorder(), prefixIcon: Icon(Icons.phone)),
                      ),
                      SizedBox(height: 16),
                      TextField(
                        controller: dobController,
                        decoration: InputDecoration(labelText: "Date of Birth", border: OutlineInputBorder(), prefixIcon: Icon(Icons.calendar_today), hintText: "YYYY-MM-DD"),
                        readOnly: true,
                        onTap: () async {
                          DateTime? pickedDate = await showDatePicker(context: context, initialDate: DateTime.tryParse(dobController.text) ?? DateTime.now(), firstDate: DateTime(1900), lastDate: DateTime.now());
                          if (pickedDate != null) {
                            dobController.text = "${pickedDate.year}-${pickedDate.month.toString().padLeft(2, '0')}-${pickedDate.day.toString().padLeft(2, '0')}";
                          }
                        },
                      ),
                      SizedBox(height: 16),
                      DropdownButtonFormField<String>(
                        value: selectedGender,
                        decoration: InputDecoration(labelText: "Gender", border: OutlineInputBorder(), prefixIcon: Icon(Icons.person_outline)),
                        items: _genderOptions.map((String value) => DropdownMenuItem<String>(value: value, child: Text(value))).toList(),
                        onChanged: (String? newValue) {
                          setStateDialog(() { selectedGender = newValue!; });
                        },
                      ),
                      SizedBox(height: 16),
                      DropdownButtonFormField<String>(
                        value: selectedCountry,
                        decoration: InputDecoration(labelText: "Country", border: OutlineInputBorder(), prefixIcon: Icon(Icons.flag)),
                        items: _countries.map((country) => DropdownMenuItem<String>(value: country, child: Text(country))).toList(),
                        onChanged: (String? newValue) {
                          setStateDialog(() {
                            selectedCountry = newValue!;
                            List<String> cities = _countryCityMap[selectedCountry] ?? [""];
                            selectedCity = cities.isNotEmpty ? cities.first : "";
                          });
                        },
                      ),
                      SizedBox(height: 16),
                      DropdownButtonFormField<String>(
                        value: selectedCity,
                        decoration: InputDecoration(labelText: "City", border: OutlineInputBorder(), prefixIcon: Icon(Icons.location_city)),
                        items: (_countryCityMap[selectedCountry] ?? []).map((String city) => DropdownMenuItem<String>(value: city, child: Text(city))).toList(),
                        onChanged: (String? newValue) {
                          setStateDialog(() { selectedCity = newValue!; });
                        },
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () { Navigator.of(context).pop(); },
                  child: Text("Cancel"),
                ),
                ElevatedButton(
                  onPressed: () async {
                    if (nameController.text.trim().isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Name is required")));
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
                    showDialog(context: context, barrierDismissible: false, builder: (BuildContext context) => Center(child: CircularProgressIndicator()));
                    try {
                      bool success = await Dartservercotrollers().updateUserData(FirebaseAuth.instance.currentUser!.uid, updateData);
                      Navigator.of(context, rootNavigator: true).pop();
                      if (success) {
                        Navigator.of(context).pop();
                        getUserData(); // Refetch data to update UI
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Profile updated successfully!"), backgroundColor: Colors.green));
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Failed to update profile. Please try again."), backgroundColor: Colors.red));
                      }
                    } catch (e) {
                      Navigator.of(context, rootNavigator: true).pop();
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("An error occurred: $e"), backgroundColor: Colors.red));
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
    // 6. Set the DefaultTabController length to 2
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        key: scaffoldKey,
        drawer: customDrawerMobile(),
        body: SingleChildScrollView(
          child: Container(
            margin: EdgeInsets.symmetric(horizontal: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Mobileappbarwidget(),
                SizedBox(height: 5),
                Mobileappbarintrowidget(scaffoldKey: scaffoldKey),

                // User Info Card - Now powered by state variables
                ListTile(
                  onTap: _showEditDialog, // Made the entire card tappable to edit
                  tileColor: Color(0xFFF5F5F5),
                  contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                    side: BorderSide(width: 1),
                  ),
                  title: Text(name ?? 'Loading...', style: TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text(
                    email ?? 'Loading...',
                    style: TextStyle(fontSize: 15),
                    overflow: TextOverflow.ellipsis,
                    softWrap: false,
                    //softWrap: false,
                  ),
                  leading: CircleAvatar(
                    radius: 30,
                    backgroundColor: Colors.transparent,
                    child: Image.asset("assets/images/profileImage.png"),
                  ),
                  trailing: Icon(Icons.edit, size: 24),
                ),

                SizedBox(height: 10),

                // Tab Bar - Now has 2 tabs
                TabBar(
                  indicatorColor: Colors.black,
                  labelColor: Colors.black,
                  unselectedLabelColor: Colors.grey,
                  tabs: [
                    Tab(text: "About"),
                    Tab(text: "Bio Data"),
                  ],
                ),

                // Tab Content - Now powered by state variables
                SizedBox(
                  height: 400, // Kept your original height
                  child: TabBarView(
                    children: [
                      // ABOUT TAB
                      Container(
                        padding: EdgeInsets.all(12),
                        margin: EdgeInsets.only(top: 8),
                        decoration: BoxDecoration(
                          color: Color(0xFFF5F5F5),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.grey.shade400),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Contact Information',
                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                            ),
                            SizedBox(height: 20),
                            _personalDetailRow(Icons.email_outlined, email ?? "Not Provided", 'Email', context),
                            _personalDetailRow(Icons.phone, phone ?? "Not Provided", 'Phone', context),
                          ],
                        ),
                      ),

                      // BIO DATA TAB
                      Container(
                        padding: EdgeInsets.all(12),
                        margin: EdgeInsets.only(top: 8),
                        decoration: BoxDecoration(
                          color: Color(0xFFF5F5F5),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.grey.shade400),
                        ),
                        child: SingleChildScrollView(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Personal Detail',
                                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                              SizedBox(height: 20),
                              _personalDetailRow(Icons.calendar_today_outlined, dateofbirth ?? "Not Provided", 'Date of Birth', context),
                              _personalDetailRow(Icons.male, gender ?? 'Not Provided', 'Gender', context),
                              _personalDetailRow(Icons.flag, country ?? "Not Provided", 'Country', context),
                              _personalDetailRow(Icons.location_city, city ?? 'Not Provided', 'City', context),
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
    );
  }
}

// 7. Replaced old helper widget with the consistent one from WebProfile for better layout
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
              SizedBox(height: 2),
              Text(
                subtitle,
                style: TextStyle(
                  color: Colors.grey.shade700,
                  fontSize: 14,
                ),
              ),
              SizedBox(height: 4),
              Divider(
                thickness: 1.5,
                color: Colors.black,
              ),
            ],
          ),
        ),
      ],
    ),
  );
}