import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/room_controller.dart';
import '../models/room.dart';

class EditRoomView extends StatefulWidget {
  final Room room;
  const EditRoomView({super.key, required this.room});

  @override
  State<EditRoomView> createState() => _EditRoomViewState();
}

class _EditRoomViewState extends State<EditRoomView> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController roomNumberCtrl;
  late TextEditingController priceCtrl;

  // Pastikan list ini sama dengan yang ada di TambahRoomView
  final List<String> roomTypes = ['Standard', 'Deluxe', 'Suite', 'Family'];
  final List<String> statuses = [
    'available',
    'occupied',
    'dirty',
    'maintenance',
  ];

  late String selectedRoomType;
  late String selectedStatus;

  final RoomController controller = Get.find<RoomController>();

  @override
  void initState() {
    super.initState();

    // 1. Isi Nomor Kamar
    roomNumberCtrl = TextEditingController(text: widget.room.roomNumber);

    // 2. Isi Harga (Format ke string tanpa desimal .0)
    priceCtrl = TextEditingController(
      text: widget.room.price.toStringAsFixed(0),
    );

    // 3. Safety Check Dropdown Room Type
    // Jika data dari database ada di list, pakai itu. Jika tidak, pakai default pertama.
    if (roomTypes.contains(widget.room.roomType)) {
      selectedRoomType = widget.room.roomType;
    } else {
      selectedRoomType = roomTypes[0];
    }

    // 4. Safety Check Dropdown Status
    if (statuses.contains(widget.room.status)) {
      selectedStatus = widget.room.status;
    } else {
      selectedStatus = statuses[0];
    }
  }

  @override
  void dispose() {
    roomNumberCtrl.dispose();
    priceCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text(
          'Edit Kamar',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.blue[700],
        foregroundColor: Colors.white,
        elevation: 2,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Card(
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Edit Informasi',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.blueAccent,
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Input Nomor Kamar
                      TextFormField(
                        controller: roomNumberCtrl,
                        decoration: InputDecoration(
                          labelText: 'Nomor Kamar',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          prefixIcon: const Icon(Icons.meeting_room),
                          filled: true,
                          fillColor: Colors.grey[50],
                        ),
                        validator: (val) => val!.isEmpty ? 'Wajib diisi' : null,
                      ),
                      const SizedBox(height: 16),

                      // Dropdown Tipe
                      DropdownButtonFormField<String>(
                        value: selectedRoomType,
                        decoration: InputDecoration(
                          labelText: 'Tipe Kamar',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          prefixIcon: const Icon(Icons.category),
                          filled: true,
                          fillColor: Colors.grey[50],
                        ),
                        items: roomTypes
                            .map(
                              (e) => DropdownMenuItem(value: e, child: Text(e)),
                            )
                            .toList(),
                        onChanged: (val) =>
                            setState(() => selectedRoomType = val!),
                      ),
                      const SizedBox(height: 16),

                      // Dropdown Status
                      DropdownButtonFormField<String>(
                        value: selectedStatus,
                        decoration: InputDecoration(
                          labelText: 'Status',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          prefixIcon: const Icon(Icons.info),
                          filled: true,
                          fillColor: Colors.grey[50],
                        ),
                        items: statuses
                            .map(
                              (e) => DropdownMenuItem(
                                value: e,
                                child: Text(e.toUpperCase()),
                              ),
                            )
                            .toList(),
                        onChanged: (val) =>
                            setState(() => selectedStatus = val!),
                      ),
                      const SizedBox(height: 16),

                      // Input Harga
                      TextFormField(
                        controller: priceCtrl,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: 'Harga',
                          prefixText: 'Rp ',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          prefixIcon: const Icon(Icons.monetization_on),
                          filled: true,
                          fillColor: Colors.grey[50],
                        ),
                        validator: (val) {
                          if (val == null || val.isEmpty)
                            return 'Harga wajib diisi';
                          return null;
                        },
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Tombol Simpan
              Obx(
                () => ElevatedButton(
                  onPressed: controller.isLoading.value
                      ? null
                      : () async {
                          if (_formKey.currentState!.validate()) {
                            // 1. BERSIHKAN INPUT HARGA (Hapus titik, koma, spasi)
                            final cleanPrice = priceCtrl.text.replaceAll(
                              RegExp(r'[^0-9]'),
                              '',
                            );

                            final updatedRoom = Room(
                              id: widget.room.id, // ID Tetap
                              roomNumber: roomNumberCtrl.text.trim(),
                              roomType: selectedRoomType,
                              status: selectedStatus,
                              price: double.parse(cleanPrice), // Harga bersih
                            );

                            // 2. PANGGIL CONTROLLER
                            // Controller harus mengembalikan Future<bool>
                            final success = await controller.updateRoom(
                              widget.room.id!,
                              updatedRoom,
                            );

                            // 3. KEMBALI JIKA SUKSES
                            if (success) {
                              Get.back();
                            }
                          }
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue[700],
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    elevation: 2,
                  ),
                  child: controller.isLoading.value
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              Colors.white,
                            ),
                          ),
                        )
                      : const Text(
                          'Simpan Perubahan',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
