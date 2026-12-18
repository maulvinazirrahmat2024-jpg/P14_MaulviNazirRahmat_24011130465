import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../data/trip_repository.dart';
import '../services/location_service.dart';

class TripHistoryPage extends StatelessWidget {
  const TripHistoryPage({super.key});
  @override
  Widget build(BuildContext context) {
    final trips = TripRepository().all();
    final fmt = DateFormat('dd/MM/yyyy HH:mm');
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Riwayat Perjalanan'),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 16),
            child: Center(
              child: Text(
                'Hive',
                style: TextStyle(
                  fontFamily: 'monospace',
                  color: Color(0xFF454652),
                ),
              ),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Ringkasan perjalanan dinas yang tersimpan secara lokal di perangkat.',
            style: TextStyle(color: Color(0xFF454652)),
          ),
          const SizedBox(height: 16),
          if (trips.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(32),
                child: Center(child: Text('Belum ada perjalanan')),
              ),
            )
          else
            Card(
              margin: EdgeInsets.zero,
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  for (var i = 0; i < trips.length; i++) ...[
                    if (i > 0) const Divider(height: 1),
                    Builder(
                      builder: (_) {
                        final t = trips[i];
                        return Padding(
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                width: 40,
                                height: 40,
                                decoration: const BoxDecoration(
                                  color: Color(0xFFCACFFC),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.route,
                                  size: 20,
                                  color: Color(0xFF13183C),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      t.destination,
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      fmt.format(t.start),
                                      style: const TextStyle(
                                        fontFamily: 'monospace',
                                        color: Color(0xFF454652),
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '${t.startAddress} → ${t.endAddress}',
                                      style: const TextStyle(
                                        fontSize: 14,
                                        color: Color(0xFF454652),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 12),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    LocationService.formatDistance(
                                      t.distanceMeters,
                                    ),
                                    style: const TextStyle(
                                      fontFamily: 'monospace',
                                      color: Color(0xFF1E3093),
                                    ),
                                  ),
                                  Text(
                                    '${t.duration.inMinutes} menit',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: Color(0xFF454652),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ],
                ],
              ),
            ),
        ],
      ),
    );
  }
}
