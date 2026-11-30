import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'setup.dart';

const kBg = Color(0xFF0A1128);
const kCard = Color(0xFF131C3A);
const kCyan = Color(0xFF22D3EE);
const kPurple = Color(0xFF8B5CF6);
const kMuted = Color(0xFF9AA4C0);

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const SmartLifeApp());
}

class SmartLifeApp extends StatelessWidget {
  const SmartLifeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SMART LIFE',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: kBg,
        useMaterial3: true,
        colorScheme: const ColorScheme.dark(
          primary: kCyan,
          secondary: kPurple,
          surface: kCard,
        ),
        navigationBarTheme: NavigationBarThemeData(
          backgroundColor: kCard,
          indicatorColor: kCyan.withOpacity(0.18),
          labelTextStyle: WidgetStateProperty.all(
              const TextStyle(fontSize: 11, color: kMuted)),
        ),
      ),
      home: const SplashScreen(),
    );
  }
}

// ---------------- Logo ----------------
class Logo extends StatelessWidget {
  final double size;
  const Logo({super.key, this.size = 96});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * 0.28),
        gradient: const LinearGradient(
          colors: [kCyan, kPurple],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(color: kCyan.withOpacity(0.35), blurRadius: 30),
        ],
      ),
      child: Icon(Icons.auto_awesome, size: size * 0.5, color: Colors.white),
    );
  }
}

// ---------------- Splash ----------------
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 900))
    ..forward();

  @override
  void initState() {
    super.initState();
    _go();
  }

  Future<void> _go() async {
    final results = await Future.wait([
      SharedPreferences.getInstance(),
      Future.delayed(const Duration(seconds: 2)),
    ]);
    final prefs = results[0] as SharedPreferences;
    final entered = prefs.getBool('guest_entered') ?? false;
    if (!mounted) return;
    Navigator.of(context).pushReplacement(MaterialPageRoute(
        builder: (_) => entered ? const HomeShell() : const WelcomeScreen()));
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: FadeTransition(
          opacity: _c,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: const [
              Logo(size: 110),
              SizedBox(height: 24),
              Text('SMART LIFE',
                  style: TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 3)),
              SizedBox(height: 8),
              Text('AI-Powered Daily Routine Assistant',
                  style: TextStyle(fontSize: 14, color: kMuted)),
              SizedBox(height: 28),
              Text('Create by সাদাত',
                  style: TextStyle(fontSize: 14, color: kCyan)),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------- Welcome (Guest entry) ----------------
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  Future<void> _enter(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('guest_entered', true);
    if (!context.mounted) return;
    Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const HomeShell()));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            children: [
              const Spacer(),
              const Logo(size: 90),
              const SizedBox(height: 24),
              const Text('SMART LIFE',
                  style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 2)),
              const SizedBox(height: 8),
              const Text('Your Life, Organized by Intelligence.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: kMuted)),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                height: 54,
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: kCyan,
                    foregroundColor: kBg,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16)),
                  ),
                  onPressed: () => _enter(context),
                  icon: const Icon(Icons.person_outline),
                  label: const Text('Continue as Guest',
                      style:
                          TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                ),
              ),
              const SizedBox(height: 14),
              const Text(
                'Your data stays on this phone. No account needed.',
                textAlign: TextAlign.center,
                style: TextStyle(color: kMuted, fontSize: 12),
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }
}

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

// ---------------- Home tab ----------------
class HomeTab extends StatelessWidget {
  final void Function(int) onNavigate;
  const HomeTab({super.key, required this.onNavigate});

  static const _days = [
    'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'
  ];
  static const _months = [
    'January', 'February', 'March', 'April', 'May', 'June', 'July',
    'August', 'September', 'October', 'November', 'December'
  ];

