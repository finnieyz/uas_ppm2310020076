class Guest {
  final int? id;
  final String guestName;
  final String nik;
  final String phoneNumber;
  final String? email;


  Guest({
    this.id,
    required this.guestName,
    required this.nik,
    required this.phoneNumber,
    this.email,
  });

  factory Guest.fromJson(Map<String, dynamic> json) {
    try {
      return Guest(
        id: json['id'] as int?,
        guestName: (json['name'] ?? json['guest_name'] ?? '').toString(),
        nik: (json['identity_number'] ?? json['NIK'] ?? json['nik'] ?? '').toString(),
        phoneNumber: (json['phone'] ?? json['phone_number'] ?? '').toString(),
        email: json['email']?.toString(),
      );
    } catch (e) {
      print('Error parsing Guest from JSON: $e');
      print('JSON data: $json');
      rethrow;
    }
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'name': guestName, 
      if (email != null) 'email': email,
      'phone': phoneNumber, 
      'identity_number': nik, 
    };
  }
}