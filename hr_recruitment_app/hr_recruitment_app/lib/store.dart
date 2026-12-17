import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'models.dart';

class Store extends ChangeNotifier {
  final List<Job> jobs = [];
  final List<Candidate> candidates = [];

  String _newId() => DateTime.now().microsecondsSinceEpoch.toString();

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('data');
    if (raw == null) return;
    final data = jsonDecode(raw);
    jobs.addAll((data['jobs'] as List).map((e) => Job.fromJson(e)));
    candidates.addAll((data['candidates'] as List).map((e) => Candidate.fromJson(e)));
  }

  Future<void> _save() async {
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('data', jsonEncode({
      'jobs': jobs.map((e) => e.toJson()).toList(),
      'candidates': candidates.map((e) => e.toJson()).toList(),
    }));
  }

  Future<void> addJob(String title, String department) {
    jobs.add(Job(id: _newId(), title: title, department: department));
    return _save();
  }

  Future<void> toggleJob(Job job) {
    job.open = !job.open;
    return _save();
  }

  /// Also removes the candidates who applied for this job.
  Future<void> deleteJob(Job job) {
    jobs.remove(job);
    candidates.removeWhere((c) => c.jobId == job.id);
    return _save();
  }

  Future<void> addCandidate(String name, String email, String jobId) {
    candidates.add(Candidate(id: _newId(), name: name, email: email, jobId: jobId));
    return _save();
  }

  Future<void> setStage(Candidate c, Stage stage) {
    c.stage = stage;
    return _save();
  }

  Future<void> deleteCandidate(Candidate c) {
    candidates.remove(c);
    return _save();
  }

  String jobTitle(String id) =>
      jobs.where((j) => j.id == id).firstOrNull?.title ?? 'Unknown job';

  int count(Stage s) => candidates.where((c) => c.stage == s).length;
}

extension FirstOrNull<T> on Iterable<T> {
  T? get firstOrNull => isEmpty ? null : first;
}
