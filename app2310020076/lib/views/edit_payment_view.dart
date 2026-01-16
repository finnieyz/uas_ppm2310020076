import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/payment_controller.dart';
import '../controllers/guest_controller.dart';
import '../models/payment.dart';
import '../models/guest.dart';

class EditPaymentView extends StatefulWidget {
  final Payment payment;
  const EditPaymentView({super.key, required this.payment});

  @override
  State<EditPaymentView> createState() => _EditPaymentViewState();
}

class _EditPaymentViewState extends State<EditPaymentView> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController amountCtrl;

  // Controller
  final PaymentController controller = Get.find<PaymentController>();
  final GuestController guestController = Get.put(GuestController());

  // State untuk form
  int? selectedGuestId;
  String? selectedMethod;
  String? selectedStatus;

  final List<String> paymentMethods = ['cash', 'transfer', 'credit_card'];
  final List<String> paymentStatuses = ['paid', 'pending', 'failed'];

  @override
  void initState() {
    super.initState();
    // 1. Isi form dengan data yang sudah ada (dari widget.payment)
    amountCtrl = TextEditingController(
      // Hilangkan desimal .00 jika ada, biar rapi
      text: widget.payment.totalAmount.toString().replaceAll('.0', ''),
    );
    selectedGuestId = widget.payment.guestId;
    selectedMethod = widget.payment.paymentMethod;
    selectedStatus = widget.payment.status;

    // 2. Pastikan daftar tamu ter-load agar dropdown tidak kosong
    if (guestController.guestList.isEmpty) {
      guestController.fetchGuests();
    }
  }

  @override
  void dispose() {
    amountCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text(
          'Edit Transaksi Pembayaran',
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
                        'Detail Transaksi',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 20),

                      // DROPDOWN TAMU
                      Obx(() {
                        // Tampilkan loading jika data tamu belum siap
                        if (guestController.isLoading.value) {
                          return const Center(
                            child: CircularProgressIndicator(),
                          );
                        }

                        // Cek apakah ID tamu yang lama masih ada di list tamu terbaru
                        // Jika tamu dihapus tapi transaksinya masih ada, kita perlu handle
                        final guestExists = guestController.guestList.any(
                          (g) => g.id == selectedGuestId,
                        );

                        return DropdownButtonFormField<int>(
                          value: guestExists ? selectedGuestId : null,
                          isExpanded: true,
                          decoration: InputDecoration(
                            labelText: 'Nama Tamu',
                            prefixIcon: const Icon(Icons.person),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                            filled: true,
                            fillColor: Colors.grey[50],
                          ),
                          items: guestController.guestList.map((Guest guest) {
                            return DropdownMenuItem<int>(
                              value: guest.id,
                              child: Text(
                                "${guest.guestName} (NIK: ${guest.nik})",
                                overflow: TextOverflow.ellipsis,
                              ),
                            );
                          }).toList(),
                          onChanged: (val) {
                            setState(() => selectedGuestId = val);
                          },
                          validator: (val) =>
                              val == null ? 'Harap pilih tamu' : null,
                        );
                      }),
                      const SizedBox(height: 16),

                      // INPUT JUMLAH BAYAR
                      TextFormField(
                        controller: amountCtrl,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: 'Total Pembayaran (Rp)',
                          prefixIcon: const Icon(Icons.monetization_on),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          filled: true,
                          fillColor: Colors.grey[50],
                        ),
                        validator: (val) => (val == null || val.isEmpty)
                            ? 'Jumlah wajib diisi'
                            : null,
                      ),
                      const SizedBox(height: 16),

                      // DROPDOWN METODE BAYAR
                      DropdownButtonFormField<String>(
                        value: paymentMethods.contains(selectedMethod)
                            ? selectedMethod
                            : null,
                        decoration: InputDecoration(
                          labelText: 'Metode Pembayaran',
                          prefixIcon: const Icon(Icons.payment),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          filled: true,
                          fillColor: Colors.grey[50],
                        ),
                        items: paymentMethods.map((String method) {
                          return DropdownMenuItem<String>(
                            value: method,
                            child: Text(method.toUpperCase()),
                          );
                        }).toList(),
                        onChanged: (val) =>
                            setState(() => selectedMethod = val),
                        validator: (val) => val == null ? 'Pilih metode' : null,
                      ),
                      const SizedBox(height: 16),

                      // DROPDOWN STATUS
                      DropdownButtonFormField<String>(
                        value: paymentStatuses.contains(selectedStatus)
                            ? selectedStatus
                            : null,
                        decoration: InputDecoration(
                          labelText: 'Status Pembayaran',
                          prefixIcon: const Icon(Icons.info_outline),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          filled: true,
                          fillColor: Colors.grey[50],
                        ),
                        items: paymentStatuses.map((String status) {
                          return DropdownMenuItem<String>(
                            value: status,
                            child: Row(
                              children: [
                                Icon(
                                  Icons.circle,
                                  size: 12,
                                  color: status == 'paid'
                                      ? Colors.green
                                      : Colors.orange,
                                ),
                                const SizedBox(width: 8),
                                Text(status.toUpperCase()),
                              ],
                            ),
                          );
                        }).toList(),
                        onChanged: (val) =>
                            setState(() => selectedStatus = val),
                        validator: (val) => val == null ? 'Pilih status' : null,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // TOMBOL UPDATE
              Obx(
                () => ElevatedButton(
                  onPressed: controller.isLoading.value
                      ? null
                      : () async {
                          if (_formKey.currentState!.validate()) {
                            // Buat object Payment baru dengan data hasil edit
                            final updatedPayment = Payment(
                              id: widget.payment.id, // ID Tetap
                              guestId: selectedGuestId!,
                              totalAmount: double.parse(amountCtrl.text),
                              paymentMethod: selectedMethod!,
                              status: selectedStatus!,
                            );

                            // Panggil controller update
                            await controller.updatePayment(
                              widget.payment.id!,
                              updatedPayment,
                            );

                            // Kembali ke halaman list
                            Get.back();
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
