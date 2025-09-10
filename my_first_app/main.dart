// import 'dart:async';
// import 'dart:math';
// import 'package:flutter/material.dart';
// import 'package:vibration/vibration.dart';
// import 'package:wakelock_plus/wakelock_plus.dart';
// import 'brightness_helper.dart';

// void main() {
//   runApp(MouseJigglerApp());
// }

// class MouseJigglerApp extends StatelessWidget {
//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       debugShowCheckedModeBanner: false,
//       title: 'Mouse Jiggler',
//       theme: ThemeData.dark(),
//       home: MouseJigglerHome(),
//     );
//   }
// }

// class MouseJigglerHome extends StatefulWidget {
//   @override
//   _MouseJigglerHomeState createState() => _MouseJigglerHomeState();
// }

// class _MouseJigglerHomeState extends State<MouseJigglerHome>
//     with SingleTickerProviderStateMixin {
//   bool _isRunning = false;
//   bool _stealthMode = false;

//   // Settings
//   double _brightnessLevel = 1.0;
//   int _vibrationDuration = 4000; // in ms
//   int _normalModeInterval = 2000; // in ms (2s)
//   double _previousBrightness = 0.5;

//   late AnimationController _controller;
//   late Animation<double> _animation;

//   Timer? _stealthTimer;
//   final Random _random = Random();

//   @override
//   void initState() {
//     super.initState();

//     _controller = AnimationController(
//       vsync: this,
//       duration: Duration(milliseconds: _normalModeInterval),
//     );

//     _animation = CurvedAnimation(
//       parent: _controller,
//       curve: Curves.easeInOutSine,
//     );

//     _controller.addStatusListener((status) {
//       if (status == AnimationStatus.completed) {
//         _controller.reverse();
//       } else if (status == AnimationStatus.dismissed) {
//         _controller.forward();
//       }
//     });
//   }

//   /// Vibrate for configured duration
//   Future<void> _vibrate() async {
//     if (await Vibration.hasVibrator() ?? false) {
//       Vibration.vibrate(duration: _vibrationDuration);
//     }
//   }

//   /// Start Jiggler
//   Future<void> _startJiggler() async {
//     // Save current brightness and set to chosen level
//     _previousBrightness = await ScreenBrightness.current;
//     await ScreenBrightness.setScreenBrightness(_brightnessLevel);

//     // Prevent sleep
//     await WakelockPlus.enable();

//     setState(() => _isRunning = true);

//     if (_stealthMode) {
//       _startStealthAnimation();
//     } else {
//       _controller.forward();
//       _vibrate();
//     }
//   }

//   /// Stop Jiggler
//   Future<void> _stopJiggler() async {
//     await ScreenBrightness.setScreenBrightness(_previousBrightness);
//     await WakelockPlus.disable();

//     _controller.stop();
//     _stealthTimer?.cancel();

//     setState(() => _isRunning = false);
//   }

//   /// Toggle Stealth Mode
//   void _toggleMode() {
//     setState(() => _stealthMode = !_stealthMode);
//   }

//   /// Start random stealth animation cycles
//   void _startStealthAnimation() {
//     _stealthTimer?.cancel();

//     void trigger() {
//       _vibrate();
//       _controller.forward();
//       // random delay 1-4 seconds
//       int nextDelay = 1000 + _random.nextInt(3000);
//       _stealthTimer = Timer(Duration(milliseconds: nextDelay), trigger);
//     }

//     trigger();
//   }

//   /// Navigate to settings
//   void _openSettings() async {
//     final result = await Navigator.push(
//       context,
//       MaterialPageRoute(
//         builder: (context) => SettingsPage(
//           brightnessLevel: _brightnessLevel,
//           vibrationDuration: _vibrationDuration,
//           normalModeInterval: _normalModeInterval,
//         ),
//       ),
//     );

//     if (result != null) {
//       setState(() {
//         _brightnessLevel = result['brightness'];
//         _vibrationDuration = result['vibration'];
//         _normalModeInterval = result['interval'];

