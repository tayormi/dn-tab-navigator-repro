import 'package:dartnative/dartnative.dart';

import 'dartnative_plugin_registrant.dart';

// Repro: a push onto a tab's Navigator while the previous screen is still
// sliding out (pop transition in flight) makes that tab lose its first
// screen. The tab goes blank except for the tab bar, and stays blank.
//
// Steps: on the "Home" tab tap "Open details", then on Details tap
// "Back, then push again in 300 ms". Expected: Details slides back in over
// Home. Actual: the Home tab is blank (only the tab bar is drawn).
// "... in 1000 ms" does the same thing after the pop has finished and
// works as expected.

void main() {
  DartNativePluginRegistrant.registerAll();
  runApp(const ReproApp());
}

class ReproApp extends StatefulWidget {
  const ReproApp({super.key});

  @override
  State<ReproApp> createState() => _ReproAppState();
}

class _ReproAppState extends State<ReproApp> {
  final _navs = [GlobalKey<NavigatorState>(), GlobalKey<NavigatorState>()];
  int _tab = 0;

  Widget _tabStack(int i, String title) => Navigator(
        key: _navs[i],
        onGenerateRoute: (_) => PageRoute<void>(
          settings: '/',
          builder: (_) => RootScreen(title: title, navigator: _navs[i]),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      brightness: Brightness.light,
      backgroundColor: const Color(0xFFFFFFFF),
      body: IndexedStack(
        index: _tab,
        children: [_tabStack(0, 'Home'), _tabStack(1, 'Other')],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _tab,
        onTap: (i) => setState(() => _tab = i),
        items: const [
          BottomNavigationBarItem(label: 'Home', icon: Icon(CupertinoIcons.house)),
          BottomNavigationBarItem(label: 'Other', icon: Icon(CupertinoIcons.star)),
        ],
      ),
    );
  }
}

class RootScreen extends StatelessWidget {
  const RootScreen({super.key, required this.title, required this.navigator});

  final String title;
  final GlobalKey<NavigatorState> navigator;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFFE8F0FF),
      alignment: Alignment.center,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Semantics(identifier: 'root-title', child: Text('$title (first screen)', style: const TextStyle(fontSize: 22))),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: () => openDetails(navigator),
            child: const Text('Open details'),
          ),
        ],
      ),
    );
  }
}

void openDetails(GlobalKey<NavigatorState> navigator) {
  navigator.currentState!.push<void>(
    PageRoute<void>(
      settings: '/details',
      builder: (_) => DetailsScreen(navigator: navigator),
    ),
  );
}

class DetailsScreen extends StatelessWidget {
  const DetailsScreen({super.key, required this.navigator});

  final GlobalKey<NavigatorState> navigator;

  /// Pops this screen, then pushes Details again after [delay].
  void _backThenPush(Duration delay) {
    navigator.currentState!.pop();
    Future<void>.delayed(delay, () => openDetails(navigator));
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFFFFF4E0),
      alignment: Alignment.center,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Semantics(identifier: 'details-title', child: const Text('Details', style: TextStyle(fontSize: 22))),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: () => _backThenPush(const Duration(milliseconds: 300)),
            child: const Text('Back, then push again in 300 ms (bug)'),
          ),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: () => _backThenPush(const Duration(milliseconds: 1000)),
            child: const Text('Back, then push again in 1000 ms (works)'),
          ),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: () => navigator.currentState!.pop(),
            child: const Text('Back'),
          ),
        ],
      ),
    );
  }
}
