// File: lib/models/payment.dart
class Payment {
  final int? id;
  final int guestId;
  final String? guestName;
  final double totalAmount;
  final String paymentMethod; // 'cash', 'transfer', 'credit_card'
  final String status; // 'paid', 'pending', 'failed'
  final String? paidAt;

  Payment({
    this.id,
    required this.guestId,
    this.guestName,
    required this.totalAmount,
    required this.paymentMethod,
    this.status = 'paid',
    this.paidAt,
  });

  factory Payment.fromJson(Map<String, dynamic> json) {
    return Payment(
      id: json['id'],
      guestId: int.tryParse(json['guest_id'].toString()) ?? 0,
      guestName: json['guest'] != null
          ? json['guest']['name']
          : 'Tamu #${json['guest_id']}',
      totalAmount: double.tryParse(json['total_amount'].toString()) ?? 0.0,
      paymentMethod: json['payment_method'] ?? 'cash',
      status: json['status'] ?? 'pending',
      paidAt: json['paid_at'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'guest_id': guestId,
      'total_amount': totalAmount,
      'payment_method': paymentMethod,
      'status': status,
      if (paidAt != null) 'paid_at': paidAt,
    };
  }
}
