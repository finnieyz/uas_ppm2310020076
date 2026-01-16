// lib/models/room.dart
class Room {
  int? id;
  String roomNumber;
  String roomType;
  double price;
  String status;

  Room({
    this.id,
    required this.roomNumber,
    required this.roomType,
    required this.price,
    required this.status,
  });

  factory Room.fromJson(Map<String, dynamic> json) => Room(
    id: json['id'],
    roomNumber: json['room_number'],
    roomType: json['room_type'],
    price:
        double.tryParse(json['price_per_night'].toString()) ?? 0.0,
    status: json['status'],
  );

  Map<String, dynamic> toJson() {
    return {
      'room_number': roomNumber,
      'room_type': roomType,
      'price_per_night': price,
      'status': status,
    };
  }
}
