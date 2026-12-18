import 'package:flutter/material.dart';

import '../data/db_helper.dart';
import 'employee_qr_page.dart';

class EmployeeListPage extends StatelessWidget {
  const EmployeeListPage({super.key});
  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: DbHelper.instance.employees(),
      builder: (context, snap) {
        if (!snap.hasData)
          return const Center(child: CircularProgressIndicator());
        final list = snap.data!;
        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: list.length,
          separatorBuilder: (_, __) => const SizedBox(height: 10),
          itemBuilder: (_, i) {
            final e = list[i];
            return Card(
              margin: EdgeInsets.zero,
              child: ListTile(
                contentPadding: const EdgeInsets.all(12),
                leading: CircleAvatar(
                  backgroundColor: const Color(0xFFCACFFC),
                  child: Text(
                    e.name[0],
                    style: const TextStyle(
                      color: Color(0xFF13183C),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                title: Text(
                  e.name,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Text('${e.code} · ${e.department}'),
                trailing: const Icon(Icons.qr_code_2),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => EmployeeQrPage(employee: e),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
