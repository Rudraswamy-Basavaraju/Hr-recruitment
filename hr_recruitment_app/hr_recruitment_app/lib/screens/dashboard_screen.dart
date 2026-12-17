import 'package:flutter/material.dart';
import '../models.dart';
import '../store.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key, required this.store});
  final Store store;

  Widget _row(String label, int value) =>
      ListTile(title: Text(label), trailing: Text('$value', style: const TextStyle(fontSize: 20)));

  @override
  Widget build(BuildContext context) => ListView(children: [
        _row('Open jobs', store.jobs.where((j) => j.open).length),
        _row('Total candidates', store.candidates.length),
        const Divider(),
        for (final s in Stage.values) _row(s.label, store.count(s)),
      ]);
}
