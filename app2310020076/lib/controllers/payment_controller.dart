import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:io' show Platform;
import '../models/payment.dart';

class PaymentController extends GetxController {
  var paymentList = <Payment>[].obs;
  var isLoading = false.obs;

  String get apiUrl {
    if (kIsWeb) {
      return 'http://127.0.0.1:8000/api/hotel/payments'; 
    }
    try {
      if (Platform.isAndroid) {
        return 'http://10.0.2.2:8000/api/hotel/payments';
      }
    } catch (e) {
      // ignore
    }
    return 'http://localhost:8000/api/hotel/payments';
  }

  @override
  void onInit() {
    super.onInit();
    fetchPayments();
  }

  Future<void> fetchPayments() async {
    try {
      isLoading.value = true;
      final response = await http.get(Uri.parse(apiUrl));
      if (response.statusCode == 200) {
        List<dynamic> data = json.decode(response.body);
        paymentList.assignAll(
          data.map((item) => Payment.fromJson(item)).toList(),
        );
      } else {
        Get.snackbar(
          'Error',
          'Gagal mengambil data metode pembayaran',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Get.theme.colorScheme.error.withOpacity(0.8),
          colorText: Colors.white,
        );
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Tidak dapat terhubung ke server\nPastikan Laravel server berjalan di port 8000\n\nError: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Get.theme.colorScheme.error.withOpacity(0.8),
        colorText: Colors.white,
        duration: const Duration(seconds: 5),
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> addPayment(Payment payment) async {
    try {
      isLoading.value = true;
      final response = await http.post(
        Uri.parse(apiUrl),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: json.encode(payment.toJson()),
      );

      print('Add Payment Status: ${response.statusCode}');
      print('Add Payment Body: ${response.body}'); 

      if (response.statusCode == 201 || response.statusCode == 200) {
        await fetchPayments();
        Get.snackbar(
          'Berhasil',
          'Metode pembayaran ditambahkan',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green.withOpacity(0.8),
          colorText: Colors.white,
          icon: const Icon(Icons.check_circle, color: Colors.white),
        );
        return true;
      } else if (response.statusCode == 422) {
        final body = json.decode(response.body);
        final message = body['message'] ?? 'Validasi gagal';
        Get.snackbar(
          'Gagal Validasi',
          message,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.orange.withOpacity(0.9),
          colorText: Colors.white,
        );
        return false;
      } else {
        Get.snackbar(
          'Error',
          'Gagal menambah metode pembayaran: ${response.body}',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Get.theme.colorScheme.error.withOpacity(0.8),
          colorText: Colors.white,
        );
        return false;
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Gagal menambah metode pembayaran: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Get.theme.colorScheme.error.withOpacity(0.8),
        colorText: Colors.white,
      );
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> updatePayment(int id, Payment payment) async {
    try {
      isLoading.value = true;
      final response = await http.put(
        Uri.parse('$apiUrl/$id'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: json.encode(payment.toJson()),
      );

      print('Update Payment Status: ${response.statusCode}');
      print('Update Payment Body: ${response.body}');

      if (response.statusCode == 200) {
        await fetchPayments();
        Get.snackbar(
          'Berhasil',
          'Metode pembayaran diperbarui',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green.withOpacity(0.8),
          colorText: Colors.white,
          icon: const Icon(Icons.check_circle, color: Colors.white),
        );
      } else if (response.statusCode == 422) {
        final body = json.decode(response.body);
        final message = body['message'] ?? 'Validasi gagal';
        Get.snackbar(
          'Gagal Validasi',
          message,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.orange.withOpacity(0.9),
          colorText: Colors.white,
        );
      } else {
        Get.snackbar(
          'Error',
          'Gagal memperbarui metode pembayaran: ${response.body}',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Get.theme.colorScheme.error.withOpacity(0.8),
          colorText: Colors.white,
        );
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Terjadi kesalahan: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Get.theme.colorScheme.error.withOpacity(0.8),
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> deletePayment(int id) async {
    try {
      isLoading.value = true;
      final response = await http.delete(Uri.parse('$apiUrl/$id'));
      if (response.statusCode == 200 || response.statusCode == 204) {
        await fetchPayments();
        Get.snackbar(
          'Berhasil',
          'Metode pembayaran dihapus',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green.withOpacity(0.8),
          colorText: Colors.white,
          icon: const Icon(Icons.check_circle, color: Colors.white),
        );
      } else {
        Get.snackbar(
          'Error',
          'Gagal menghapus metode pembayaran: ${response.body}',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Get.theme.colorScheme.error.withOpacity(0.8),
          colorText: Colors.white,
        );
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Terjadi kesalahan: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Get.theme.colorScheme.error.withOpacity(0.8),
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }
}
