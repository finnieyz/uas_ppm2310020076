import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/payment_controller.dart';
import '../controllers/guest_controller.dart';
import '../models/payment.dart';
import '../models/guest.dart';

class TambahPaymentView extends StatefulWidget {
  TambahPaymentView({super.key});

  @override
  State<TambahPaymentView> createState() => _TambahPaymentViewState();
}

class _TambahPaymentViewState extends State<TambahPaymentView> {
  final _formKey = GlobalKey<FormState>();
  final amountCtrl = TextEditingController();

  final PaymentController controller = Get.put(PaymentController());
  final GuestController guestController = Get.put(GuestController());

  int? selectedGuestId;
  String selectedMethod = 'cash';
  String selectedStatus = 'paid';

  final List<String> paymentMethods = ['cash', 'transfer', 'credit_card'];
  final List<String> paymentStatuses = ['paid', 'pending', 'failed'];

  @override
  void initState() {
    super.initState();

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
      appBar: AppBar(
        title: const Text('Catat Pembayaran Baru'),
        backgroundColor: Colors.blue[700],
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              Obx(() {
                if (guestController.isLoading.value) {
                  return const Center(child: CircularProgressIndicator());
                }
                return DropdownButtonFormField<int>(
                  decoration: InputDecoration(
                    labelText: 'Pilih Tamu',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    prefixIcon: const Icon(Icons.person),
                  ),
                  items: guestController.guestList.map((Guest guest) {
                    return DropdownMenuItem<int>(
                      value: guest.id,
                      child: Text("${guest.guestName} (NIK: ${guest.nik})"),
                    );
                  }).toList(),
                  onChanged: (val) => setState(() => selectedGuestId = val),
                  validator: (val) =>
                      val == null ? 'Pilih tamu terlebih dahulu' : null,
                );
              }),
              const SizedBox(height: 16),

              // JUMLAH BAYAR
              TextFormField(
                controller: amountCtrl,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Total Pembayaran (Rp)',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  prefixIcon: const Icon(Icons.monetization_on),
                ),
                validator: (val) => val!.isEmpty ? 'Wajib diisi' : null,
              ),
              const SizedBox(height: 16),

              // METODE PEMBAYARAN
              DropdownButtonFormField<String>(
                value: selectedMethod,
                decoration: InputDecoration(
                  labelText: 'Metode Pembayaran',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  prefixIcon: const Icon(Icons.payment),
                ),
                items: paymentMethods.map((String method) {
                  return DropdownMenuItem<String>(
                    value: method,
                    child: Text(method.toUpperCase()),
                  );
                }).toList(),
                onChanged: (val) => setState(() => selectedMethod = val!),
              ),
              const SizedBox(height: 16),

              // STATUS
              DropdownButtonFormField<String>(
                value: selectedStatus,
                decoration: InputDecoration(
                  labelText: 'Status Pembayaran',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  prefixIcon: const Icon(Icons.info),
                ),
                items: paymentStatuses.map((String status) {
                  return DropdownMenuItem<String>(
                    value: status,
                    child: Text(status.toUpperCase()),
                  );
                }).toList(),
                onChanged: (val) => setState(() => selectedStatus = val!),
              ),
              const SizedBox(height: 24),

              // TOMBOL SIMPAN
              SizedBox(
                width: double.infinity,
                child: Obx(
                  () => ElevatedButton(
                    onPressed: controller.isLoading.value
                        ? null
                        : () async {
                            if (_formKey.currentState!.validate()) {
                              final payment = Payment(
                                guestId: selectedGuestId!,
                                totalAmount: double.parse(amountCtrl.text),
                                paymentMethod: selectedMethod,
                                status: selectedStatus,
                              );
                              final success = await controller.addPayment(
                                payment,
                              );
                              if (success) Get.back();
                            }
                          },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue[700],
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: controller.isLoading.value
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Text(
                            'Simpan Transaksi',
                            style: TextStyle(color: Colors.white, fontSize: 16),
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
