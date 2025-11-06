import 'package:flutter/material.dart';
import 'package:zye/core/constants/app_strings.dart';
import '../helpers/responsive_fonts.dart';

class ContinueButton extends StatefulWidget {
  final VoidCallback? onPressed;
  final String text;
  final double? width;
  final double height;
  final bool enabled;

  const ContinueButton({
    super.key,
    this.onPressed,
    this.text = AppStrings.continueText,
    this.width,
    this.height = 67,
    this.enabled = true,
  });

  @override
  State<ContinueButton> createState() => _ContinueButtonState();
}

class _ContinueButtonState extends State<ContinueButton>
    with TickerProviderStateMixin {
  late AnimationController _scaleController;
  late AnimationController _snapBackController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _snapBackAnimation;

  bool _isPressed = false;
  bool _isCompleted = false;
  double _buttonWidth = 300; // Default width
  double _dragPosition = 7.0; // Current drag position
  double _maxDragPosition = 250.0; // Maximum drag position
  final double _completionThreshold = 0.8; // 80% to complete

  @override
  void initState() {
    super.initState();

    // Scale animation for press effect
    _scaleController = AnimationController(
      duration: const Duration(milliseconds: 150),
      vsync: this,
    );

    // Snap back animation
    _snapBackController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 0.95,
    ).animate(CurvedAnimation(
      parent: _scaleController,
      curve: Curves.easeInOut,
    ));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    // Now it's safe to access MediaQuery
    _buttonWidth = widget.width ?? MediaQuery.of(context).size.width * 0.73;
    _maxDragPosition = _buttonWidth -
        60.0; // Button width minus arrow width (53) and some padding

    // Update snap back animation
    _snapBackAnimation = Tween<double>(
      begin: _dragPosition,
      end: 7.0,
    ).animate(CurvedAnimation(
      parent: _snapBackController,
      curve: Curves.elasticOut,
    ));

    _snapBackController.addListener(() {
      setState(() {
        _dragPosition = _snapBackAnimation.value;
      });
    });
  }

  @override
  void dispose() {
    _scaleController.dispose();
    _snapBackController.dispose();
    super.dispose();
  }

  void _handlePanStart(DragStartDetails details) {
    setState(() {
      _isPressed = true;
    });
    _scaleController.forward();
    _snapBackController.stop();
  }

  void _handlePanUpdate(DragUpdateDetails details) {
    setState(() {
      // Update drag position based on horizontal movement
      _dragPosition += details.delta.dx;

      // Clamp the position between minimum and maximum
      _dragPosition = _dragPosition.clamp(7.0, _maxDragPosition);
    });
  }

  void _handlePanEnd(DragEndDetails details) {
    setState(() {
      _isPressed = false;
    });
    _scaleController.reverse();

    // Check if dragged far enough to complete
    final dragProgress = (_dragPosition - 7.0) / (_maxDragPosition - 7.0);

    if (dragProgress >= _completionThreshold &&
        widget.enabled &&
        widget.onPressed != null) {
      // Complete the action
      setState(() {
        _isCompleted = true;
        _dragPosition = _maxDragPosition;
      });

      // Call the callback after a short delay
      Future.delayed(const Duration(milliseconds: 200), () {
        widget.onPressed!();

        // Reset after completion
        Future.delayed(const Duration(milliseconds: 300), () {
          if (mounted) {
            setState(() {
              _isCompleted = false;
              _dragPosition = 7.0;
            });
          }
        });
      });
    } else {
      // Snap back to start position
      _snapBackAnimation = Tween<double>(
        begin: _dragPosition,
        end: 7.0,
      ).animate(CurvedAnimation(
        parent: _snapBackController,
        curve: Curves.elasticOut,
      ));

      _snapBackController.reset();
      _snapBackController.forward();
    }
  }

  @override
  Widget build(BuildContext context) {
    final buttonWidth =
        widget.width ?? MediaQuery.of(context).size.width * 0.73;

    // Update max drag position based on current button width
    _maxDragPosition = buttonWidth -
        60.0; // Button width minus arrow width (53) and some padding

    return AnimatedBuilder(
      animation: _scaleAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: _scaleAnimation.value,
          child: Container(
            width: buttonWidth,
            height: widget.height,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: [Color(0xFF0D3A4D), Color(0xFF4A9BC7)],
                stops: [0.0, 1.0],
              ),
              borderRadius: BorderRadius.circular(50),
              boxShadow: _isPressed
                  ? []
                  : [
                BoxShadow(
                  color: Colors.black
                      .withOpacity(widget.enabled ? 0.2 : 0.1),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Stack(
              children: [
                // Disabled overlay (creative effect)
                if (!widget.enabled)
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.3),
                      borderRadius: BorderRadius.circular(50),
                    ),
                  ),
                // Continue text (always centered)
                Center(
                  child: Text(
                    widget.text,
                    style: ResponsiveFonts.buttonText(context),
                  ),
                ),
                // Draggable arrow icon container
                Positioned(
                  left: _dragPosition,
                  top: (widget.height - 53) / 2,
                  child: GestureDetector(
                    onPanStart: _handlePanStart,
                    onPanUpdate: _handlePanUpdate,
                    onPanEnd: _handlePanEnd,
                    child: Container(
                      width: 53,
                      height: 53,
                      decoration: BoxDecoration(
                        color: const Color(0xFF1E749E),
                        borderRadius: BorderRadius.circular(100),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black
                                .withOpacity(widget.enabled ? 0.3 : 0.15),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: const Center(
                        child: Icon(
                          Icons.arrow_forward_ios_outlined,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                    ),
                  ),
                ),
                // Progress indicator (optional)
                if (_dragPosition > 7.0)
                  Positioned(
                    left: 0,
                    top: 0,
                    bottom: 0,
                    width: _dragPosition + 26.5, // Half of arrow width (53/2)
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.centerLeft,
                          end: Alignment.centerRight,
                          colors: [
                            const Color(0xFF1E749E).withOpacity(0.3),
                            const Color(0xFF1E749E).withOpacity(0.1),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(50),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
