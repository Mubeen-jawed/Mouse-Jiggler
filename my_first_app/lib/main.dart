import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'brightness_helper.dart';
import 'package:vibration/vibration.dart';

void main() {
  runApp(const MouseJigglerApp());
}

class MouseJigglerApp extends StatelessWidget {
  const MouseJigglerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(),
      home: const StarterPage(),
    );
  }
}

/// Starter Page
class StarterPage extends StatefulWidget {
  const StarterPage({super.key});

  @override
  State<StarterPage> createState() => _StarterPageState();
}

class _StarterPageState extends State<StarterPage> {
  double brightnessLevel = 1.0;
  int vibrationDuration = 4000;
  int timeBetweenAnimations = 300000; // 5 min default

  void _openSettings() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => SettingsPage(
          brightness: brightnessLevel,
          vibration: vibrationDuration,
          interval: timeBetweenAnimations,
        ),
      ),
    );

    if (result != null) {
      setState(() {
        brightnessLevel = result['brightness'];
        vibrationDuration = result['vibration'];
        timeBetweenAnimations = result['interval'];
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        color: Colors.black,
        child: Column(
          children: [
            const SizedBox(height: 80),
            const Icon(Icons.mouse, size: 120, color: Colors.red),
            const SizedBox(height: 20),
            const Text(
              "Mouse Mover",
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 30.0),
              child: Text(
                "Keep your screen active and prevent sleep mode with customizable mouse movement patterns. "
                "Works with optical mice that have visible red sensors.",
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 18, color: Colors.white70),
              ),
            ),
            const Spacer(),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 30.0),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.lightbulb, color: Colors.yellow, size: 24),
                      SizedBox(width: 8),
                      Text("Having issues?", style: TextStyle(fontSize: 18)),
                    ],
                  ),
                  SizedBox(height: 8),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("- Keep your phone perfectly clean."),
                        Text(
                          "- In rare cases, a phone screen protector can stop your mouse from working.",
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30),
            Padding(
              padding: const EdgeInsets.only(bottom: 40),
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 40,
                    vertical: 15,
                  ),
                  backgroundColor: Colors.red,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                ),
                onPressed: () async {
                  double currentBrightness =
                      await BrightnessHelper.getBrightness();

                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (_) => AnimationPage(
                        brightnessLevel: brightnessLevel,
                        vibrationDuration: vibrationDuration,
                        timeBetweenAnimations: timeBetweenAnimations,
                        originalBrightness: currentBrightness,
                      ),
                    ),
                  );
                },
                child: const Text(
                  "Get Started",
                  style: TextStyle(fontSize: 20, color: Colors.white),
                ),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(top: 40.0),
        child: Align(
          alignment: Alignment.topRight,
          child: IconButton(
            icon: const Icon(Icons.settings, color: Colors.white, size: 28),
            onPressed: _openSettings,
          ),
        ),
      ),
    );
  }
}

/// Animation Page
class AnimationPage extends StatefulWidget {
  final double brightnessLevel;
  final int vibrationDuration;
  final int timeBetweenAnimations;
  final double originalBrightness;

  const AnimationPage({
    super.key,
    required this.brightnessLevel,
    required this.vibrationDuration,
    required this.timeBetweenAnimations,
    required this.originalBrightness,
  });

  @override
  State<AnimationPage> createState() => _AnimationPageState();
}

