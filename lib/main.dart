import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_overlay_window/flutter_overlay_window.dart';

const MethodChannel captureChannel =
    MethodChannel('royal_vision/capture');

const EventChannel frameChannel =
    EventChannel('royal_vision/frames');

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
  String status = 'Ready';
  bool loading = false;
  bool capturing = false;

  int frameCount = 0;
  DateTime? lastFrameUpdate;
  StreamSubscription<dynamic>? frameSubscription;

  @override
  void initState() {
    super.initState();
    listenToFrames();
  }

  void listenToFrames() {
    frameSubscription = frameChannel.receiveBroadcastStream().listen(
      (event) {
        if (!mounted) return;

        setState(() {
          frameCount = (event as num).toInt();
          lastFrameUpdate = DateTime.now();
        });
      },
      onError: (error) {
        if (!mounted) return;
        setState(() {
          status = 'Frame stream error: $error';
        });
      },
    );
  }

  Future<void> startFloating() async {
    setState(() {
      loading = true;
      status = 'Checking overlay permission...';
    });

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
        overlayContent: 'Vision analysis window',
      );

      setState(() => status = 'Floating window started');
    } catch (e) {
      setState(() => status = 'Overlay error: $e');
    } finally {
      setState(() => loading = false);
    }
  }

  Future<void> startCapture() async {
    setState(() {
      loading = true;
      status = 'Requesting screen capture...';
    });

    try {
      final result =
          await captureChannel.invokeMethod('startCapture');

      if (!mounted) return;

      setState(() {
        capturing = true;
        status = result?.toString() ?? 'Capture started';
      });
    } on MissingPluginException {
      setState(() {
        status = 'Native Android capture module not installed yet';
      });
    } on PlatformException catch (e) {
      setState(() => status = 'Capture error: ${e.message}');
    } catch (e) {
      setState(() => status = 'Error: $e');
    } finally {
      if (mounted) {
        setState(() => loading = false);
      }
    }
  }

  Future<void> stopCapture() async {
    try {
      await captureChannel.invokeMethod('stopCapture');

      if (!mounted) return;

      setState(() {
        capturing = false;
        status = 'Screen capture stopped';
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => status = 'Capture module error: $e');
    }
  }

  Future<void> stopFloating() async {
    await FlutterOverlayWindow.closeOverlay();
    if (!mounted) return;
    setState(() => status = 'Floating window closed');
  }

  @override
  void dispose() {
    frameSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const gold = Color(0xFFFFC247);

    return Scaffold(
      backgroundColor: const Color(0xFF10131B),
      appBar: AppBar(
        backgroundColor: const Color(0xFF191E29),
        title: const Text(
          'ROYAL ROULETTE',
          style: TextStyle(color: gold),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 20),
            const Icon(Icons.radar, size: 75, color: gold),
            const SizedBox(height: 12),
            const Text(
              'VISION AI 3.0',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 29,
                fontWeight: FontWeight.bold,
                color: gold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Evolution Auto Speed Roulette',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white70),
            ),
            const SizedBox(height: 28),

            ElevatedButton.icon(
              onPressed: loading ? null : startFloating,
              icon: const Icon(Icons.open_in_new),
              label: const Text('START FLOATING AI'),
              style: ElevatedButton.styleFrom(
                backgroundColor: gold,
                foregroundColor: Colors.black,
                padding: const EdgeInsets.all(18),
              ),
            ),

            const SizedBox(height: 12),

            ElevatedButton.icon(
              onPressed: loading ? null : startCapture,
              icon: const Icon(Icons.screen_share),
              label: const Text('START LIVE SCREEN CAPTURE'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF26364A),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.all(18),
              ),
            ),

            const SizedBox(height: 12),

            OutlinedButton.icon(
              onPressed: stopCapture,
              icon: const Icon(Icons.stop_circle),
              label: const Text('STOP SCREEN CAPTURE'),
            ),

            const SizedBox(height: 12),

            OutlinedButton.icon(
              onPressed: stopFloating,
              icon: const Icon(Icons.close),
              label: const Text('CLOSE FLOATING WINDOW'),
            ),

            const SizedBox(height: 25),

            _panel(
              'SYSTEM STATUS',
              status,
              capturing ? 'Capture: Active' : 'Capture: Not connected',
            ),

            const SizedBox(height: 16),

            _panel(
              'LIVE FRAME COUNTER',
              'Total Frames Received: $frameCount',
              lastFrameUpdate == null
                  ? 'Last Frame Update: Waiting'
                  : 'Last Frame Update: ${lastFrameUpdate!.toLocal()}',
            ),

            const SizedBox(height: 16),

            _panel(
              'VISION ANALYSIS',
              'Wheel detection: Awaiting analysis',
              'Ball tracking: Awaiting analysis',
            ),

            const SizedBox(height: 20),

            const Text(
              'Experimental analysis only. No guaranteed roulette outcome.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white54, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  Widget _panel(String title, String first, String second) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFF1B2433),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF39465A)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: Color(0xFFFFC247),
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          Text(first),
          const SizedBox(height: 8),
          Text(second, style: const TextStyle(color: Colors.white70)),
        ],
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
              'ROYAL VISION AI 3.0',
              style: TextStyle(
                color: Color(0xFFFFC247),
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            SizedBox(height: 12),
            Icon(Icons.radar, color: Color(0xFFFFC247), size: 35),
            SizedBox(height: 8),
            Text('VISION ANALYSIS'),
            Text(
              'Waiting for screen capture',
              style: TextStyle(color: Colors.white60, fontSize: 11),
            ),
          ],
        ),
      ),
    );
  }
}
