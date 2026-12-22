import 'dart:ui';
import 'dart:async';
import 'package:flutter/material.dart';
import '../theme.dart';

class GlassToast extends StatefulWidget {
  final String message;
  final Color? color;
  final IconData? icon;

  const GlassToast({super.key, required this.message, this.color, this.icon});

  @override
  State<GlassToast> createState() => _GlassToastState();

  static OverlayEntry? _currentEntry;
  static Timer? _timer;

  static void show(
    BuildContext context,
    String message, {
    Color? color,
    IconData? icon,
  }) {
    // Si ya hay uno, lo quitamos inmediatamente
    if (_currentEntry != null) {
      _currentEntry!.remove();
      _currentEntry = null;
    }
    _timer?.cancel();

    _currentEntry = OverlayEntry(
      builder: (context) => _ToastOverlay(
        message: message,
        color: color,
        icon: icon,
        onDismiss: () {
          if (_currentEntry != null) {
            _currentEntry!.remove();
            _currentEntry = null;
          }
        },
      ),
    );

    Overlay.of(context).insert(_currentEntry!);

    _timer = Timer(const Duration(seconds: 4), () {
      if (_currentEntry != null) {
        _currentEntry!.remove();
        _currentEntry = null;
      }
    });
  }
}

class _GlassToastState extends State<GlassToast> {
  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          width: 280, // Ancho fijo
          height: 70, // Alto fijo
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: (widget.color ?? AppTheme.slate800).withOpacity(0.6),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white.withOpacity(0.15)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.2),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              if (widget.icon != null) ...[
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(widget.icon, color: Colors.white, size: 20),
                ),
                const SizedBox(width: 12),
              ],
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'NOTIFICACIÓN',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.4),
                        fontSize: 9,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.5,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      widget.message,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ToastOverlay extends StatefulWidget {
  final String message;
  final Color? color;
  final IconData? icon;
  final VoidCallback onDismiss;

  const _ToastOverlay({
    required this.message,
    required this.onDismiss,
    this.color,
    this.icon,
  });

  @override
  State<_ToastOverlay> createState() => _ToastOverlayState();
}

class _ToastOverlayState extends State<_ToastOverlay>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<Offset> _offsetAnimation;
  late Animation<double> _opacityAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );

    _offsetAnimation = Tween<Offset>(
      begin: const Offset(1.0, 0.0),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.elasticOut));

    _opacityAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeIn));

    _controller.forward();

    // Iniciar salida automática un poco antes de que el Overlay sea removido por el Timer del static
    Future.delayed(const Duration(milliseconds: 3500), () {
      if (mounted) {
        _controller.reverse();
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: 60, // Margen superior
      right: 20, // Margen derecho
      child: SlideTransition(
        position: _offsetAnimation,
        child: FadeTransition(
          opacity: _opacityAnimation,
          child: Material(
            color: Colors.transparent,
            child: GlassToast(
              message: widget.message,
              color: widget.color,
              icon: widget.icon,
            ),
          ),
        ),
      ),
    );
  }
}