class _AnimationPageState extends State<AnimationPage>
    with WidgetsBindingObserver {
  bool isRunning = false;
  bool isStealth = false;
  bool powerSaving = false;

  Timer? _stopTimer;
  Timer? _restartTimer;
  late double _originalBrightness;
  final Random _random = Random();

  @override
  void initState() {
    super.initState();
    _originalBrightness =
        widget.originalBrightness; // Save system/manual brightness
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _stopTimer?.cancel();
    _restartTimer?.cancel();
    _restoreBrightness();
    Vibration.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached) {
      _stopTimer?.cancel();
      _restartTimer?.cancel();
      _restoreBrightness();
      Vibration.cancel();
      setState(() {
        isRunning = false;
        powerSaving = false;
      });
    }
  }

  /// Restore brightness to original/system
  Future<void> _restoreBrightness() async {
    if (_originalBrightness == -1) {
      await BrightnessHelper.setBrightness(-1);
    } else {
      await BrightnessHelper.setBrightness(_originalBrightness);
    }
  }

  Future<void> _setBrightness(double value) async {
    await BrightnessHelper.setBrightness(value);
  }

  Future<void> _vibrate() async {
    if (await Vibration.hasVibrator() ?? false) {
      Vibration.vibrate(duration: widget.vibrationDuration);
    }
  }

  void toggleAnimation() {
    if (isRunning) {
      setState(() {
        isRunning = false;
        powerSaving = false;
      });
      _stopTimer?.cancel();
      _restartTimer?.cancel();
      _restoreBrightness();
      Vibration.cancel();
    } else {
      setState(() {
        isRunning = true;
        powerSaving = false;
      });
      _setBrightness(widget.brightnessLevel);
      _vibrate();

      _stopTimer?.cancel();
      _stopTimer = Timer(const Duration(seconds: 15), () {
        setState(() {
          isRunning = false;
          powerSaving = true;
        });
        _restoreBrightness();

        int delay;
        if (isStealth) {
          int maxDelay = widget.timeBetweenAnimations;
          delay =
              1000 +
              _random.nextInt(maxDelay - 1000 > 0 ? maxDelay - 1000 : 1000);
        } else {
          delay = widget.timeBetweenAnimations;
        }

        _restartTimer = Timer(Duration(milliseconds: delay), () {
          if (mounted) toggleAnimation();
        });
      });
    }
  }

  void toggleStealth(bool value) {
    if (value && !isStealth) {
      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text("Stealth Mode"),
          content: const Text(
            "This mode randomizes mouse movement intervals for more natural patterns. "
            "Use responsibly and in accordance with your organization's policies.",
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("OK"),
            ),
          ],
        ),
      );
    }
    setState(() => isStealth = value);
  }

  Future<bool> _onWillPop() async {
    await _restoreBrightness();
    Vibration.cancel();
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const StarterPage()),
    );
    return false;
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: _onWillPop,
      child: Scaffold(
        body: Stack(
          children: [
            Container(color: Colors.black),
            Positioned.fill(
              child: powerSaving
                  ? const Center(
                      child: Text(
                        "Power saving mode active.\nWaiting for next animation...",
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 22, color: Colors.white70),
                      ),
                    )
                  : isRunning
                  ? DiamondPattern(stealth: isStealth)
                  : const Center(
                      child: Text(
                        "Paused",
                        style: TextStyle(fontSize: 28, color: Colors.white70),
                      ),
                    ),
            ),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 8,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back, color: Colors.white),
                      onPressed: () async {
                        await _restoreBrightness();
                        Vibration.cancel();
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const StarterPage(),
                          ),
                        );
                      },
                    ),
                    Row(
                      children: [
                        _modeButton("Regular", false),
                        const SizedBox(width: 8),
                        _modeButton("Stealth", true),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        floatingActionButton: FloatingActionButton(
          backgroundColor: Colors.red,
          onPressed: toggleAnimation,
          child: Icon(isRunning ? Icons.stop : Icons.play_arrow),
        ),
      ),
    );
  }

  Widget _modeButton(String text, bool stealthButton) {
    final active =
        (stealthButton && isStealth) || (!stealthButton && !isStealth);
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: active ? Colors.red : Colors.white,
        foregroundColor: active ? Colors.white : Colors.black,
        shape: const StadiumBorder(),
      ),
      onPressed: () => toggleStealth(stealthButton),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (stealthButton) const Icon(Icons.visibility_off, size: 16),
          if (stealthButton) const SizedBox(width: 4),
          Text(text),
        ],
      ),
    );
  }
}

/// Diamond Pattern
class DiamondPattern extends StatefulWidget {
  final bool stealth;
  const DiamondPattern({super.key, required this.stealth});

  @override
  State<DiamondPattern> createState() => _DiamondPatternState();
}

