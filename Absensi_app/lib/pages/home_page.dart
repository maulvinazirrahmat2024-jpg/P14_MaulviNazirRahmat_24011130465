import 'package:flutter/material.dart';

import '../services/attendance_service.dart';
import '../widgets/scan_result_dialog.dart';
import 'employee_list_page.dart';
import 'history_page.dart';
import 'scanner_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _index = 0;
  final _service = AttendanceService();
  Future<void> _scan() async {
    final raw = await Navigator.push<String>(
      context,
      MaterialPageRoute(builder: (_) => const ScannerPage()),
    );
    if (raw == null || !mounted) return;
    final result = await _service.process(raw);
    if (!mounted) return;
    await showScanResult(context, result);
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 140,
                height: 140,
                decoration: BoxDecoration(
                  color: const Color(0xFFCACFFC),
                  borderRadius: BorderRadius.circular(28),
                ),
                child: const Icon(
                  Icons.qr_code_scanner,
                  size: 72,
                  color: Color(0xFF1E3093),
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _scan,
                  icon: const Icon(Icons.qr_code_scanner),
                  label: const Text('Scan QR Absensi'),
                ),
              ),
            ],
          ),
        ),
      ),
      const EmployeeListPage(),
      const HistoryPage(),
    ];
    return Scaffold(
      appBar: AppBar(title: const Text('Absensi Karyawan')),
      body: pages[_index],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.qr_code_scanner),
            label: 'Scan',
          ),
          NavigationDestination(icon: Icon(Icons.badge), label: 'Karyawan'),
          NavigationDestination(icon: Icon(Icons.history), label: 'Riwayat'),
        ],
      ),
    );
  }
}
