import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../controllers/payment_controller.dart';
import '../controllers/room_controller.dart';
import '../controllers/transaction_detail_controller.dart';
import '../models/transaction_detail.dart';
import '../models/room.dart';
import '../models/payment.dart';

class TambahTransactionView extends StatefulWidget {
  const TambahTransactionView({super.key});

  @override
  State<TambahTransactionView> createState() => _TambahTransactionViewState();
}

class _TambahTransactionViewState extends State<TambahTransactionView> {
  // Initialize controllers immediately to avoid LateInitializationError
  final TextEditingController checkInCtrl = TextEditingController();
  final TextEditingController checkOutCtrl = TextEditingController();
  final TextEditingController nightsCtrl = TextEditingController();
  final TextEditingController totalCtrl = TextEditingController();

  // Use Get.put to ensure controllers exist.
  // If they already exist, Get.find would be sufficient, but Put is safer for standalone testing.
  final TransactionDetailController transactionCtrl =
      Get.isRegistered<TransactionDetailController>()
      ? Get.find<TransactionDetailController>()
      : Get.put(TransactionDetailController());

  final PaymentController paymentCtrl = Get.isRegistered<PaymentController>()
      ? Get.find<PaymentController>()
      : Get.put(PaymentController());

  final RoomController roomCtrl = Get.isRegistered<RoomController>()
      ? Get.find<RoomController>()
      : Get.put(RoomController());

  int? selectedPaymentId;
  int? selectedRoomId;

  @override
  void initState() {
    super.initState();
    // Fetch data when the page loads
    WidgetsBinding.instance.addPostFrameCallback((_) {
      paymentCtrl.fetchPayments();
      roomCtrl.fetchRooms();
    });
  }

  @override
  void dispose() {
    checkInCtrl.dispose();
    checkOutCtrl.dispose();
    nightsCtrl.dispose();
    totalCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50], // Safe background color
      appBar: AppBar(
        title: const Text(
          'Booking Kamar',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.blue[700],
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. SELECT PAYMENT (GUEST)
            _buildSectionLabel("Pilih Tamu (via Pembayaran)"),
            Obx(() {
              if (paymentCtrl.isLoading.value)
                return const LinearProgressIndicator();

              return Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<int>(
                    value: selectedPaymentId,
                    isExpanded: true,
                    hint: const Text('Pilih Tamu'),
                    icon: const Icon(Icons.person),
                    items: paymentCtrl.paymentList.map((Payment p) {
                      final guest = p.guestName ?? 'Tamu #${p.guestId}';
                      return DropdownMenuItem<int>(
                        value: p.id,
                        child: Text(
                          "$guest - ${p.paymentMethod}",
                          overflow: TextOverflow.ellipsis,
                        ),
                      );
                    }).toList(),
                    onChanged: (val) => setState(() => selectedPaymentId = val),
                  ),
                ),
              );
            }),
            const SizedBox(height: 16),

