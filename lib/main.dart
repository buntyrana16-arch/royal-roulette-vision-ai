import 'package:flutter/material.dart';
import 'package:flutter_overlay_window/flutter_overlay_window.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const RoyalVisionApp());
}

@pragma('vm:entry-point')
void overlayMain() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MaterialApp(
    debugShowCheckedModeBanner: false,
    home: RoyalFloatingWindow(),
  ));
}

class RoyalVisionApp extends StatelessWidget {
  const RoyalVisionApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Royal Roulette Vision AI',
      theme: ThemeData.dark(),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String status = 'Floating window not started';
  bool loading = false;

  Future<void> startFloating() async {
    setState(() => loading = true);

    try {
      bool permission =
          await FlutterOverlayWindow.isPermissionGranted() ?? false;

      if (!permission) {
        permission =
            await FlutterOverlayWindow.requestPermission() ?? false;
      }

      if (!permission) {
        setState(() => status = 'Overlay permission denied');
        return;
      }

      await FlutterOverlayWindow.showOverlay(
        height: 190,
        width: 280,
        enableDrag: true,
        overlayTitle: 'Royal Vision AI',
        overlayContent: 'Floating analysis window',
      );

      setState(() => status = 'Floating window started');
    } catch (e) {
      setState(() => status = 'Error: $e');
    } finally {
      setState(() => loading = false);
    }
  }

  Future<void> stopFloating() async {
    await FlutterOverlayWindow.closeOverlay();
    setState(() => status = 'Floating window closed');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF10131B),
      appBar: AppBar(
        backgroundColor: const Color(0xFF191E29),
        title: const Text(
          'ROYAL ROULETTE',
          style: TextStyle(color: Color(0xFFFFC247)),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 35),
            const Icon(Icons.radar,
                size: 75, color: Color(0xFFFFC247)),
            const SizedBox(height: 15),
            const Text(
              'VISION AI 2.0',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Color(0xFFFFC247),
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'Evolution Auto Speed Roulette',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white70),
            ),
            const SizedBox(height: 40),
            ElevatedButton.icon(
              onPressed: loading ? null : startFloating,
              icon: const Icon(Icons.open_in_new),
              label: const Text('START FLOATING AI'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFFC247),
                foregroundColor: Colors.black,
                padding: const EdgeInsets.all(18),
              ),
            ),
            const SizedBox(height: 15),
            OutlinedButton.icon(
              onPressed: stopFloating,
              icon: const Icon(Icons.close),
              label: const Text('CLOSE FLOATING WINDOW'),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.all(16),
              ),
            ),
            const SizedBox(height: 25),
            Text(
              status,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white70),
            ),
            const Spacer(),
            const Text(
              'Floating display prototype. Live screen capture '
              'and ball tracking are not connected yet.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white54, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}

class RoyalFloatingWindow extends StatelessWidget {
  const RoyalFloatingWindow({super.key});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF191E29),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFFFFC247)),
        ),
        padding: const EdgeInsets.all(12),
        child: const Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'ROYAL VISION AI',
              style: TextStyle(
                color: Color(0xFFFFC247),
                fontWeight: FontWeight.bold,
                fontSize: 17,
              ),
            ),
            SizedBox(height: 12),
            Icon(Icons.radar, color: Color(0xFFFFC247), size: 35),
            SizedBox(height: 8),
            Text('FLOATING WINDOW ACTIVE'),
            SizedBox(height: 5),
            Text(
              'Awaiting screen analysis',
              style: TextStyle(color: Colors.white60, fontSize: 11),
            ),
          ],
        ),
      ),
    );
  }
}
