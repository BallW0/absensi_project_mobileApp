import 'dart:io';
import 'package:absensi_app/core/api/api_service.dart';
import 'package:flutter/material.dart';
import 'camera_page.dart';
import 'location_service.dart';
import '../../core/utils/auth_helper.dart';




class AttendancePage extends StatefulWidget {
  const AttendancePage({super.key});

  @override
  State<AttendancePage> createState() => _AttendancePageState();
}

class _AttendancePageState extends State<AttendancePage> {
  File? photo;
  double? latitude;
  double? longitude;
  bool loading = false;

  Future<void> startAttendance() async {
    final image = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const CameraPage()),
    );

    if (image == null) return;

    setState(() {
      loading = true;
      photo = image;
    });

    try {
      final position = await LocationService.getCurrentLocation();
      setState(() {
        latitude = position.latitude;
        longitude = position.longitude;
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    }

    setState(() {
      loading = false;
    });
  }

  Future<void> submitAttendance() async {
  if (photo == null || latitude == null || longitude == null) return;

  setState(() => loading = true);

  try {
    await ApiService.submitAttendance(
      photo: photo!,
      latitude: latitude!,
      longitude: longitude!,
    );

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Absensi berhasil')),
    );

    setState(() {
      photo = null;
      latitude = null;
      longitude = null;
    });
  } catch (e) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Gagal mengirim absensi')),
    );
  }

  setState(() => loading = false);
}

List<dynamic> history = [];
bool loadingHistory = false;
  Future<void> loadHistory() async {
    setState(() => loadingHistory = true);

    try {
      final data = await ApiService.getAttendanceHistory();
      setState(() => history = data);
    } catch (_) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gagal memuat riwayat')),
      );
    }

    setState(() => loadingHistory = false);
  }



  

  @override
  void initState() {
  super.initState();
  loadHistory();
  }
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Absensi')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            ElevatedButton(
              onPressed: startAttendance,
              child: const Text('Mulai Absen'),
            ),
            const SizedBox(height: 20),
            if (loading) const CircularProgressIndicator(),
            if (photo != null)
              Column(
                children: [
                  Image.file(photo!, height: 200),
                  const SizedBox(height: 10),
                  Text('Latitude: $latitude'),
                  Text('Longitude: $longitude'),
                ],
              ),

              const SizedBox(height: 20),
               AppBar(
                actions: [
                  IconButton(
                    icon: const Icon(Icons.logout),
                    onPressed: () {
                      AuthHelper.logout(context);
                    },
                  )
                ],
              ),

              const SizedBox(height: 20),
              if (photo != null && latitude != null)
                  ElevatedButton(
                    onPressed: submitAttendance,
                    child: const Text('Kirim Absensi'),
                  ),
               

          ],
        ),
      ),
    );
  }
}