//         _controller.duration = Duration(milliseconds: _normalModeInterval);
//       });
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: _isRunning
//           ? GestureDetector(
//               onTap: _stopJiggler,
//               child: AnimatedBuilder(
//                 animation: _animation,
//                 builder: (context, _) {
//                   return CustomPaint(
//                     painter: RegularPatternPainter(_animation.value),
//                     child: Container(),
//                   );
//                 },
//               ),
//             )
//           : Stack(
//               children: [
//                 Center(
//                   child: Column(
//                     mainAxisAlignment: MainAxisAlignment.center,
//                     children: [
//                       const Text(
//                         "Mouse Jiggler",
//                         style: TextStyle(
//                           fontSize: 28,
//                           fontWeight: FontWeight.bold,
//                         ),
//                       ),
//                       const SizedBox(height: 20),
//                       ElevatedButton(
//                         onPressed: _startJiggler,
//                         child: const Text("Start Jiggler"),
//                       ),
//                       const SizedBox(height: 10),
//                       ElevatedButton(
//                         onPressed: _toggleMode,
//                         style: ElevatedButton.styleFrom(
//                           backgroundColor: _stealthMode
//                               ? Colors.green
//                               : Colors.grey,
//                         ),
//                         child: Text(
//                           _stealthMode ? "Stealth Mode ON" : "Stealth Mode OFF",
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//                 Positioned(
//                   top: 40,
//                   right: 20,
//                   child: IconButton(
//                     icon: Icon(Icons.settings, size: 28),
//                     onPressed: _openSettings,
//                   ),
//                 ),
//               ],
//             ),
//     );
//   }

//   @override
//   void dispose() {
//     _controller.dispose();
//     _stealthTimer?.cancel();
//     if (_isRunning) _stopJiggler();
//     super.dispose();
//   }
// }

// class RegularPatternPainter extends CustomPainter {
//   final double progress;

//   RegularPatternPainter(this.progress);

//   @override
//   void paint(Canvas canvas, Size size) {
//     final paint = Paint();
//     final cellSize = 50.0;
//     final offset = progress * 10;

//     for (double x = 0; x < size.width; x += cellSize) {
//       for (double y = 0; y < size.height; y += cellSize) {
//         paint.color = ((x + y + offset) % 100 < 50)
//             ? Colors.white
//             : Colors.black;
//         canvas.drawRect(Rect.fromLTWH(x, y, cellSize, cellSize), paint);
//       }
//     }
//   }

//   @override
//   bool shouldRepaint(covariant RegularPatternPainter oldDelegate) => true;
// }

// class SettingsPage extends StatefulWidget {
//   final double brightnessLevel;
//   final int vibrationDuration;
//   final int normalModeInterval;

//   SettingsPage({
//     required this.brightnessLevel,
//     required this.vibrationDuration,
//     required this.normalModeInterval,
//   });

//   @override
//   State<SettingsPage> createState() => _SettingsPageState();
// }

// class _SettingsPageState extends State<SettingsPage> {
//   late double _brightness;
//   late double _vibration;
//   late double _interval;

//   @override
//   void initState() {
//     super.initState();
//     _brightness = widget.brightnessLevel;
//     _vibration = widget.vibrationDuration.toDouble();
//     _interval = widget.normalModeInterval.toDouble();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: Text("Settings")),
//       body: Padding(
//         padding: const EdgeInsets.all(16.0),
//         child: Column(
//           children: [
//             Text("Brightness Level (${(_brightness * 100).toInt()}%)"),
//             Slider(
//               value: _brightness,
//               min: 0.1,
//               max: 1.0,
//               divisions: 9,
//               onChanged: (val) => setState(() => _brightness = val),
//             ),
//             const SizedBox(height: 20),
//             Text("Vibration Duration (ms): ${_vibration.toInt()}"),
//             Slider(
//               value: _vibration,
//               min: 1000,
//               max: 5000,
//               divisions: 8,
//               onChanged: (val) => setState(() => _vibration = val),
//             ),
//             const SizedBox(height: 20),
//             Text("Normal Mode Animation Interval (ms): ${_interval.toInt()}"),
//             Slider(
//               value: _interval,
//               min: 500,
//               max: 5000,
//               divisions: 9,
//               onChanged: (val) => setState(() => _interval = val),
//             ),
//             const SizedBox(height: 30),
//             ElevatedButton(
//               onPressed: () {
//                 Navigator.pop(context, {
//                   'brightness': _brightness,
//                   'vibration': _vibration.toInt(),
//                   'interval': _interval.toInt(),
//                 });
//               },
//               child: const Text("Save Settings"),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
