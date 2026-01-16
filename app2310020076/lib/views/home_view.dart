import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/room_controller.dart';
import '../controllers/guest_controller.dart';
import '../controllers/payment_controller.dart';
import '../controllers/transaction_detail_controller.dart';
import 'room_view.dart';
import 'guest_view.dart';
import 'payment_view.dart';
import 'transaction_view.dart';

class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  int _currentIndex = 0;
  late final List<Widget> _pages;

  @override
  void initState() {
    super.initState();
    // Initialize controllers with permanent flag to prevent disposal
    Get.put(RoomController(), permanent: true);
    Get.put(GuestController(), permanent: true);
    Get.put(PaymentController(), permanent: true);
    Get.put(TransactionDetailController(), permanent: true);
    
    // Initialize pages after controllers are ready
    _pages = [
      RoomView(),
      GuestView(),
      PaymentView(),
      TransactionView(),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _pages,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.blue[700],
        selectedItemColor: Colors.white,
        unselectedItemColor: Colors.white70,
        selectedFontSize: 12,
        unselectedFontSize: 11,
        elevation: 8,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.hotel),
            label: 'Kamar',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.people),
            label: 'Tamu',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.payment),
            label: 'Pembayaran',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.receipt_long),
            label: 'Booking',
          ),
        ],
      ),
    );
  }
}
