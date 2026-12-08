import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';

class NeuralOrb extends StatefulWidget {
  const NeuralOrb({super.key, required this.active, this.listening = false, this.speaking = false, this.level = 0, this.ambient = false, this.size = 260});
  final bool active;
  final bool listening;
  final bool speaking;
  final double level;
  final bool ambient;
  final double size;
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
    if ((widget.active || widget.ambient) && !MediaQuery.disableAnimationsOf(context)) {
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
  Widget build(BuildContext context) => RepaintBoundary(child: SizedBox(width: widget.size, height: widget.size,
    child: CustomPaint(painter: OrbPainter(motion, widget.active, listening: widget.listening, speaking: widget.speaking, level: widget.level))));
}

class OrbPainter extends CustomPainter {
  OrbPainter(this.motion, this.active, {this.listening = false, this.speaking = false, this.level = 0}) : super(repaint: motion);
  final Animation<double> motion;
  final bool active;
  final bool listening;
  final bool speaking;
  final double level;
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
    // Procedural holographic bust, with no external model or texture dependency.
    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.scale(r, r);
    final color = listening ? const Color(0xff6effbd) : speaking ? const Color(0xffb4a0ff) : const Color(0xff77f5ef);
    final mesh = Paint()..color = color..style = PaintingStyle.stroke..strokeWidth = .009;
    final face = Path()
      ..moveTo(-.31,-.38)..quadraticBezierTo(-.24,-.66,0,-.65)
      ..quadraticBezierTo(.24,-.66,.31,-.38)
      ..lineTo(.27,-.05)..quadraticBezierTo(.20,.18,0,.25)
      ..quadraticBezierTo(-.20,.18,-.27,-.05)..close();
    canvas.drawPath(face, Paint()..color = color.withValues(alpha: .08));
    canvas.drawPath(face, mesh);
    final shoulders = Path()..moveTo(-.12,.21)..lineTo(-.14,.36)
      ..lineTo(-.42,.47)..quadraticBezierTo(-.56,.51,-.60,.68)
      ..lineTo(.60,.68)..quadraticBezierTo(.56,.51,.42,.47)
      ..lineTo(.14,.36)..lineTo(.12,.21);
    canvas.drawPath(shoulders, mesh);
    canvas.save();
    canvas.clipPath(face);
    mesh.color = color.withValues(alpha: .27);
    for (var i = -5; i <= 5; i++) {
      final x = i * .06;
      canvas.drawLine(Offset(x,-.66),Offset(x*.45,.25),mesh);
    }
    for (var i = 0; i < 13; i++) {
      final y = -.65 + i * .075;
      canvas.drawLine(Offset(-.35,y),Offset(.35,y),mesh);
    }
    final scan = -.65 + motion.value * .9;
    canvas.drawRect(Rect.fromLTWH(-.35,scan,.7,.05), Paint()..color=color.withValues(alpha: .2));
    canvas.restore();
    mesh.color = color;
    mesh.strokeWidth = .017;
    for (final x in [-.14,.14]) {
      canvas.drawLine(Offset(x-.065,-.27),Offset(x+.065,-.27),mesh);
      canvas.drawCircle(Offset(x,-.27),.022,Paint()..color=color);
    }
    final mouth = speaking ? .018 + .022 * (1 + math.sin(phase*18)) : .012;
    canvas.drawOval(Rect.fromCenter(center: const Offset(0,.055),width:.15,height:mouth),mesh);
    canvas.drawLine(const Offset(0,-.23),const Offset(-.035,-.055),mesh);
    canvas.drawLine(const Offset(-.035,-.055),const Offset(.025,-.055),mesh);
    final amplitude = listening ? .12 * level : active ? .045 : .015;
    final wave = Path()..moveTo(-.48,.81);
    for (var i=0;i<=60;i++) {
      final x=i/60;
      wave.lineTo(-.48+x*.96,.81+math.sin(x*math.pi*12+phase*6)*math.sin(x*math.pi)*amplitude);
    }
    canvas.drawPath(wave,mesh);
    canvas.restore();
  }
  @override
  bool shouldRepaint(OrbPainter oldDelegate) => oldDelegate.active != active || oldDelegate.motion != motion || oldDelegate.listening != listening || oldDelegate.speaking != speaking || oldDelegate.level != level;
}
