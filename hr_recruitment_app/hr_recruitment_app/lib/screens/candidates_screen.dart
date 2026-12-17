import 'package:flutter/material.dart';
import '../models.dart';
import '../store.dart';

class CandidatesScreen extends StatefulWidget {
  const CandidatesScreen({super.key, required this.store});
  final Store store;
  @override
  State<CandidatesScreen> createState() => _CandidatesScreenState();
}

class _CandidatesScreenState extends State<CandidatesScreen> {
  String query = '';

  @override
  Widget build(BuildContext context) {
    final store = widget.store;
    final list = store.candidates
        .where((c) => '${c.name} ${c.email} ${store.jobTitle(c.jobId)}'
            .toLowerCase()
            .contains(query.toLowerCase()))
        .toList();

    return Column(children: [
      Padding(
        padding: const EdgeInsets.all(12),
        child: TextField(
          decoration: const InputDecoration(
              hintText: 'Search name, email or job', prefixIcon: Icon(Icons.search)),
          onChanged: (v) => setState(() => query = v),
        ),
      ),
      Expanded(
        child: list.isEmpty
            ? const Center(child: Text('No candidates to show.'))
            : ListView(padding: const EdgeInsets.only(bottom: 88), children: [
                for (final c in list)
                  ListTile(
                    key: ValueKey(c.id),
                    title: Text(c.name),
                    subtitle: Text('${store.jobTitle(c.jobId)}\n${c.email}'),
                    isThreeLine: true,
                    onLongPress: () => store.deleteCandidate(c),
                    trailing: DropdownButton<Stage>(
                      value: c.stage,
                      onChanged: (s) => store.setStage(c, s!),
                      items: [
                        for (final s in Stage.values)
                          DropdownMenuItem(value: s, child: Text(s.label)),
                      ],
                    ),
                  ),
              ]),
      ),
    ]);
  }
}

Future<void> addCandidate(BuildContext context, Store store) async {
  final openJobs = store.jobs.where((j) => j.open).toList();
  if (openJobs.isEmpty) {
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Add an open job first.')));
    return;
  }
  final form = GlobalKey<FormState>();
  var name = '', email = '', jobId = openJobs.first.id;

  await showDialog(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Add candidate'),
      content: Form(
        key: form,
        child: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            TextFormField(
                decoration: const InputDecoration(labelText: 'Name'),
                validator: (v) => v!.trim().isEmpty ? 'Enter a name' : null,
                onSaved: (v) => name = v!.trim()),
            TextFormField(
                decoration: const InputDecoration(labelText: 'Email'),
                keyboardType: TextInputType.emailAddress,
                validator: (v) => RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(v!.trim())
                    ? null
                    : 'Enter a valid email',
                onSaved: (v) => email = v!.trim()),
            DropdownButtonFormField<String>(
              value: jobId,
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'Job'),
              items: [
                for (final j in openJobs) DropdownMenuItem(value: j.id, child: Text(j.title)),
              ],
              onChanged: (v) => jobId = v!,
            ),
          ]),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        FilledButton(
          onPressed: () {
            if (!form.currentState!.validate()) return;
            form.currentState!.save();
            store.addCandidate(name, email, jobId);
            Navigator.pop(context);
          },
          child: const Text('Add candidate'),
        ),
      ],
    ),
  );
}
