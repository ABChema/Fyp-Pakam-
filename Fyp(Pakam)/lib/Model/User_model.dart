class UserModel {
  String name;
  String? email;
  String? password;
  String phone;
  String dateOfBirth;
  String gender;
  String? brandName;
  String?brandCode;
  String country;
  String city;

  UserModel({
    required this.name,
     this.email,
     this.password,
    required this.phone,
    required this.dateOfBirth,
    required this.gender,
     this.brandName,
     this.brandCode,
    required this.country,
    required this.city
  });

  // Convert a UserModel object to a Map (for Firebase or JSON)
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'email': email,
      'password': password,
      'phone': phone,
      'dateOfBirth': dateOfBirth,
      'gender': gender,
      'brandName': brandName,
      'brandCode': brandCode,
      'country':country,
      'city':city
    };
  }

  // Create a UserModel from a Map (from Firebase or JSON)
  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      phone: map['phone'] ?? '',
      dateOfBirth: map['dateOfBirth'] ?? '',
      gender: map['gender'] ?? '',
      brandName: map['brandName'] ?? '',
      brandCode: map['brandCode'] ?? '',
      city: map['city']?? '',
      country: map['country']?? '',
    );
  }
}
