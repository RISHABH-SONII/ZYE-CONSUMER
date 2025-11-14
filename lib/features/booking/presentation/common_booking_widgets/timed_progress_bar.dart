import 'package:flutter/material.dart';

class TimedProgressBar extends StatefulWidget {
  final Duration duration;
  final Color color;
  final Color backgroundColor;
  final double height;

  const TimedProgressBar({
    super.key,
    required this.duration,
    this.color = const Color(0xFF167489),
    this.backgroundColor = const Color(0xFFE0E0E0),
    this.height = 5,
  });

  @override
  State<TimedProgressBar> createState() => _TimedProgressBarState();
}

class _TimedProgressBarState extends State<TimedProgressBar>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.duration,
    )..forward(); // auto-start
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(6),
      child: AnimatedBuilder(
        animation: _controller,
        builder: (_, __) {
          return LinearProgressIndicator(
            value: _controller.value,
            color: widget.color,
            backgroundColor: widget.backgroundColor,
            minHeight: widget.height,
          );
        },
      ),
    );
  }
}
