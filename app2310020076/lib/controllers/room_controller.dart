// lib/controllers/room_controller.dart
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:io' show Platform;
import '../models/room.dart';

class RoomController extends GetxController {
  var roomList = <Room>[].obs;
  var isLoading = false.obs;

  String get apiUrl {
    if (kIsWeb)
      return 'http://127.0.0.1:8000/api/hotel/service2310020076/rooms';
    try {
      if (Platform.isAndroid)
        return 'http://10.0.2.2:8000/api/hotel/service2310020076/rooms';
    } catch (e) {}
    return 'http://127.0.0.1:8000/api/hotel/service2310020076/rooms';
  }

  @override
  void onInit() {
    fetchRooms();
    super.onInit();
  }

  Future<void> fetchRooms() async {
    try {
      isLoading.value = true;
      final response = await http.get(Uri.parse(apiUrl));
      if (response.statusCode == 200) {
        List<dynamic> data = json.decode(response.body);
        roomList.value = data.map((e) => Room.fromJson(e)).toList();
      }
    } catch (e) {
      print("Error fetching: $e");
    } finally {
      isLoading.value = false;
    }
  }

  // --- ADD ROOM ---
  Future<bool> addRoom(Room room) async {
    try {
      isLoading.value = true;

      // DEBUG: Cek data yang dikirim di console
      print("Sending Data: ${json.encode(room.toJson())}");

      final response = await http.post(
        Uri.parse(apiUrl),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: json.encode(room.toJson()),
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        await fetchRooms();
        Get.snackbar(
          'Berhasil',
          'Kamar ditambahkan',
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );
        return true;
      } else {
        _showError(response);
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

  // --- UPDATE ROOM ---
  Future<bool> updateRoom(int id, Room room) async {
    try {
      isLoading.value = true;

      // DEBUG: Cek data yang dikirim
      print("Updating ID: $id Data: ${json.encode(room.toJson())}");

      final response = await http.put(
        Uri.parse('$apiUrl/$id'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: json.encode(room.toJson()),
      );

      if (response.statusCode == 200) {
        await fetchRooms();
        Get.snackbar(
          'Berhasil',
          'Data diperbarui',
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );
        return true;
      } else {
        _showError(response);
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

  // --- DELETE ROOM ---
  Future<void> deleteRoom(int id) async {
    try {
      isLoading.value = true;
      final response = await http.delete(Uri.parse('$apiUrl/$id'));
      if (response.statusCode == 200 || response.statusCode == 204) {
        await fetchRooms();
        Get.snackbar(
          'Berhasil',
          'Data dihapus',
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );
      } else {
        _showError(response);
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        e.toString(),
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  // Helper untuk menampilkan error dengan rapi (Mencegah Overflow)
  void _showError(http.Response response) {
    String message = 'Terjadi kesalahan';
    try {
      final body = json.decode(response.body);
      message = body['message'] ?? response.body;
    } catch (e) {
      message = response.body;
    }

    // Potong pesan jika terlalu panjang (Max 100 karakter)
    if (message.length > 100) {
      message = message.substring(0, 100) + '... (Cek Console)';
      print(
        "FULL ERROR: ${response.body}",
      ); // Print error lengkap di console saja
    }

    Get.snackbar(
      'Gagal (${response.statusCode})',
      message,
      backgroundColor: Colors.red,
      colorText: Colors.white,
      snackPosition: SnackPosition.BOTTOM,
      duration: const Duration(seconds: 4),
    );
  }
}
