import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:io' show Platform;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:intl/intl.dart';
import '../models/transaction_detail.dart';

class TransactionDetailController extends GetxController {
  var transactionList = <TransactionDetail>[].obs;
  var isLoading = false.obs;

  // URL API dinamis (Localhost / Android Emulator / Web)
  String get apiUrl {
    if (kIsWeb) {
      return 'http://127.0.0.1:8000/api/hotel/transaction-details';
    }
    try {
      if (Platform.isAndroid) {
        return 'http://10.0.2.2:8000/api/hotel/transaction-details';
      }
    } catch (e) {
      // ignore check for web fallback
    }
    return 'http://127.0.0.1:8000/api/hotel/transaction-details';
  }

  @override
  void onInit() {
    super.onInit();
    fetchTransactions();
  }

  // --- READ ---
  Future<void> fetchTransactions() async {
    try {
      isLoading.value = true;
      final response = await http.get(Uri.parse(apiUrl));
      if (response.statusCode == 200) {
        List<dynamic> data = json.decode(response.body);
        transactionList.assignAll(
          data.map((item) => TransactionDetail.fromJson(item)).toList(),
        );
      } else {
        Get.snackbar(
          'Error',
          'Gagal mengambil data transaksi: ${response.statusCode}',
        );
      }
    } catch (e) {
      print("Error Fetching: $e"); // Debugging
      // Tidak perlu snackbar di onInit agar tidak mengganggu UX awal
    } finally {
      isLoading.value = false;
    }
  }

  // --- CREATE ---
  Future<bool> addTransaction(TransactionDetail t) async {
    try {
      isLoading.value = true;
      final response = await http.post(
        Uri.parse(apiUrl),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json', // WAJIB ADA
        },
        body: json.encode(t.toJson()),
      );

      print("Add TRX: ${response.body}"); // Debugging

      if (response.statusCode == 201 || response.statusCode == 200) {
        await fetchTransactions();
        Get.snackbar(
          'Berhasil',
          'Booking berhasil disimpan',
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );
        return true;
      } else {
        // Tampilkan pesan error dari Laravel jika ada
        final body = json.decode(response.body);
        Get.snackbar(
          'Gagal',
          body['message'] ?? 'Error server',
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
        return false;
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        e.toString(),
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // --- UPDATE ---
  Future<void> updateTransaction(int id, TransactionDetail t) async {
    try {
      isLoading.value = true;
      final response = await http.put(
        Uri.parse('$apiUrl/$id'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: json.encode(t.toJson()),
      );

      if (response.statusCode == 200) {
        await fetchTransactions();
        Get.snackbar(
          'Berhasil',
          'Data diperbarui',
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );
      } else if (response.statusCode == 422) {
        final body = json.decode(response.body);
        Get.snackbar(
          'Validasi Gagal',
          body['message'] ?? 'Cek inputan anda',
          backgroundColor: Colors.orange,
          colorText: Colors.white,
        );
      } else {
        Get.snackbar(
          'Error',
          'Gagal update: ${response.body}',
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Exception: $e',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  // --- DELETE ---
  Future<void> deleteTransaction(int id) async {
    try {
      isLoading.value = true;
      final response = await http.delete(Uri.parse('$apiUrl/$id'));
      if (response.statusCode == 200 || response.statusCode == 204) {
        await fetchTransactions();
        Get.snackbar(
          'Berhasil',
          'Data dihapus',
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );
      } else {
        Get.snackbar(
          'Error',
          'Gagal hapus: ${response.body}',
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Exception: $e',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  // --- PRINT PDF ---
  Future<void> printInvoice(TransactionDetail t) async {
    final doc = pw.Document();

    final dateFormat = DateFormat('dd MMM yyyy');
    final currencyFormat = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );

    // Handle ID null untuk invoice baru
    final invoiceId = t.id != null
        ? "TRX-${t.id.toString().padLeft(4, '0')}"
        : "TRX-NEW";

    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              // Header Invoice
              pw.Header(
                level: 0,
                child: pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text(
                      'INVOICE HOTEL',
                      style: pw.TextStyle(
                        fontSize: 24,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                    pw.Text(
                      dateFormat.format(DateTime.now()),
                      style: const pw.TextStyle(fontSize: 12),
                    ),
                  ],
                ),
              ),
              pw.SizedBox(height: 20),

              // Info Utama
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text(
                    'No. Transaksi:',
                    style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                  ),
                  pw.Text(
                    invoiceId,
                    style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                  ),
                ],
              ),
              pw.Divider(),

              // Detail Item
              _buildRow('Nama Tamu', t.guestName ?? '-'),
              _buildRow('Kamar', t.roomNumber ?? '-'),
              _buildRow('Check-in', dateFormat.format(t.checkInDate)),
              _buildRow('Check-out', dateFormat.format(t.checkOutDate)),
              _buildRow('Durasi Menginap', '${t.nights} Malam'),
              _buildRow('Metode Pembayaran', t.paymentMethod ?? '-'),

              pw.Divider(),
              pw.SizedBox(height: 10),

              // Total
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text(
                    'TOTAL TAGIHAN',
                    style: pw.TextStyle(
                      fontWeight: pw.FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  pw.Text(
                    currencyFormat.format(t.roomTotal),
                    style: pw.TextStyle(
                      fontWeight: pw.FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),

              pw.SizedBox(height: 50),
              pw.Center(
                child: pw.Text(
                  "Terima kasih atas kunjungan Anda!",
                  style: pw.TextStyle(
                    fontStyle: pw.FontStyle.italic,
                    color: PdfColors.grey700,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => doc.save(),
    );
  }

  // Helper untuk membuat baris di PDF
  pw.Widget _buildRow(String label, String value) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 4),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(label),
          pw.Text(value, style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
        ],
      ),
    );
  }
}
