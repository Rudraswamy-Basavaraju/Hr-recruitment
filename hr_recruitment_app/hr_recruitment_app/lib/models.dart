enum Stage { applied, screening, interview, offer, hired, rejected }

extension StageLabel on Stage {
  String get label => name[0].toUpperCase() + name.substring(1);
}

class Job {
  Job({required this.id, required this.title, required this.department, this.open = true});
  final String id, title, department;
  bool open;

  Map<String, dynamic> toJson() =>
      {'id': id, 'title': title, 'department': department, 'open': open};

  factory Job.fromJson(Map<String, dynamic> j) => Job(
      id: j['id'], title: j['title'], department: j['department'], open: j['open']);
}

class Candidate {
  Candidate({required this.id, required this.name, required this.email, required this.jobId, this.stage = Stage.applied});
  final String id, name, email, jobId;
  Stage stage;

  Map<String, dynamic> toJson() =>
      {'id': id, 'name': name, 'email': email, 'jobId': jobId, 'stage': stage.name};

  factory Candidate.fromJson(Map<String, dynamic> j) => Candidate(
      id: j['id'],
      name: j['name'],
      email: j['email'],
      jobId: j['jobId'],
      stage: Stage.values.byName(j['stage']));
}
