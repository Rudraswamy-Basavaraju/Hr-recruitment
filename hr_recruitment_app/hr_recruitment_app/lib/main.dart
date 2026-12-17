import 'package:flutter/material.dart';
import 'store.dart';
import 'screens/dashboard_screen.dart';
import 'screens/jobs_screen.dart';
import 'screens/candidates_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final store = Store();
  await store.load();
  runApp(HrApp(store: store));
}

class HrApp extends StatelessWidget {
  const HrApp({super.key, required this.store});
  final Store store;

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'HR Recruitment',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(colorSchemeSeed: const Color(0xFF1F5C73)),
        darkTheme: ThemeData(
            colorSchemeSeed: const Color(0xFF1F5C73),
            brightness: Brightness.dark),
        home: Home(store: store),
      );
}

class Home extends StatefulWidget {
  const Home({super.key, required this.store});
  final Store store;
  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  int tab = 0;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: widget.store,
        builder: (context, _) => Scaffold(
          appBar: AppBar(
              title: Text(const ['Dashboard', 'Jobs', 'Candidates'][tab])),
          body: [
            DashboardScreen(store: widget.store),
            JobsScreen(store: widget.store),
            CandidatesScreen(store: widget.store),
          ][tab],
          floatingActionButton: tab == 0
              ? null
              : FloatingActionButton.extended(
                  onPressed: () => tab == 1
                      ? addJob(context, widget.store)
                      : addCandidate(context, widget.store),
                  icon: const Icon(Icons.add),
                  label: Text(tab == 1 ? 'Add job' : 'Add candidate'),
                ),
          bottomNavigationBar: NavigationBar(
            selectedIndex: tab,
            onDestinationSelected: (i) => setState(() => tab = i),
            destinations: const [
              NavigationDestination(
                  icon: Icon(Icons.dashboard), label: 'Dashboard'),
              NavigationDestination(icon: Icon(Icons.work), label: 'Jobs'),
              NavigationDestination(
                  icon: Icon(Icons.people), label: 'Candidates'),
            ],
          ),
        ),
      );
}
