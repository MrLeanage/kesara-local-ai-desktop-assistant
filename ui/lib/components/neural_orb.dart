import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';

class NeuralOrb extends StatefulWidget {
  const NeuralOrb({super.key, required this.active});
  final bool active;
  @override
  State<NeuralOrb> createState() => _NeuralOrbState();
}

class _NeuralOrbState extends State<NeuralOrb> with SingleTickerProviderStateMixin {
  late final AnimationController motion = AnimationController(vsync: this, duration: const Duration(seconds: 12));
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    sync();
  }
  @override
  void didUpdateWidget(NeuralOrb oldWidget) {
    super.didUpdateWidget(oldWidget);
    sync();
  }
  void sync() {
    if (widget.active && !MediaQuery.disableAnimationsOf(context)) {
      if (!motion.isAnimating) {
        motion.repeat();
      }
    } else {
      motion.stop();
    }
  }
  @override
  void dispose() {
    motion.dispose();
    super.dispose();
  }
  @override
  Widget build(BuildContext context) => RepaintBoundary(child: SizedBox(width: 260, height: 260,
    child: CustomPaint(painter: OrbPainter(motion, widget.active))));
}

class OrbPainter extends CustomPainter {
  OrbPainter(this.motion, this.active) : super(repaint: motion);
  final Animation<double> motion;
  final bool active;
  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.shortestSide / 2;
    final phase = motion.value * math.pi * 2;
    canvas.drawCircle(c, r, Paint()..shader = const RadialGradient(
      colors: [Color(0xff225d75), Color(0xff10263f), Color(0x00050b16)],
    ).createShader(Rect.fromCircle(center: c, radius: r)));
    final stroke = Paint()..style = PaintingStyle.stroke..strokeWidth = 1;
    for (var i = 0; i < 5; i++) {
      stroke.color = const Color(0xff77f5ef).withValues(alpha: .20 + i * .07);
      canvas.drawCircle(c, r * (.27 + i * .15), stroke);
    }
    for (var i = 0; i < 3; i++) {
      stroke.color = const Color(0xff80dfff).withValues(alpha: .8);
      stroke.strokeWidth = 2;
      canvas.drawArc(Rect.fromCircle(center: c, radius: r * (.52 + i * .15)),
        phase * (i.isEven ? 1 : -1) + i * 2, 1.5, false, stroke);
    }
    stroke.strokeWidth = 1;
    for (var i = 0; i < 60; i++) {
      final a = i * math.pi / 30;
      final v = Offset(math.cos(a), math.sin(a));
      canvas.drawLine(c + v * r * .91, c + v * r * (i % 5 == 0 ? .99 : .95), stroke);
    }
    final core = Paint()..color = const Color(0xffb8fff9)..strokeWidth = 2.4..style = PaintingStyle.stroke;
    final wave = Path()..moveTo(c.dx-r*.27,c.dy);
    for (var i=0;i<=50;i++) {
      final x=i/50;
      final amplitude=active ? .14 : .07;
      wave.lineTo(c.dx+r*(x-.5)*.54,c.dy+math.sin(x*math.pi*8+phase)*math.sin(x*math.pi)*r*amplitude);
    }
    canvas.drawPath(wave,core);
  }
  @override
  bool shouldRepaint(OrbPainter oldDelegate) => oldDelegate.active != active || oldDelegate.motion != motion;
}