  String get _greeting {
    final h = DateTime.now().hour;
    if (h < 12) return 'Good morning';
    if (h < 17) return 'Good afternoon';
    return 'Good evening';
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final date =
        '${_days[now.weekday - 1]}, ${now.day} ${_months[now.month - 1]} ${now.year}';
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(_greeting,
            style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800)),
        const SizedBox(height: 4),
        Text(date, style: const TextStyle(color: kMuted)),
        const SizedBox(height: 20),
        _card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: const [
                  Text("Today's Progress",
                      style: TextStyle(fontWeight: FontWeight.w700)),
                  Text('0%', style: TextStyle(color: kCyan)),
                ],
              ),
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: const LinearProgressIndicator(
                  value: 0,
                  minHeight: 8,
                  backgroundColor: kBg,
                  color: kCyan,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        const SetupCard(),
        const SizedBox(height: 14),
        _card(
          child: const Row(
            children: [
              Icon(Icons.schedule, color: kCyan),
              SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Next task',
                        style: TextStyle(color: kMuted, fontSize: 12)),
                    Text('Nothing scheduled',
                        style: TextStyle(fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            gradient: LinearGradient(colors: [
              kCyan.withOpacity(0.18),
              kPurple.withOpacity(0.18),
            ]),
            border: Border.all(color: kPurple.withOpacity(0.4)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(children: [
                Icon(Icons.auto_awesome, color: kCyan, size: 18),
                SizedBox(width: 8),
                Text('AI Routine Suggestion',
                    style: TextStyle(fontWeight: FontWeight.w700)),
              ]),
              const SizedBox(height: 8),
              const Text('AI suggestions will appear here after setup (coming soon).',
                  style: TextStyle(color: kMuted)),
              const SizedBox(height: 12),
              Row(children: [
                OutlinedButton(onPressed: null, child: const Text('Edit')),
                const SizedBox(width: 10),
                FilledButton(onPressed: null, child: const Text('Approve')),
              ]),
            ],
          ),
        ),
        const SizedBox(height: 14),
        SizedBox(
          height: 50,
          child: OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: kCyan),
              foregroundColor: kCyan,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14)),
            ),
            onPressed: () => onNavigate(2),
            icon: const Icon(Icons.chat_bubble_outline),
            label: const Text('SMART AI Chat'),
          ),
        ),
        const SizedBox(height: 22),
        const Text('Quick Access',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
        const SizedBox(height: 12),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 1.5,
          children: [
            _quick(Icons.calendar_today_outlined, 'My Routine', () => onNavigate(1)),
            _quick(Icons.school_outlined, 'Study Center', () => _soon(context)),
            _quick(Icons.local_florist_outlined, 'Garden', () => _soon(context)),
            _quick(Icons.bar_chart_rounded, 'My Progress', () => onNavigate(3)),
          ],
        ),
      ],
    );
  }

  void _soon(BuildContext context) {
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Coming in a later phase')));
  }

  Widget _card({required Widget child}) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: kCard,
          borderRadius: BorderRadius.circular(18),
        ),
        child: child,
      );

  Widget _quick(IconData icon, String label, VoidCallback onTap) => InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: kCard,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: kCyan, size: 28),
              const SizedBox(height: 8),
              Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
            ],
          ),
        ),
      );
}

// ---------------- Placeholder tabs ----------------
class PlaceholderTab extends StatelessWidget {
  final IconData icon;
  final String title;
  final String note;
  const PlaceholderTab(
      {super.key, required this.icon, required this.title, required this.note});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 56, color: kCyan),
            const SizedBox(height: 16),
            Text(title,
                style:
                    const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            Text(note,
                textAlign: TextAlign.center,
                style: const TextStyle(color: kMuted)),
          ],
        ),
      ),
    );
  }
}

// ---------------- Settings ----------------
class SettingsTab extends StatelessWidget {
  const SettingsTab({super.key});

  Future<void> _reset(BuildContext context, {required bool deleteAll}) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(deleteAll ? 'Delete all data?' : 'Log out?'),
        content: Text(deleteAll
            ? 'All data on this phone will be permanently erased.'
            : 'You will return to the welcome screen.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel')),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Confirm')),
        ],
      ),
    );
    if (ok != true) return;
    final prefs = await SharedPreferences.getInstance();
    if (deleteAll) {
      await prefs.clear();
    } else {
      await prefs.setBool('guest_entered', false);
    }
    if (!context.mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const WelcomeScreen()),
        (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text('Settings',
            style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800)),
        const SizedBox(height: 16),
        ListTile(
          leading: const Icon(Icons.person_outline, color: kCyan),
          title: const Text('Guest account'),
          subtitle: const Text('Data is stored on this phone only'),
        ),
        ListTile(
          leading: const Icon(Icons.logout, color: kCyan),
          title: const Text('Logout'),
          onTap: () => _reset(context, deleteAll: false),
        ),
        ListTile(
          leading: const Icon(Icons.delete_outline, color: Colors.redAccent),
          title: const Text('Delete all data'),
          onTap: () => _reset(context, deleteAll: true),
        ),
        const SizedBox(height: 20),
        const Center(
          child: Text('SMART LIFE v0.1.0 • Create by সাদাত',
              style: TextStyle(color: kMuted, fontSize: 12)),
        ),
      ],
    );
  }
}
