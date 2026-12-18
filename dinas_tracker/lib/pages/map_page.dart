import 'dart:async';

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../data/trip_repository.dart';
import '../models/trip.dart';
import '../services/location_service.dart';
import 'trip_history_page.dart';

class MapPage extends StatefulWidget {
  const MapPage({super.key});
  @override
  State<MapPage> createState() => _MapPageState();
}

class _MapPageState extends State<MapPage> {
  static const _kantor = LatLng(-6.2088, 106.8456);
  GoogleMapController? _mapCtrl;
  StreamSubscription<Position>? _sub;
  final List<LatLng> _jejak = [];
  bool _tracking = false;
  DateTime? _mulai;
  String _tujuan = '';
  String _alamatAwal = '';
  String _alamat = '-';
  double _jarak = 0;
  double _kecepatan = 0;
  double _jarakSejakAlamat = 0;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _keLokasiSaya());
  }

  @override
  void dispose() {
    _sub?.cancel();
    _mapCtrl?.dispose();
    super.dispose();
  }

  void _snack(String msg) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  Future<void> _keLokasiSaya() async {
    final err = await LocationService.ensurePermission();
    if (!mounted) return;
    if (err != null) return _snack(err);
    final p = await LocationService.current();
    if (!mounted) return;
    await _mapCtrl?.animateCamera(
      CameraUpdate.newLatLngZoom(LatLng(p.latitude, p.longitude), 16),
    );
  }

  Future<String?> _tanyaTujuan() {
    final ctrl = TextEditingController();
    return showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Tujuan perjalanan dinas'),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          decoration: const InputDecoration(
            hintText: 'contoh: Kantor Cabang Bekasi',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, ctrl.text.trim()),
            child: const Text('Mulai'),
          ),
        ],
      ),
    );
  }

  Future<void> _mulaiPerjalanan() async {
    final tujuan = await _tanyaTujuan();
    if (tujuan == null || tujuan.isEmpty) return;
    final err = await LocationService.ensurePermission();
    if (!mounted) return;
    if (err != null) return _snack(err);
    final p = await LocationService.current();
    final awal = LatLng(p.latitude, p.longitude);
    final alamat = await LocationService.address(p.latitude, p.longitude);
    if (!mounted) return;
    setState(() {
      _tracking = true;
      _tujuan = tujuan;
      _mulai = DateTime.now();
      _jejak
        ..clear()
        ..add(awal);
      _jarak = 0;
      _jarakSejakAlamat = 0;
      _kecepatan = 0;
      _alamat = alamat;
      _alamatAwal = alamat;
    });
    await _mapCtrl?.animateCamera(CameraUpdate.newLatLngZoom(awal, 17));
    _sub = LocationService.stream().listen(_onPosisi);
  }

  void _onPosisi(Position p) {
    final baru = LatLng(p.latitude, p.longitude);
    final lama = _jejak.last;
    final d = Geolocator.distanceBetween(
      lama.latitude,
      lama.longitude,
      baru.latitude,
      baru.longitude,
    );
    setState(() {
      _jejak.add(baru);
      _jarak += d;
      _jarakSejakAlamat += d;
      _kecepatan = p.speed < 0 ? 0 : p.speed * 3.6;
    });
    _mapCtrl?.animateCamera(CameraUpdate.newLatLng(baru));
    if (_jarakSejakAlamat >= 500) {
      _jarakSejakAlamat = 0;
      LocationService.address(p.latitude, p.longitude).then((a) {
        if (mounted) setState(() => _alamat = a);
      });
    }
  }

  Future<void> _selesai() async {
    await _sub?.cancel();
    _sub = null;
    final akhir = _jejak.isEmpty ? _kantor : _jejak.last;
    final alamatAkhir = await LocationService.address(
      akhir.latitude,
      akhir.longitude,
    );
    final trip = Trip(
      destination: _tujuan,
      start: _mulai ?? DateTime.now(),
      end: DateTime.now(),
      distanceMeters: _jarak,
      startAddress: _alamatAwal,
      endAddress: alamatAkhir,
    );
    await TripRepository().add(trip);
    if (!mounted) return;
    setState(() => _tracking = false);
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Perjalanan selesai'),
        content: Text(
          'Tujuan: ${trip.destination}\nJarak: ${LocationService.formatDistance(trip.distanceMeters)}\nDurasi: ${trip.duration.inMinutes} menit\nDari: ${trip.startAddress}\nSampai: ${trip.endAddress}',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  Set<Marker> get _markers => {
    const Marker(
      markerId: MarkerId('kantor'),
      position: _kantor,
      infoWindow: InfoWindow(title: 'Kantor Pusat'),
    ),
    if (_jejak.isNotEmpty)
      Marker(
        markerId: const MarkerId('awal'),
        position: _jejak.first,
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
        infoWindow: const InfoWindow(title: 'Titik awal'),
      ),
  };

  Set<Polyline> get _polylines => {
    if (_jejak.length > 1)
      Polyline(
        polylineId: const PolylineId('jejak'),
        points: List.of(_jejak),
        color: const Color(0xFF3949AB),
        width: 5,
      ),
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tracking Perjalanan Dinas'),
        actions: [
          IconButton(
            tooltip: 'Riwayat',
            icon: const Icon(Icons.history),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const TripHistoryPage()),
            ),
          ),
        ],
      ),
      body: Stack(
        children: [
          GoogleMap(
            initialCameraPosition: const CameraPosition(
              target: _kantor,
              zoom: 13,
            ),
            onMapCreated: (controller) => _mapCtrl = controller,
            myLocationEnabled: true,
            myLocationButtonEnabled: false,
            markers: _markers,
            polylines: _polylines,
          ),
          Positioned(
            top: 12,
            right: 12,
            child: FloatingActionButton.small(
              heroTag: 'lokasi',
              onPressed: _keLokasiSaya,
              child: const Icon(Icons.my_location),
            ),
          ),
          Positioned(left: 12, right: 12, bottom: 16, child: _panel()),
        ],
      ),
    );
  }

  Widget _panel() => Card(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _tracking
                ? 'Status: Dalam perjalanan ke $_tujuan'
                : 'Status: Tidak ada perjalanan aktif',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          if (_tracking) ...[
            const SizedBox(height: 8),
            Text('Kecepatan: ${_kecepatan.toStringAsFixed(1)} km/jam'),
            Text('Jarak: ${LocationService.formatDistance(_jarak)}'),
            Text(
              'Alamat: $_alamat',
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: _tracking
                ? FilledButton.icon(
                    style: FilledButton.styleFrom(backgroundColor: Colors.red),
                    onPressed: _selesai,
                    icon: const Icon(Icons.stop),
                    label: const Text('Selesai Perjalanan'),
                  )
                : FilledButton.icon(
                    onPressed: _mulaiPerjalanan,
                    icon: const Icon(Icons.play_arrow),
                    label: const Text('Mulai Perjalanan'),
                  ),
          ),
        ],
      ),
    ),
  );
}
