import 'package:flutter/material.dart';

class TimedProgressBar extends StatefulWidget {
  final Duration duration;
  final Color color;
  final Color backgroundColor;
  final double height;
  final Duration? startOffset;

  const TimedProgressBar({
    super.key,
    required this.duration,
    this.color = const Color(0xFF167489),
    this.backgroundColor = const Color(0xFFE0E0E0),
    this.height = 5,
    this.startOffset,
  });

  @override
  State<TimedProgressBar> createState() => _TimedProgressBarState();
}

class _TimedProgressBarState extends State<TimedProgressBar>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  void _restartAnimation() {
    final elapsedMs = widget.startOffset?.inMilliseconds ?? 0;
    final durationMs = widget.duration.inMilliseconds;
    final elapsedFraction =
    durationMs == 0 ? 0.0 : elapsedMs / durationMs;

    _controller
      ..stop()
      ..value = elapsedFraction.clamp(0.0, 1.0)
      ..forward(from: _controller.value);
  }

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.duration,
    );
    _restartAnimation();
  }

  @override
  void didUpdateWidget(covariant TimedProgressBar oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.duration != widget.duration) {
      _controller.duration = widget.duration;
    }

    final hasOffsetChanged = oldWidget.startOffset != widget.startOffset;
    final hasDurationChanged = oldWidget.duration != widget.duration;

    if (hasOffsetChanged || hasDurationChanged) {
      _restartAnimation();
    }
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


// import 'package:flutter/material.dart';
//
// class TimedProgressBar extends StatefulWidget {
//   final Duration duration;
//   final Color color;
//   final Color backgroundColor;
//   final double height;
//   final Duration? startOffset;
//
//   const TimedProgressBar({
//     super.key,
//     required this.duration,
//     this.color = const Color(0xFF167489),
//     this.backgroundColor = const Color(0xFFE0E0E0),
//     this.height = 5,
//     this.startOffset,
//   });
//
//   @override
//   State<TimedProgressBar> createState() => _TimedProgressBarState();
// }
//
// class _TimedProgressBarState extends State<TimedProgressBar>
//     with SingleTickerProviderStateMixin {
//   late AnimationController _controller;
//
//   @override
//   void initState() {
//     super.initState();
//     _controller = AnimationController(
//       vsync: this,
//       duration: widget.duration,
//     );
//
//     if (widget.startOffset != null) {
//       final elapsedFraction = widget.startOffset!.inMilliseconds / widget.duration.inMilliseconds;
//       _controller.value = elapsedFraction.clamp(0.0, 1.0);
//     }
//
//     _controller.forward(from: _controller.value);
//   }
//
//   @override
//   void dispose() {
//     _controller.dispose();
//     super.dispose();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return ClipRRect(
//       borderRadius: BorderRadius.circular(6),
//       child: AnimatedBuilder(
//         animation: _controller,
//         builder: (_, __) {
//           return LinearProgressIndicator(
//             value: _controller.value,
//             color: widget.color,
//             backgroundColor: widget.backgroundColor,
//             minHeight: widget.height,
//           );
//         },
//       ),
//     );
//   }
// }
