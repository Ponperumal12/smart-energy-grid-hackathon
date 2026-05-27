import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:provider/provider.dart';
import 'screens/main_layout.dart';
import 'providers/energy_data.dart';

// ─── Boot future ─────────────────────────────────────────────────────────────
/// Runs all async initialisation steps.  Never throws — all errors are caught
/// so the app always reaches [EcoWattApp] and can show a meaningful UI.
Future<void> _bootApp() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Catch Flutter framework errors and print them instead of silently dying
  FlutterError.onError = (FlutterErrorDetails details) {
    FlutterError.presentError(details);
    if (kDebugMode) debugPrint('Flutter error: ${details.exceptionAsString()}');
  };

  // Load .env — wrapped in try/catch so a missing asset on web never crashes
  try {
    await dotenv.load(fileName: '.env');
  } catch (e) {
    if (kDebugMode) {
      debugPrint('[EcoWatt] .env not loaded ($e). Twilio SMS will be disabled.');
    }
    // App continues normally; TwilioService will report a config error at call time
  }
}

// ─── Entry point ────────────────────────────────────────────────────────────
Future<void> main() async {
  // Run the boot sequence before handing off to runApp
  final bootFuture = _bootApp();

  runApp(
    ChangeNotifierProvider(
      create: (_) => EnergyData(),
      child: EcoWattApp(bootFuture: bootFuture),
    ),
  );
}

// ─── Root widget ─────────────────────────────────────────────────────────────
class EcoWattApp extends StatelessWidget {
  final Future<void> bootFuture;
  const EcoWattApp({super.key, required this.bootFuture});

  // ── Shared theme ──────────────────────────────────────────────────────────
  static final ThemeData _theme = ThemeData(
    useMaterial3: true,
    // Explicit seed — never falls back to system colour on web
    colorScheme: ColorScheme.fromSeed(
      seedColor: const Color(0xFF22C55E),
      brightness: Brightness.light,
    ),
    primaryColor: const Color(0xFF22C55E),
    scaffoldBackgroundColor: const Color(0xFFF8FAFC),
    // Typed text styles so no null-theme issues on web
    textTheme: const TextTheme(
      headlineLarge:  TextStyle(fontWeight: FontWeight.bold, fontSize: 32, color: Color(0xFF1E293B)),
      headlineMedium: TextStyle(fontWeight: FontWeight.bold, fontSize: 24, color: Color(0xFF1E293B)),
      headlineSmall:  TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Color(0xFF334155)),
      bodyLarge:      TextStyle(fontSize: 16, color: Color(0xFF475569)),
      bodyMedium:     TextStyle(fontSize: 14, color: Color(0xFF64748B)),
    ),
  );

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Eco-Pulse 2.0',
      debugShowCheckedModeBanner: false,
      theme: _theme,
      // ── Boot gate: show LoadingScreen until _bootApp() completes ──────────
      home: FutureBuilder<void>(
        future: bootFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const _LoadingScreen();
          }
          if (snapshot.hasError) {
            // Boot error (should never happen now, but safety net)
            return _ErrorScreen(error: snapshot.error.toString());
          }
          return const MainLayout();
        },
      ),
    );
  }
}

// ─── Loading screen shown during boot ────────────────────────────────────────
class _LoadingScreen extends StatefulWidget {
  const _LoadingScreen();

  @override
  State<_LoadingScreen> createState() => _LoadingScreenState();
}

class _LoadingScreenState extends State<_LoadingScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF052C22), // darkEmerald
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // ── Pulsing logo ────────────────────────────────────────────────
            FadeTransition(
              opacity: Tween<double>(begin: 0.5, end: 1.0).animate(
                CurvedAnimation(parent: _pulse, curve: Curves.easeInOut),
              ),
              child: Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFF00FF88).withAlpha(30),
                  border: Border.all(color: const Color(0xFF00FF88), width: 2),
                ),
                child: const Icon(Icons.eco, color: Color(0xFF00FF88), size: 40),
              ),
            ),
            const SizedBox(height: 32),
            // ── App name ────────────────────────────────────────────────────
            const Text(
              'Eco-Pulse 2.0',
              style: TextStyle(
                color: Colors.white,
                fontSize: 28,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.2,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Initialising Neural Systems…',
              style: TextStyle(color: Color(0xFF00FF88), fontSize: 13),
            ),
            const SizedBox(height: 40),
            // ── Progress bar ────────────────────────────────────────────────
            SizedBox(
              width: 200,
              child: LinearProgressIndicator(
                backgroundColor: const Color(0xFF00FF88).withAlpha(40),
                valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF00FF88)),
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Error screen (safety net for unhandled boot errors) ─────────────────────
class _ErrorScreen extends StatelessWidget {
  final String error;
  const _ErrorScreen({required this.error});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF052C22),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, color: Colors.redAccent, size: 56),
              const SizedBox(height: 24),
              const Text(
                'Failed to Start Eco-Pulse',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                error,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white54, fontSize: 13),
              ),
              const SizedBox(height: 32),
              ElevatedButton.icon(
                onPressed: () {
                  // Restart by reloading the web page
                  if (kIsWeb) {
                    // ignore: avoid_web_libraries_in_flutter
                    // Soft-reload via URL reassignment (web-safe, no dart:html)
                    // In a real app you'd use url_launcher or html.window.location.reload()
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF00FF88),
                  foregroundColor: const Color(0xFF052C22),
                ),
                icon: const Icon(Icons.refresh),
                label: const Text('Retry', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
