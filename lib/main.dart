
import 'package:flutter/material.dart';

void main() {
  runApp(const RoyalVisionApp());
}

class RoyalVisionApp extends StatelessWidget {
  const RoyalVisionApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Royal Roulette Vision AI',
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF10131B),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFFFC247),
          brightness: Brightness.dark,
        ),
      ),
      home: const VisionHome(),
    );
  }
}

class VisionHome extends StatefulWidget {
  const VisionHome({super.key});

  @override
  State<VisionHome> createState() => _VisionHomeState();
}

class _VisionHomeState extends State<VisionHome> {
  final TextEditingController numberController =
      TextEditingController();

  final List<int> results = [];
  bool tracking = false;

  static const List<int> redNumbers = [
    1, 3, 5, 7, 9, 12, 14, 16, 18,
    19, 21, 23, 25, 27, 30, 32, 34, 36
  ];

  void addResult() {
    final number = int.tryParse(numberController.text);

    if (number == null || number < 0 || number > 36) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a number from 0 to 36')),
      );
      return;
    }

    setState(() {
      results.insert(0, number);
      numberController.clear();
    });
  }

  Color numberColor(int number) {
    if (number == 0) return const Color(0xFF159B65);
    return redNumbers.contains(number)
        ? const Color(0xFFE44747)
        : const Color(0xFF292D38);
  }

  @override
  void dispose() {
    numberController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF191E29),
        title: const Text(
          'ROYAL ROULETTE',
          style: TextStyle(
            color: Color(0xFFFFC247),
            fontWeight: FontWeight.bold,
            letterSpacing: 1.5,
          ),
        ),
        actions: const [
          Padding(
            padding: EdgeInsets.all(16),
            child: Icon(Icons.auto_awesome,
                color: Color(0xFFFFC247)),
          )
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Text(
              'VISION AI',
              style: TextStyle(
                fontSize: 27,
                fontWeight: FontWeight.bold,
                color: Color(0xFFFFC247),
              ),
            ),
            const SizedBox(height: 5),
            const Text(
              'Evolution Auto Speed Roulette • European 0–36',
              style: TextStyle(color: Colors.white60),
            ),
            const SizedBox(height: 20),

            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: const Color(0xFF1B2230),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: const Color(0xFFFFC247).withOpacity(0.4),
                ),
              ),
              child: Column(
                children: [
                  const Icon(
                    Icons.radar,
                    size: 58,
                    color: Color(0xFFFFC247),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'LIVE VISION TRACKING',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    tracking
                        ? 'Tracking mode selected'
                        : 'Screen capture not connected',
                    style: const TextStyle(color: Colors.white60),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        setState(() {
                          tracking = !tracking;
                        });
                      },
                      icon: Icon(
                        tracking ? Icons.stop : Icons.play_arrow,
                      ),
                      label: Text(
                        tracking
                            ? 'STOP TRACKING'
                            : 'START TRACKING',
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFFFC247),
                        foregroundColor: Colors.black,
                        padding: const EdgeInsets.all(15),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Prototype only: this button does not yet capture '
                    'the casino screen or track the ball.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.white54,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            const Text(
              'ANALYSIS PANEL',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFFFFC247),
              ),
            ),
            const SizedBox(height: 12),

            Row(
              children: [
                Expanded(
                  child: infoCard(
                    'GAME',
                    'European',
                    Icons.casino,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: infoCard(
                    'NUMBERS',
                    '0 – 36',
                    Icons.grid_view,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF1B2230),
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'PREDICTION STATUS',
                    style: TextStyle(
                      color: Color(0xFFFFC247),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 12),
                  Text('Potential number: Not available'),
                  SizedBox(height: 8),
                  Text('Confidence: Not calculated'),
                  SizedBox(height: 8),
                  Text('Ball tracking: Awaiting screen capture'),
                ],
              ),
            ),

            const SizedBox(height: 22),

            const Text(
              'MANUAL RESULT HISTORY',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFFFFC247),
              ),
            ),
            const SizedBox(height: 10),

            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: numberController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      hintText: 'Enter result (0–36)',
                      filled: true,
                      fillColor: const Color(0xFF1B2230),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                ElevatedButton(
                  onPressed: addResult,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFFC247),
                    foregroundColor: Colors.black,
                    padding: const EdgeInsets.all(17),
                  ),
                  child: const Text('ADD'),
                ),
              ],
            ),

            const SizedBox(height: 14),

            if (results.isEmpty)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(20),
                  child: Text(
                    'No results recorded yet',
                    style: TextStyle(color: Colors.white54),
                  ),
                ),
              )
            else
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: results.map((number) {
                  return CircleAvatar(
                    backgroundColor: numberColor(number),
                    child: Text(
                      '$number',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  );
                }).toList(),
              ),

            const SizedBox(height: 25),
            const Center(
              child: Text(
                'ROYAL VISION AI • VERSION 1.0',
                style: TextStyle(
                  color: Colors.white38,
                  letterSpacing: 1.2,
                  fontSize: 11,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget infoCard(String title, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: const Color(0xFF1B2230),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        children: [
          Icon(icon, color: const Color(0xFFFFC247), size: 28),
          const SizedBox(height: 8),
          Text(title, style: const TextStyle(color: Colors.white54)),
          const SizedBox(height: 5),
          Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }
}
