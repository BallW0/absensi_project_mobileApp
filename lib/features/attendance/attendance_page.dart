import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import '../../core/api/api_service.dart';
import '../../core/utils/auth_helper.dart';
import 'camera_page.dart';
import 'location_service.dart';

class AttendancePage extends StatefulWidget {
  const AttendancePage({super.key});

  @override
  State<AttendancePage> createState() => _AttendancePageState();
}

class _AttendancePageState extends State<AttendancePage> {
  String userName = 'user_name';

  DateTime now = DateTime.now();
  Timer? timer;

  String? checkInTime;
  String? checkOutTime;

  bool loading = false;

  @override
  void initState() {
    super.initState();
    _startClock();
    _loadTodayStatus();
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  void _startClock() {
    timer = Timer.periodic(const Duration(seconds: 1), (_) {
      setState(() {
        now = DateTime.now();
      });
    });
  }

  /// ambil status hari ini dari backend
  Future<void> _loadTodayStatus() async {
    try {
      final data = await ApiService.getTodayAttendance();

      setState(() {
        checkInTime = data['check_in'];
        checkOutTime = data['check_out'];
      });
    } catch (_) {
      // jika belum ada data hari ini → kosong
    }
  }

  Future<void> _handleAttendance(String type) async {
    final image = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const CameraPage()),
    );

    if (image == null) return;

    setState(() => loading = true);

    try {
      final position = await LocationService.getCurrentLocation();

      if (type == 'CHECK_IN') {
        await ApiService.checkIn(
          image,
          position.latitude,
          position.longitude,
        );
      } else {
        await ApiService.checkOut(
          image,
          position.latitude,
          position.longitude,
        );
      }

      await _loadTodayStatus();
    } catch (_) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gagal absensi')),
      );
    }

    setState(() => loading = false);
  }

  @override
  Widget build(BuildContext context) {
    final timeText =
        '${now.hour.toString().padLeft(2, '0')} : ${now.minute.toString().padLeft(2, '0')}';

    final canCheckIn = checkInTime == null;
    final canCheckOut = checkInTime != null && checkOutTime == null;

    return Scaffold(
      backgroundColor: const Color(0xFFEAF4FF),
      body: SafeArea(
        child: Column(
          children: [
            // HEADER
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    userName,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.logout),
                    onPressed: () => AuthHelper.logout(context),
                  )
                ],
              ),
            ),

            const SizedBox(height: 10),

            // CARD JAM & BUTTON
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 20),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                children: [
                  const Text(
                    'Today’s Attendance',
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    timeText,
                    style: const TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    height: 46,
                    child: ElevatedButton(
                      onPressed: loading
                          ? null
                          : canCheckIn
                              ? () => _handleAttendance('CHECK_IN')
                              : canCheckOut
                                  ? () => _handleAttendance('CHECK_OUT')
                                  : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: loading
                          ? const CircularProgressIndicator(color: Colors.white)
                          : Text(
                              canCheckIn
                                  ? 'Check In'
                                  : canCheckOut
                                      ? 'Check Out'
                                      : 'Selesai',
                            ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 30),

            // CHECK IN / CHECK OUT BOX
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  _statusBox('Check In', checkInTime),
                  const SizedBox(width: 16),
                  _statusBox('Check Out', checkOutTime),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _statusBox(String title, String? time) {
    return Expanded(
      child: Container(
        height: 80,
        decoration: BoxDecoration(
          color: Colors.blue,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              title,
              style: const TextStyle(color: Colors.white, fontSize: 12),
            ),
            const SizedBox(height: 6),
            Text(
              time ?? '--:--',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
