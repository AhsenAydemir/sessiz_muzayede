import 'dart:async';

import 'package:flutter/material.dart';

/// Bitiş anına kadar her saniye geri sayar. Süre dolunca onFinished
/// bir kez çağrılır.
class SessionCountdown extends StatefulWidget {
  const SessionCountdown({
    super.key,
    required this.endsAt,
    this.onFinished,
    this.style,
  });

  final DateTime endsAt;
  final VoidCallback? onFinished;
  final TextStyle? style;

  @override
  State<SessionCountdown> createState() => _SessionCountdownState();
}

class _SessionCountdownState extends State<SessionCountdown> {
  Timer? _timer;
  bool _finished = false;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
    // İlk karede de kontrol et (ekran süre dolduktan sonra açıldıysa)
    WidgetsBinding.instance.addPostFrameCallback((_) => _tick());
  }

  void _tick() {
    if (!mounted) return;
    if (!_finished && !DateTime.now().isBefore(widget.endsAt)) {
      _finished = true;
      _timer?.cancel();
      widget.onFinished?.call();
    }
    setState(() {});
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  static String _two(int n) => n.toString().padLeft(2, '0');

  @override
  Widget build(BuildContext context) {
    var left = widget.endsAt.difference(DateTime.now());
    if (left.isNegative) left = Duration.zero;
    final text =
        '${_two(left.inHours)}:${_two(left.inMinutes % 60)}:${_two(left.inSeconds % 60)}';
    return Text(
      text,
      style: widget.style,
      semanticsLabel: 'Kalan süre $text',
    );
  }
}
