class User {
  final String id;
  final String firstName;
  final String lastName;
  final String email;
  final String role;

  final String? profilePicture;
  final String? country;
  final String? region;
  final String? address;
  final String? sscResult;
  final String? hscResult;
  final String? goal;

  User({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.role,
    this.profilePicture,
    this.country,
    this.region,
    this.address,
    this.sscResult,
    this.hscResult,
    this.goal,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: (json["_id"] ?? json["id"] ?? "").toString(),
      firstName: json["firstName"] ?? "",
      lastName: json["lastName"] ?? "",
      email: json["email"] ?? "",
      role: json["role"] ?? "user",
      profilePicture: json["profilePicture"],
      country: json["country"],
      region: json["region"],
      address: json["address"],
      sscResult: json["sscResult"],
      hscResult: json["hscResult"],
      goal: json["goal"],
    );
  }

  Map<String, dynamic> toJson() => {
    "_id": id,
    "firstName": firstName,
    "lastName": lastName,
    "email": email,
    "role": role,
    "profilePicture": profilePicture,
    "country": country,
    "region": region,
    "address": address,
    "sscResult": sscResult,
    "hscResult": hscResult,
    "goal": goal,
  };

  String get fullName => ('$firstName $lastName').trim();
}
