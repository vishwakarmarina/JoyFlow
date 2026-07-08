class Profile {
  Profile({
    required this.name,
    required this.email,
  });

  String name;
  String email;

  Map<String, dynamic> toJson() => {
        'name': name,
        'email': email,
      };

  factory Profile.fromJson(Map<String, dynamic> json) {
    return Profile(
      name: json['name'] as String,
      email: json['email'] as String,
    );
  }

  factory Profile.defaultProfile() {
    return Profile(name: 'Aarav Mehta', email: 'aarav.mehta@example.com');
  }
}