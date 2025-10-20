// Imports for Flutter Material UI.
import 'package:flutter/material.dart';
// Imports for Timer functionality.
import 'dart:async';
//Imports to manage responsive sizing
import 'dart:math' as math;

// --- CONSTANTS ---
const int _gameDurationSeconds = 5;
const MaterialColor _primaryColor = Colors.deepOrange;

void main() {
  runApp(const MyApp());
}

// 1. Main app structure
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'WearOS Tapper Game',
      theme: ThemeData(
        // use a dark color scheme (keeps controls readable) and force black backgrounds
        colorScheme: ColorScheme.fromSeed(seedColor: _primaryColor, brightness: Brightness.dark),
        useMaterial3: true,
        scaffoldBackgroundColor: Colors.black,
        dialogBackgroundColor: Colors.black,
        // keep a compact text theme; colors will be derived from the dark color scheme
        textTheme: const TextTheme(
          displayLarge: TextStyle(fontSize: 72.0, fontWeight: FontWeight.bold),
          headlineMedium: TextStyle(fontSize: 36.0, fontWeight: FontWeight.w300),
          bodyMedium: TextStyle(fontSize: 18.0),
        ),
      ),
      home: const TapperGamePage(title: 'Speed Tapper'),
    );
  }
}

// 2. The main screen that holds the changing game state
class TapperGamePage extends StatefulWidget {
  const TapperGamePage({super.key, required this.title});
  final String title;

  @override
  State<TapperGamePage> createState() => _TapperGamePageState();
}

// 3. The logic and data for the game
class _TapperGamePageState extends State<TapperGamePage> {
  int _counter = 0;
  int _timeRemaining = _gameDurationSeconds;
  bool _isGameActive = false;
  Timer? _timer;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  // Function to start the game and timer.
  void _startGame() {
    // Reset the game state
    setState(() {
      _counter = 0;
      _timeRemaining = _gameDurationSeconds;
      _isGameActive = true;
    });

    // Start a periodic timer that calls _tick() every second
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _tick();
    });
  }

  // Function to handle the timer ticking down.
  void _tick() {
    if (!mounted) return;
    setState(() {
      if (_timeRemaining > 0) {
        _timeRemaining--;
      } else {
        _endGame();
      }
    });
  }

  // Function to stop the game and display the result.
  void _endGame() {
    _timer?.cancel();
    setState(() {
      _isGameActive = false;
    });

    final media = MediaQuery.of(context);
    final w = media.size.width;
    final h = media.size.height;
    final base = math.min(w, h);

    // keep same width, make dialog a bit taller
    final double widthFactor = 0.72;
    final double heightFactor = 0.56; // increased from 0.48

    final titleFont = math.min(16.0, base * 0.095);
    final contentFont = math.min(14.0, base * 0.065);
    final buttonFont = math.min(14.0, base * 0.065);
    final radius = math.max(8.0, base * 0.04);

    // make the dialog button height smaller while keeping font size
    final buttonHeightDialog = math.min(35.0, base * 0.12);

    showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (BuildContext dialogContext) {
        return SafeArea(
          child: Center(
            child: FractionallySizedBox(
              widthFactor: widthFactor,
              heightFactor: heightFactor,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(radius),
                child: Material(
                  color: Theme.of(context).dialogBackgroundColor,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 10.0),
                    child: Column(
                      mainAxisSize: MainAxisSize.max,
                      children: <Widget>[
                        Text(
                          'TIME UP!',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: _primaryColor,
                            fontSize: titleFont,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: math.max(6.0, base * 0.015)),
                        // Flexible content area so the text is visible and scrolls if needed
                        Flexible(
                          child: SingleChildScrollView(
                            child: Center(
                              child: Text.rich(
                                TextSpan(
                                  style: TextStyle(fontSize: contentFont, color: Colors.white70),
                                  children: [
                                    const TextSpan(text: 'You scored '),
                                    TextSpan(
                                      text: '$_counter',
                                      style: TextStyle(
                                        // make the counter slightly larger than surrounding text
                                        fontSize: contentFont * 1.5,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ],
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ),
                        ),
                        SizedBox(height: math.max(6.0, base * 0.015)),
                        // Elevated button with a fixed (smaller) height; font size unchanged
                        SizedBox(
                          width: double.infinity,
                          height: buttonHeightDialog,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _primaryColor,
                              foregroundColor: Colors.white,
                              // reduce internal padding so the visual height stays small
                              padding: const EdgeInsets.symmetric(vertical: 4.0, horizontal: 8.0),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.0)),
                              minimumSize: const Size(0, 0),
                            ),
                            onPressed: () {
                              Navigator.of(dialogContext).pop();
                            },
                            child: Text('Play Again', style: TextStyle(fontSize: buttonFont)),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  // Function to update the counter, only allowed if the game is active.
  void _incrementCounter() {
    if (_isGameActive) {
      setState(() {
        _counter++;
      });
    } else {
      // If the user tries to click outside of the game, start the game.
      _startGame();
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      final width = constraints.maxWidth;
      final height = constraints.maxHeight;
      final base = math.min(width, height);

      // sizes (clamped)
      final buttonWidth = math.min(220.0, width * 0.72);
      final buttonHeight = math.max(40.0, height * 0.12);

      // Larger font sizes
      final double timerFont = (base * 0.20).clamp(14.0, 40.0).toDouble();
      final double scoreFont = (base * 0.60).clamp(28.0, 120.0).toDouble();

      // Heights are tied to font sizes but capped so layout remains compact
      final timerHeight = math.min(timerFont * 1.2, height * 0.18);
      final scoreBoxHeight = math.min(scoreFont * 1.25, height * 0.30);

      // Reduced gaps to compensate for larger fonts
      final gapSmall = math.max(2.0, base * 0.01);
      final gapMedium = math.max(4.0, base * 0.02);

      return Scaffold(
        body: SafeArea(
          child: Center(
            child: SizedBox(
              height: height,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  // TIMER (bounded)
                  SizedBox(
                    height: timerHeight,
                    child: Center(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          'Time: $_timeRemaining',
                          maxLines: 1,
                          style: TextStyle(
                            fontSize: timerFont,
                            fontWeight: FontWeight.w700,
                            color: _isGameActive ? Colors.green.shade700 : Colors.blueGrey,
                          ),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: gapSmall),

                  // SCORE (bounded box + FittedBox to scale text to fit that box)
                  SizedBox(
                    height: scoreBoxHeight,
                    child: Center(
                      child: FittedBox(
                        fit: BoxFit.contain,
                        child: Text(
                          '$_counter',
                          maxLines: 1,
                          style: TextStyle(
                            fontSize: scoreFont,
                            fontWeight: FontWeight.bold,
                            color: _primaryColor,
                          ),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: gapMedium),

                  // button
                  SizedBox(
                    width: buttonWidth,
                    height: buttonHeight,
                    child: ElevatedButton(
                      onPressed: _isGameActive ? _incrementCounter : _startGame,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _isGameActive ? _primaryColor : Colors.green,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12.0),
                        ),
                      ),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          _isGameActive ? 'TAP!' : (_counter > 0 ? 'RESTART' : 'START'),
                          maxLines: 1,
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    });
  }
}