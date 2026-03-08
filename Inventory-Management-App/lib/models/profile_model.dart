class UserProfile {
  final int id;
  final String? employeeType;
  final String? firstName;
  final String? lastName;
  final String? email;
  final String? mobileNumber;
  final String? profilePhoto;
  final String? employeeId;

  UserProfile({
    required this.id,
    this.employeeType,
    this.firstName,
    this.lastName,
    this.email,
    this.mobileNumber,
    this.profilePhoto,
    this.employeeId,
  });

  factory UserProfile.fromJson(Map<String?, dynamic> json) {
    return UserProfile(
      id: json['id'] != null
          ? (json['id'] is int ? json['id'] : int.parse(json['id']))
          : 0,
      employeeType: json['employee_type'] ?? 'N/A',
      firstName: json['first_name'] ?? 'N/A',
      lastName: json['last_name'] ?? 'N/A',
      email: json['email'] ?? "N/A",
      mobileNumber: json['mobile_number'] ?? 'N/A',
      profilePhoto: json['profile_photo'] ?? 'http://localhost:8000/media/profile_photos/default.png',
      employeeId: json['employee_id'] ?? 'N/A',
    );
  }
}
