import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/room_controller.dart';
import '../models/room.dart';

class TambahRoomView extends StatefulWidget {
  const TambahRoomView({super.key});

  @override
  State<TambahRoomView> createState() => _TambahRoomViewState();
}

class _TambahRoomViewState extends State<TambahRoomView> {
  final _formKey = GlobalKey<FormState>();
  final roomNumberCtrl = TextEditingController();
  final priceCtrl = TextEditingController();

  final List<String> roomTypes = ['Standard', 'Deluxe', 'Suite', 'Family'];
  final List<String> statuses = [
    'available',
    'occupied',
    'dirty',
    'maintenance',
  ];

  String selectedRoomType = 'Standard';
  String selectedStatus = 'available';

  final RoomController controller = Get.find<RoomController>();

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
          'Tambah Kamar Baru',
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
                elevation: 3,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.add_business, color: Colors.blue[700]),
                          const SizedBox(width: 10),
                          const Text(
                            'Detail Kamar',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const Divider(height: 30),

                      // Input Nomor Kamar
                      TextFormField(
                        controller: roomNumberCtrl,
                        decoration: InputDecoration(
                          labelText: 'Nomor Kamar',
                          hintText: 'Contoh: 101',
                          prefixIcon: const Icon(Icons.meeting_room),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          filled: true,
                          fillColor: Colors.grey[50],
                        ),
                        validator: (value) =>
                            value!.isEmpty ? 'Wajib diisi' : null,
                      ),
                      const SizedBox(height: 16),

                      // Dropdown Tipe
                      DropdownButtonFormField<String>(
                        value: selectedRoomType,
                        decoration: InputDecoration(
                          labelText: 'Tipe Kamar',
                          prefixIcon: const Icon(Icons.category),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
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
                          labelText: 'Status Awal',
                          prefixIcon: const Icon(Icons.info),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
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
                          labelText: 'Harga per Malam',
                          hintText: 'Masukkan angka saja',
                          prefixText: 'Rp ',
                          prefixIcon: const Icon(Icons.monetization_on),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          filled: true,
                          fillColor: Colors.grey[50],
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty)
                            return 'Harga wajib diisi';
                          // Cek apakah angka valid
                          final clean = value.replaceAll(RegExp(r'[^0-9]'), '');
                          if (clean.isEmpty)
                            return 'Masukkan nominal yang valid';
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
                            // BERSIHKAN INPUT HARGA (Hapus titik, koma, spasi)
                            // Contoh: "500.000" -> "500000"
                            final cleanPrice = priceCtrl.text.replaceAll(
                              RegExp(r'[^0-9]'),
                              '',
                            );

                            final room = Room(
                              roomNumber: roomNumberCtrl.text.trim(),
                              roomType: selectedRoomType,
                              status: selectedStatus,
                              price: double.parse(
                                cleanPrice,
                              ), // Parse yang sudah bersih
                            );

                            final success = await controller.addRoom(room);
                            if (success) {
                              Get.back(); // Kembali jika sukses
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
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : const Text(
                          'Simpan Data Kamar',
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
