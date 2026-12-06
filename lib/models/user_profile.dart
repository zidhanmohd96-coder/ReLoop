class UserProfile {
  final String uid;
  final String fullName;
  final String phone;
  final String email;
  final String dob;
  final String gender;
  final String upiId;
  final DateTime memberSince;
  final bool pushNotifications;
  final bool smsNotifications;
  final bool emailNotifications;
  final bool pickupAlerts;
  final bool rewardAlerts;
  final bool promoAlerts;

  const UserProfile({
    required this.uid,
    required this.fullName,
    this.phone = '',
    this.email = '',
    this.dob = '',
    this.gender = 'Male',
    this.upiId = '',
    required this.memberSince,
    this.pushNotifications = true,
    this.smsNotifications = true,
    this.emailNotifications = false,
    this.pickupAlerts = true,
    this.rewardAlerts = true,
    this.promoAlerts = false,
  });

  UserProfile copyWith({
    String? uid,
    String? fullName,
    String? phone,
    String? email,
    String? dob,
    String? gender,
    String? upiId,
    DateTime? memberSince,
    bool? pushNotifications,
    bool? smsNotifications,
    bool? emailNotifications,
    bool? pickupAlerts,
    bool? rewardAlerts,
    bool? promoAlerts,
  }) {
    return UserProfile(
      uid: uid ?? this.uid,
      fullName: fullName ?? this.fullName,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      dob: dob ?? this.dob,
      gender: gender ?? this.gender,
      upiId: upiId ?? this.upiId,
      memberSince: memberSince ?? this.memberSince,
      pushNotifications: pushNotifications ?? this.pushNotifications,
      smsNotifications: smsNotifications ?? this.smsNotifications,
      emailNotifications: emailNotifications ?? this.emailNotifications,
      pickupAlerts: pickupAlerts ?? this.pickupAlerts,
      rewardAlerts: rewardAlerts ?? this.rewardAlerts,
      promoAlerts: promoAlerts ?? this.promoAlerts,
    );
  }

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      uid: json['uid'] as String? ?? 'guest',
      fullName: json['fullName'] as String? ?? 'Guest User',
      phone: json['phone'] as String? ?? '',
      email: json['email'] as String? ?? '',
      dob: json['dob'] as String? ?? '',
      gender: json['gender'] as String? ?? 'Male',
      upiId: json['upiId'] as String? ?? '',
      memberSince: json['memberSince'] != null
          ? DateTime.parse(json['memberSince'] as String)
          : DateTime(2026, 1, 1),
      pushNotifications: json['pushNotifications'] as bool? ?? true,
      smsNotifications: json['smsNotifications'] as bool? ?? true,
      emailNotifications: json['emailNotifications'] as bool? ?? false,
      pickupAlerts: json['pickupAlerts'] as bool? ?? true,
      rewardAlerts: json['rewardAlerts'] as bool? ?? true,
      promoAlerts: json['promoAlerts'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'uid': uid,
      'fullName': fullName,
      'phone': phone,
      'email': email,
      'dob': dob,
      'gender': gender,
      'upiId': upiId,
      'memberSince': memberSince.toIso8601String(),
      'pushNotifications': pushNotifications,
      'smsNotifications': smsNotifications,
      'emailNotifications': emailNotifications,
      'pickupAlerts': pickupAlerts,
      'rewardAlerts': rewardAlerts,
      'promoAlerts': promoAlerts,
    };
  }
}
