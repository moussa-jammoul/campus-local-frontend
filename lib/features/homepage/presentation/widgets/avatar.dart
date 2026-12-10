import 'package:flutter/material.dart';

class PulsingAvatar extends StatefulWidget {
  const PulsingAvatar({super.key});

  @override
  State<PulsingAvatar> createState() => _PulsingAvatarState();
}

class _PulsingAvatarState extends State<PulsingAvatar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<Color?> _color;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    _color = ColorTween(
      begin: Colors.green.shade300,
      end: Colors.green.shade800,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return AnimatedBuilder(
      animation: _color,
      builder: (context, child) => Container(
        padding: const EdgeInsets.all(1),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: _color.value ?? Colors.green, width: 3),
        ),
        child: child,
      ),
      child: CircleAvatar(
        radius: 25,
        backgroundColor: scheme.primaryContainer,
        child: Icon(
          Icons.person_rounded,
          size: 25,
          color: scheme.onPrimaryContainer,
        ),
      ),
    );
  }
}