// ---------------- Home shell with 5 tabs ----------------
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});
  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _i = 0;

  static const _titles = [
    'Home',
    'My Routine',
    'AI Assistant',
    'My Progress',
    'Settings'
  ];

  void _goTo(int i) => setState(() => _i = i);

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      HomeTab(onNavigate: _goTo),
      const PlaceholderTab(
          icon: Icons.calendar_today_outlined,
          title: 'My Routine',
          note: 'Routine generation comes in a later phase.'),
      const PlaceholderTab(
          icon: Icons.auto_awesome,
          title: 'AI Assistant',
          note: 'AI chat will be added in Phase 9.'),
      const PlaceholderTab(
          icon: Icons.bar_chart_rounded,
          title: 'My Progress',
          note: 'Progress reports will appear here once you have routine data.'),
      const SettingsTab(),
    ];
    return PopScope(
      canPop: _i == 0,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) _goTo(0);
      },
      child: Scaffold(
        appBar: _i == 0
            ? null
            : AppBar(
                backgroundColor: kBg,
                elevation: 0,
                leading: IconButton(
                  icon: const Icon(Icons.arrow_back),
                  onPressed: () => _goTo(0),
                ),
                title: Text(_titles[_i]),
              ),
        body: SafeArea(child: pages[_i]),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _i,
          onDestinationSelected: _goTo,
          destinations: const [
            NavigationDestination(
                icon: Icon(Icons.home_outlined), label: 'Home'),
            NavigationDestination(
                icon: Icon(Icons.calendar_today_outlined), label: 'My Routine'),
            NavigationDestination(
                icon: Icon(Icons.auto_awesome), label: 'AI Assistant'),
            NavigationDestination(
                icon: Icon(Icons.bar_chart_rounded), label: 'My Progress'),
            NavigationDestination(
                icon: Icon(Icons.settings_outlined), label: 'Settings'),
          ],
        ),
      ),
    );
  }
}
