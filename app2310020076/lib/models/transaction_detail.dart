class TransactionDetail {
  final int? id;
  final int paymentId;
  final int roomId;
  final DateTime checkInDate;
  final DateTime checkOutDate;
  final int nights;
  final double roomTotal;

  // Data tambahan untuk tampilan UI (dari relasi)
  final String? guestName;
  final String? roomNumber;
  final String? paymentMethod;

  TransactionDetail({
    this.id,
    required this.paymentId,
    required this.roomId,
    required this.checkInDate,
    required this.checkOutDate,
    required this.nights,
    required this.roomTotal,
    this.guestName,
    this.roomNumber,
    this.paymentMethod,
  });

  factory TransactionDetail.fromJson(Map<String, dynamic> json) {
    return TransactionDetail(
      id: json['id'],
      paymentId: int.tryParse(json['payment_id'].toString()) ?? 0,
      roomId: int.tryParse(json['room_id'].toString()) ?? 0,
      checkInDate: DateTime.parse(json['check_in']),
      checkOutDate: DateTime.parse(json['check_out']),
      nights: int.tryParse(json['nights'].toString()) ?? 1,
      roomTotal: double.tryParse(json['room_total'].toString()) ?? 0.0,
      
      guestName: json['payment']?['guest']?['name'] ?? '-',
      roomNumber: json['room']?['room_number'] ?? '-',
      paymentMethod: json['payment']?['payment_method'] ?? '-',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'payment_id': paymentId,
      'room_id': roomId,
      'check_in': checkInDate.toIso8601String().split('T')[0], // Format YYYY-MM-DD
      'check_out': checkOutDate.toIso8601String().split('T')[0],
      'nights': nights,
      'room_total': roomTotal,
    };
  }
}
