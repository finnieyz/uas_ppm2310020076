import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:io' show Platform;
import '../models/user.dart';

class UserController extends GetxController {
  var userList = <User>[].obs;
  var isLoading = false.obs;

  String get apiUrl {
    if (kIsWeb) {
      return 'http://127.0.0.1:8000/api/users';
    }
    try {
      if (Platform.isAndroid) {
        return 'http://10.0.2.2:8000/api/users';
      }
    } catch (e) {
      // ignore
    }
    return 'http://localhost:8000/api/users';
  }

  @override
  void onInit() {
    super.onInit();
    fetchUsers();
  }

  Future<void> fetchUsers() async {
    try {
      isLoading.value = true;
      final response = await http.get(Uri.parse(apiUrl));
      if (response.statusCode == 200) {
        List<dynamic> data = json.decode(response.body);
        userList.assignAll(data.map((item) => User.fromJson(item)).toList());
      } else {
        Get.snackbar('Error', 'Gagal mengambil data user');
      }
    } catch (e) {
      Get.snackbar('Error', 'Gagal memuat user: $e');
    } finally {
      isLoading.value = false;
    }
  }
}
