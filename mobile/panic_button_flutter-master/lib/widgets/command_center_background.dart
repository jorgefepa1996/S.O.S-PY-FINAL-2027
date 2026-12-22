import 'dart:ui';
import 'package:flutter/material.dart';
import '../theme.dart';

class CommandCenterBackground extends StatefulWidget {
  final Widget child;
  final bool isAnimated;
  const CommandCenterBackground({
    super.key,
    required this.child,
    this.isAnimated = true,
  });

  @override
  State<CommandCenterBackground> createState() =>
      _CommandCenterBackgroundState();
}

class _CommandCenterBackgroundState extends State<CommandCenterBackground>
    with TickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    );
    if (widget.isAnimated) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Fondo base oscuro
        Container(color: AppTheme.slate950),

        // Blob Superior (Animado)
        AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            return Positioned(
              top: -100 + (20 * _controller.value),
              left: -50 + (10 * _controller.value),
              child: Opacity(
                opacity: 0.2,
                child: Container(
                  width: 300,
                  height: 300,
                  decoration: BoxDecoration(
                    color: AppTheme.blue600,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.blue600.withOpacity(0.5),
                        blurRadius: 100,
                        spreadRadius: 50,
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),

        // Blob Inferior Derecha
        Positioned(
          bottom: -50,
          right: -50,
          child: Opacity(
            opacity: 0.1,
            child: Container(
              width: 250,
              height: 250,
              decoration: BoxDecoration(
                color: Colors.purple,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.purple.withOpacity(0.4),
                    blurRadius: 100,
                    spreadRadius: 40,
                  ),
                ],
              ),
            ),
          ),
        ),

        // Filtro de desenfoque global
        BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 5.0, sigmaY: 5.0),
          child: Container(color: Colors.transparent),
        ),

        // Capa de contenido
        SafeArea(child: widget.child),
      ],
    );
  }
}
