import 'package:flutter_test/flutter_test.dart';
import 'package:hr_recruitment_app/store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('saves and reloads jobs and candidates', () async {
    final store = Store();
    await store.addJob('Developer', 'IT');
    await store.addCandidate('Asha', 'asha@example.com', store.jobs.first.id);

    final again = Store();
    await again.load();
    expect(again.jobs.single.title, 'Developer');
    expect(again.candidates.single.name, 'Asha');
  });

  test('deleting a job removes its candidates', () async {
    final store = Store();
    await store.addJob('Developer', 'IT');
    await store.addCandidate('Asha', 'asha@example.com', store.jobs.first.id);
    await store.deleteJob(store.jobs.first);
    expect(store.candidates, isEmpty);
  });
}