class _DiamondPatternState extends State<DiamondPattern>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _curve;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 15),
    )..repeat();
    _curve = CurvedAnimation(parent: _controller, curve: Curves.easeInOutSine);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: MediaQuery.of(context).size,
      painter: DiamondPainter(stealth: widget.stealth, controller: _curve),
    );
  }
}

class DiamondPainter extends CustomPainter {
  final bool stealth;
  final Animation<double> controller;

  DiamondPainter({required this.stealth, required this.controller})
    : super(repaint: controller);

  @override
  void paint(Canvas canvas, Size size) {
    final paintOuter = Paint()
      ..color = stealth ? Colors.grey[400]! : Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = stealth ? 1 : 2;

    final paintInner = Paint()
      ..color = stealth ? Colors.black : Colors.red
      ..style = PaintingStyle.stroke
      ..strokeWidth = stealth ? 1 : 2;

    const double spacing = 60;
    final double progress = controller.value;

    double dx = 0;
    double dy = 0;
    if (progress < 0.33) {
      dy = -250 * (progress / 0.33);
    } else if (progress < 0.66) {
      dx = -250 * ((progress - 0.33) / 0.33);
      dy = -250;
    } else {
      dx = -250 + 250 * ((progress - 0.66) / 0.34);
      dy = -250 + 250 * ((progress - 0.66) / 0.34);
    }

    canvas.save();
    canvas.translate(dx, dy);

    for (double x = -spacing * 5; x < size.width + spacing * 5; x += spacing) {
      for (
        double y = -spacing * 5;
        y < size.height + spacing * 5;
        y += spacing
      ) {
        final outer = Path()
          ..moveTo(x, y - 30)
          ..lineTo(x + 30, y)
          ..lineTo(x, y + 30)
          ..lineTo(x - 30, y)
          ..close();
        canvas.drawPath(outer, paintOuter);

        final inner = Path()
          ..moveTo(x, y - 15)
          ..lineTo(x + 15, y)
          ..lineTo(x, y + 15)
          ..lineTo(x - 15, y)
          ..close();
        canvas.drawPath(inner, paintInner);
      }
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

/// Settings Page
class SettingsPage extends StatefulWidget {
  final double brightness;
  final int vibration;
  final int interval;

  const SettingsPage({
    super.key,
    required this.brightness,
    required this.vibration,
    required this.interval,
  });

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  late double _brightness;
  late double _vibration;
  late double _interval;

  @override
  void initState() {
    super.initState();
    _brightness = widget.brightness;
    _vibration = (widget.vibration / 1000).toDouble();
    _interval = (widget.interval / 60000).toDouble();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text("Settings"),
        backgroundColor: Colors.black,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Text(
              "Brightness (${(_brightness * 100).toInt()}%)",
              style: const TextStyle(color: Colors.white),
            ),
            Slider(
              value: _brightness,
              min: 0.1,
              max: 1.0,
              divisions: 9,
              activeColor: Colors.red,
              inactiveColor: Colors.white24,
              onChanged: (val) => setState(() => _brightness = val),
            ),
            const SizedBox(height: 20),
            Text(
              "Vibration Duration: ${_vibration.toInt()} sec",
              style: const TextStyle(color: Colors.white),
            ),
            Slider(
              value: _vibration,
              min: 1,
              max: 10,
              divisions: 9,
              activeColor: Colors.red,
              inactiveColor: Colors.white24,
              onChanged: (val) => setState(() => _vibration = val),
            ),
            const SizedBox(height: 20),
            Text(
              "Time Between Animations: ${_interval.toInt()} min",
              style: const TextStyle(color: Colors.white),
            ),
            Slider(
              value: _interval,
              min: 1,
              max: 10,
              divisions: 9,
              activeColor: Colors.red,
              inactiveColor: Colors.white24,
              onChanged: (val) => setState(() => _interval = val),
            ),
            const SizedBox(height: 30),
            Expanded(child: Container()),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                ),
                onPressed: () {
                  Navigator.pop(context, {
                    'brightness': _brightness,
                    'vibration': (_vibration.toInt() * 1000),
                    'interval': (_interval.toInt() * 60000),
                  });
                },
                child: const Text(
                  "Save",
                  style: TextStyle(fontSize: 20, color: Colors.white),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
