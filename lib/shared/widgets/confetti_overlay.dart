import 'dart:math';
import 'package:flutter/material.dart';
import 'package:confetti/confetti.dart';

/// A reusable full-screen confetti overlay for celebrating Personal Records
class ConfettiOverlay extends StatefulWidget {
  final Widget child;
  final ConfettiController controller;

  const ConfettiOverlay({
    super.key,
    required this.child,
    required this.controller,
  });

  @override
  State<ConfettiOverlay> createState() => _ConfettiOverlayState();
}

class _ConfettiOverlayState extends State<ConfettiOverlay> {
  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        widget.child,
        Align(
          alignment: Alignment.topCenter,
          child: ConfettiWidget(
            confettiController: widget.controller,
            blastDirection: pi / 2, // blast downwards
            maxBlastForce: 50,
            minBlastForce: 20,
            emissionFrequency: 0.05,
            numberOfParticles: 50,
            gravity: 0.2,
            colors: const [
              Color(0xFFFF6B00), // Primary Orange
              Colors.cyanAccent,  // Secondary Cyan
              Colors.white,
              Colors.redAccent,
              Colors.greenAccent,
            ],
          ),
        ),
      ],
    );
  }
}
