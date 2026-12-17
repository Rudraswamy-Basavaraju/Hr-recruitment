import 'package:flutter/material.dart';
import '../store.dart';

class JobsScreen extends StatelessWidget {
  const JobsScreen({super.key, required this.store});
  final Store store;

  @override
  Widget build(BuildContext context) {
    if (store.jobs.isEmpty) {
      return const Center(child: Text('No jobs yet. Tap "Add job" to create one.'));
    }
    return ListView(padding: const EdgeInsets.only(bottom: 88), children: [
      for (final job in store.jobs)
        ListTile(
          title: Text(job.title),
          subtitle: Text('${job.department}, ${job.open ? 'open' : 'closed'}'),
          trailing: PopupMenuButton<String>(
            onSelected: (v) => v == 'toggle' ? store.toggleJob(job) : store.deleteJob(job),
            itemBuilder: (_) => [
              PopupMenuItem(value: 'toggle', child: Text(job.open ? 'Close job' : 'Reopen job')),
              const PopupMenuItem(value: 'delete', child: Text('Delete job and its candidates')),
            ],
          ),
        ),
    ]);
  }
}

Future<void> addJob(BuildContext context, Store store) async {
  final form = GlobalKey<FormState>();
  var title = '', department = '';
  String? required(String? v) => v == null || v.trim().isEmpty ? 'Required' : null;

  await showDialog(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Add job'),
      content: Form(
        key: form,
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          TextFormField(
              decoration: const InputDecoration(labelText: 'Job title'),
              validator: required,
              onSaved: (v) => title = v!.trim()),
          TextFormField(
              decoration: const InputDecoration(labelText: 'Department'),
              validator: required,
              onSaved: (v) => department = v!.trim()),
        ]),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        FilledButton(
          onPressed: () {
            if (!form.currentState!.validate()) return;
            form.currentState!.save();
            store.addJob(title, department);
            Navigator.pop(context);
          },
          child: const Text('Add job'),
        ),
      ],
    ),
  );
}
