import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:io' show Platform;
import '../models/guest.dart';

class GuestController extends GetxController {
  var guestList = <Guest>[].obs;
  var isLoading = false.obs;

  String get apiUrl {
    if (kIsWeb) {
      return 'http://127.0.0.1:8000/api/hotel/guests';
    }
    try {
      if (Platform.isAndroid) {
        return 'http://10.0.2.2:8000/api/hotel/guests';
      }
    } catch (e) {
      // ignore
    }
    return 'http://localhost:8000/api/hotel/guests';
  }

  @override
  void onInit() {
    super.onInit();
    fetchGuests();
  }

  Future<void> fetchGuests() async {
    try {
      isLoading.value = true;
      print('Fetching guests from: $apiUrl');
      final response = await http.get(Uri.parse(apiUrl));
      print('Response status: ${response.statusCode}');
      print('Response body: ${response.body}');
      
      if (response.statusCode == 200) {
        final responseBody = response.body;
        if (responseBody.isEmpty) {
          guestList.clear();
          print('Response body is empty');
          return;
        }
        
        try {
          final data = json.decode(responseBody);
          if (data is List) {
            guestList.assignAll(data.map((item) => Guest.fromJson(item)).toList());
            print('Successfully loaded ${guestList.length} guests');
          } else {
            print('Response is not a list: $data');
            Get.snackbar(
              'Error',
              'Format data tidak valid',
              snackPosition: SnackPosition.BOTTOM,
              backgroundColor: Colors.red.withOpacity(0.8),
              colorText: Colors.white,
            );
          }
        } catch (e) {
          print('JSON decode error: $e');
          Get.snackbar(
            'Error',
            'Gagal memparse data: $e',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.red.withOpacity(0.8),
            colorText: Colors.white,
          );
        }
      } else {
        Get.snackbar(
          'Error',
          'Gagal mengambil data (Status: ${response.statusCode})\n${response.body}',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red.withOpacity(0.8),
          colorText: Colors.white,
          duration: const Duration(seconds: 5),
        );
      }
    } catch (e) {
      print('Exception: $e');
      Get.snackbar(
        'Error',
        'Tidak dapat terhubung ke server\nPastikan Laravel server berjalan di port 8000\n\nError: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.withOpacity(0.8),
        colorText: Colors.white,
        duration: const Duration(seconds: 5),
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> addGuest(Guest guest) async {
    try {
      isLoading.value = true;
      final response = await http.post(
        Uri.parse(apiUrl),
        headers: {'Content-Type': 'application/json', 'Accept': 'application/json'},
        body: json.encode(guest.toJson()),
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        await fetchGuests();
        Get.snackbar('Berhasil', 'Tamu berhasil ditambahkan', backgroundColor: Colors.green, colorText: Colors.white);
        return true; // Sukses
      } else {
        Get.snackbar('Gagal', 'Gagal menambah tamu', backgroundColor: Colors.red, colorText: Colors.white);
        return false;
      }
    } catch (e) {
      Get.snackbar('Error', e.toString(), backgroundColor: Colors.red, colorText: Colors.white);
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> updateGuest(int id, Guest guest) async {
    try {
      isLoading.value = true;
      final response = await http.put(
        Uri.parse('$apiUrl/$id'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: json.encode(guest.toJson()),
      );

      print('Update Guest Status: ${response.statusCode}');
      print('Update Guest Body: ${response.body}');

      if (response.statusCode == 200) {
        await fetchGuests();
        Get.snackbar(
          'Berhasil',
          'Data tamu berhasil diperbarui',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green.withOpacity(0.8),
          colorText: Colors.white,
          icon: const Icon(Icons.check_circle, color: Colors.white),
        );
      } else if (response.statusCode == 422) {
        final body = json.decode(response.body);
        final message = body['message'] ?? 'Validasi gagal';
        Get.snackbar(
          'Gagal',
          message,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.orange.withOpacity(0.9),
          colorText: Colors.white,
        );
      } else {
        Get.snackbar(
          'Error',
          'Gagal memperbarui tamu: ${response.body}',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red.withOpacity(0.8),
          colorText: Colors.white,
        );
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Terjadi kesalahan: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.withOpacity(0.8),
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> deleteGuest(int id) async {
    try {
      isLoading.value = true;
      final response = await http.delete(Uri.parse('$apiUrl/$id'));
      if (response.statusCode == 200 || response.statusCode == 204) {
        await fetchGuests();
        Get.snackbar(
          'Berhasil',
          'Tamu berhasil dihapus',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green.withOpacity(0.8),
          colorText: Colors.white,
          icon: const Icon(Icons.check_circle, color: Colors.white),
        );
      } else {
        Get.snackbar(
          'Error',
          'Gagal menghapus tamu: ${response.body}',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red.withOpacity(0.8),
          colorText: Colors.white,
        );
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Terjadi kesalahan: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.withOpacity(0.8),
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }
}