            // 2. SELECT ROOM
            _buildSectionLabel("Pilih Kamar"),
            Obx(() {
              if (roomCtrl.isLoading.value)
                return const LinearProgressIndicator();

              return Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<int>(
                    value: selectedRoomId,
                    isExpanded: true,
                    hint: const Text('Pilih Kamar'),
                    icon: const Icon(Icons.bed),
                    items: roomCtrl.roomList.map((Room r) {
                      final price = NumberFormat.currency(
                        locale: 'id_ID',
                        symbol: 'Rp ',
                        decimalDigits: 0,
                      ).format(r.price);
                      // Determine availability
                      final isAvailable = r.status.toLowerCase() == 'available';

                      return DropdownMenuItem<int>(
                        value: r.id,
                        // Disable item if room is occupied
                        enabled: isAvailable,
                        child: Text(
                          "${r.roomNumber} - ${r.roomType} ($price)",
                          style: TextStyle(
                            color: isAvailable ? Colors.black : Colors.grey,
                            decoration: isAvailable
                                ? null
                                : TextDecoration.lineThrough,
                          ),
                        ),
                      );
                    }).toList(),
                    onChanged: (val) {
                      setState(() {
                        selectedRoomId = val;
                        _calculateTotal();
                      });
                    },
                  ),
                ),
              );
            }),
            const SizedBox(height: 16),

            // 3. DATES
            Row(
              children: [
                Expanded(
                  child: _buildReadOnlyField(
                    checkInCtrl,
                    'Check-In',
                    Icons.calendar_today,
                    () => _selectDate(context, checkInCtrl),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildReadOnlyField(
                    checkOutCtrl,
                    'Check-Out',
                    Icons.event_available,
                    () => _selectDate(context, checkOutCtrl, isCheckout: true),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // 4. SUMMARY
            Row(
              children: [
                Expanded(
                  child: _buildReadOnlyField(
                    nightsCtrl,
                    'Malam',
                    Icons.nightlight_round,
                    null,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: _buildReadOnlyField(
                    totalCtrl,
                    'Total Harga',
                    Icons.monetization_on,
                    null,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 30),

            // 5. SAVE BUTTON
            SizedBox(
              width: double.infinity,
              height: 50,
              child: Obx(
                () => ElevatedButton(
                  onPressed: transactionCtrl.isLoading.value
                      ? null
                      : _saveTransaction,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue[700],
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: transactionCtrl.isLoading.value
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text(
                          "Simpan Booking",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0, left: 4),
      child: Text(
        text,
        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
      ),
    );
  }

  Widget _buildReadOnlyField(
    TextEditingController controller,
    String label,
    IconData icon,
    VoidCallback? onTap,
  ) {
    return TextFormField(
      controller: controller,
      readOnly: true,
      onTap: onTap,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        filled: true,
        fillColor: Colors.white,
      ),
    );
  }

  Future<void> _selectDate(
    BuildContext context,
    TextEditingController controller, {
    bool isCheckout = false,
  }) async {
    final initialDate = isCheckout
        ? DateTime.now().add(const Duration(days: 1))
        : DateTime.now();
    final firstDate = DateTime(2023);
    final lastDate = DateTime(2030);

    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: firstDate,
      lastDate: lastDate,
    );

    if (picked != null) {
      controller.text = DateFormat('yyyy-MM-dd').format(picked);
      _calculateTotal();
    }
  }

  void _calculateTotal() {
    if (checkInCtrl.text.isNotEmpty &&
        checkOutCtrl.text.isNotEmpty &&
        selectedRoomId != null) {
      try {
        final start = DateTime.parse(checkInCtrl.text);
        final end = DateTime.parse(checkOutCtrl.text);

        if (end.isBefore(start) || end.isAtSameMomentAs(start)) {
          nightsCtrl.text = "0";
          totalCtrl.text = "0";
          return;
        }

        final diff = end.difference(start).inDays;
        final nights = diff > 0 ? diff : 1;
        nightsCtrl.text = nights.toString();

        final room = roomCtrl.roomList.firstWhere(
          (r) => r.id == selectedRoomId,
          orElse: () =>
              Room(id: 0, roomNumber: '', roomType: '', price: 0, status: ''),
        );
        if (room.id != 0) {
          final total = nights * room.price;
          // Use intl for formatting or simple fixed string
          totalCtrl.text = total.toStringAsFixed(0);
        }
      } catch (e) {
        print("Calc Error: $e");
      }
    }
  }

  Future<void> _saveTransaction() async {
    if (selectedPaymentId == null ||
        selectedRoomId == null ||
        checkInCtrl.text.isEmpty ||
        checkOutCtrl.text.isEmpty) {
      Get.snackbar(
        "Error",
        "Mohon lengkapi semua data",
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }

    final cleanTotal = totalCtrl.text.replaceAll(RegExp(r'[^0-9]'), '');

    final detail = TransactionDetail(
      paymentId: selectedPaymentId!,
      roomId: selectedRoomId!,
      checkInDate: DateTime.parse(checkInCtrl.text),
      checkOutDate: DateTime.parse(checkOutCtrl.text),
      nights: int.tryParse(nightsCtrl.text) ?? 1,
      roomTotal: double.tryParse(cleanTotal) ?? 0.0,
    );

    final success = await transactionCtrl.addTransaction(detail);
    if (success) Get.back();
  }
}
