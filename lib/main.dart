import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';

void main() {
  runApp(const MyGame());
}

class MyGame extends StatelessWidget {
  const MyGame({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Tap The Circle',
      theme: ThemeData.dark(),
      home: const GameScreen(),
    );
  }
}

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  int score = 0;
  int timeLeft = 30;

  double circleX = 150;
  double circleY = 300;

  bool isPressed = false;

  final Random random = Random();

  Timer? gameTimer;

  @override
  void initState() {
    super.initState();

    startTimer();
  }

  void startTimer() {
    gameTimer?.cancel();

    gameTimer = Timer.periodic(
      const Duration(seconds: 1),
          (timer) {
        setState(() {
          if (timeLeft > 0) {
            timeLeft--;
          } else {
            timer.cancel();
          }
        });
      },
    );
  }

  void increaseScore() {
    if (timeLeft <= 0) {
      return;
    }

    setState(() {
      score++;

      isPressed = true;

      circleX = 20 + random.nextDouble() * 300;
      circleY = 150 + random.nextDouble() * 400;
    });

    // Return circle to normal size
    Future.delayed(
      const Duration(milliseconds: 150),
          () {
        if (mounted) {
          setState(() {
            isPressed = false;
          });
        }
      },
    );
  }

  void restartGame() {
    setState(() {
      score = 0;
      timeLeft = 30;

      circleX = 150;
      circleY = 300;

      isPressed = false;
    });

    startTimer();
  }

  @override
  void dispose() {
    gameTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('🎯 Tap The Circle'),
        centerTitle: true,
      ),

      body: Stack(
        children: [

          // SCORE
          Positioned(
            top: 20,
            left: 20,
            child: Text(
              'Score: $score',
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          // TIMER
          Positioned(
            top: 20,
            right: 20,
            child: Text(
              'Time: $timeLeft',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: timeLeft <= 5
                    ? Colors.red
                    : Colors.white,
              ),
            ),
          ),

          // ANIMATED CIRCLE
          AnimatedPositioned(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeOut,
            left: circleX,
            top: circleY,

            child: GestureDetector(
              onTap: increaseScore,

              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),

                width: isPressed ? 85 : 70,
                height: isPressed ? 85 : 70,

                decoration: BoxDecoration(
                  color: Colors.pink,
                  shape: BoxShape.circle,

                  boxShadow: [
                    BoxShadow(
                      color: Colors.pink.withValues(alpha: 0.6),
                      blurRadius: isPressed ? 30 : 15,
                      spreadRadius: isPressed ? 8 : 3,
                    ),
                  ],
                ),
              ),
            ),
          ),

          // GAME OVER
          if (timeLeft == 0)
            Center(
              child: Container(
                padding: const EdgeInsets.all(30),

                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.9),
                  borderRadius: BorderRadius.circular(20),
                ),

                child: Column(
                  mainAxisSize: MainAxisSize.min,

                  children: [

                    const Text(
                      '🎮 GAME OVER',
                      style: TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 15),

                    Text(
                      'Your Score: $score',
                      style: const TextStyle(
                        fontSize: 22,
                      ),
                    ),

                    const SizedBox(height: 25),

                    ElevatedButton(
                      onPressed: restartGame,

                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 30,
                          vertical: 15,
                        ),
                      ),

                      child: const Text(
                        'PLAY AGAIN',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}