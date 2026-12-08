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
    // Layered human portrait with independently animated head, eyes and torso.
    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.scale(r, r);
    final color = listening ? const Color(0xff6effbd) : speaking ? const Color(0xffb4a0ff) : const Color(0xff77f5ef);
    final mesh = Paint()..color = color..style = PaintingStyle.stroke..strokeWidth = .008;
    final breath = math.sin(phase * 3) * .013;
    final turn = math.sin(phase) * .055;
    final tilt = math.sin(phase * 2) * .035;
    // Torso and high-collar futuristic suit.
    final suit = Path()..moveTo(-.13,.18)..lineTo(-.15,.34)
      ..cubicTo(-.25,.39,-.51,.39,-.60,.59)
      ..lineTo(-.66,.78)..quadraticBezierTo(0,.88,.66,.78)
      ..lineTo(.60,.59)..cubicTo(.51,.39,.25,.39,.15,.34)
      ..lineTo(.13,.18)..close();
    canvas.save();
    canvas.translate(0, breath);
    canvas.drawPath(suit, Paint()..shader = const LinearGradient(
      colors: [Color(0xff183f58),Color(0xff071827),Color(0xff20536b)],
      ).createShader(const Rect.fromLTRB(-.65,.18,.65,.83)));
    canvas.drawPath(suit,mesh);
    for (final side in [-1.0,1.0]) {
      final seam = Path()..moveTo(side*.13,.34)..lineTo(side*.23,.54)
        ..lineTo(side*.09,.78)..moveTo(side*.23,.54)..lineTo(side*.53,.48);
      canvas.drawPath(seam,mesh);
      canvas.drawLine(Offset(side*.43,.59),Offset(side*.52,.69),mesh);
    }
    canvas.restore();
    // Neck and face move together, while shoulders breathe separately.
    canvas.save();
    canvas.translate(turn,breath);
    canvas.rotate(tilt);
    final neck = Path()..moveTo(-.14,.06)..lineTo(-.12,.34)
      ..quadraticBezierTo(0,.42,.12,.34)..lineTo(.14,.06)..close();
    canvas.drawPath(neck,Paint()..shader = const LinearGradient(
      colors: [Color(0xff173e51),Color(0xff6596a1),Color(0xff143344)],
      ).createShader(const Rect.fromLTRB(-.15,.06,.15,.40)));
    final face = Path()..moveTo(-.29,-.39)
      ..cubicTo(-.32,-.61,-.16,-.72,0,-.71)
      ..cubicTo(.18,-.72,.32,-.60,.29,-.39)
      ..lineTo(.26,-.14)..quadraticBezierTo(.24,-.025,.16,.09)
      ..quadraticBezierTo(.08,.21,0,.22)
      ..quadraticBezierTo(-.08,.21,-.16,.09)
      ..quadraticBezierTo(-.24,-.025,-.26,-.14)..close();
    // Ears, skin shading and rim light establish a human silhouette.
    for(final side in [-1.0,1.0]) {
      canvas.drawOval(Rect.fromCenter(center:Offset(side*.285,-.23),width:.085,height:.19),
        Paint()..color=const Color(0xff47798b));
    }
    canvas.drawPath(face,Paint()..shader = const RadialGradient(
      center: Alignment(-.32,-.34), radius:.85,
      colors:[Color(0xffc1dfe0),Color(0xff729caa),Color(0xff315568),Color(0xff122c40)],
      stops:[0,.35,.72,1],
    ).createShader(const Rect.fromLTRB(-.31,-.73,.31,.23)));
    canvas.drawPath(face,mesh);
    // Hair is a separate shaded shape, not a wireframe.
    final hair=Path()..moveTo(-.29,-.37)..cubicTo(-.40,-.67,-.18,-.80,.04,-.76)
      ..cubicTo(.29,-.78,.36,-.59,.29,-.37)
      ..quadraticBezierTo(.20,-.48,.18,-.60)
      ..quadraticBezierTo(-.01,-.49,-.20,-.57)
      ..quadraticBezierTo(-.25,-.47,-.29,-.37)..close();
    canvas.drawPath(hair,Paint()..shader=const LinearGradient(
      colors:[Color(0xff1e5064),Color(0xff071928)],
      ).createShader(const Rect.fromLTRB(-.35,-.78,.35,-.35)));
    canvas.drawPath(hair,mesh);
    final detail=Paint()..color=const Color(0xff244451)..strokeWidth=.013..style=PaintingStyle.stroke;
    // Natural blink with a short closed-eye interval twice per cycle.
    final blinkCycle=(motion.value*2)%1;
    final blink=blinkCycle>.93 ? (1-math.sin((blinkCycle-.93)/.07*math.pi)).clamp(.06,1.0).toDouble() : 1.0;
    for(final side in [-1.0,1.0]) {
      final x=side*.13;
      final brow=Path()..moveTo(x-.075,-.365)..quadraticBezierTo(x,-.395,x+.075,-.36);
      canvas.drawPath(brow,detail);
      final eye=Rect.fromCenter(center:Offset(x,-.29),width:.125,height:.054*blink);
      canvas.drawOval(eye,Paint()..color=const Color(0xffd8edf0));
      canvas.save();
      final clip=Path()..addOval(eye);
      canvas.clipPath(clip);
      canvas.drawCircle(Offset(x+turn*.35,-.29),.025,Paint()..color=const Color(0xff387e99));
      canvas.drawCircle(Offset(x+turn*.35,-.29),.012,Paint()..color=const Color(0xff061323));
      canvas.drawCircle(Offset(x-.008+turn*.35,-.30),.006,Paint()..color=const Color(0xffd9ffff));
      canvas.restore();
      canvas.drawOval(eye,detail);
    }
    final nose=Path()..moveTo(.006,-.275)..quadraticBezierTo(.018,-.19,-.029,-.13)
      ..quadraticBezierTo(0,-.107,.045,-.133);
    canvas.drawPath(nose,detail);
    final mouthHeight=speaking ? .025+.045*(.5+.5*math.sin(phase*24)) : .017;
    final lips=Path()..moveTo(-.08,-.025)..quadraticBezierTo(0,-.055,.08,-.025)
      ..quadraticBezierTo(0,-.025+mouthHeight,-.08,-.025)..close();
    canvas.drawPath(lips,Paint()..color=const Color(0xff294653));
    canvas.drawPath(lips,detail);
    // Holographic scan and transparent light treatment.
    canvas.save();
    canvas.clipPath(face);
    final scan=-.72+motion.value*.96;
    canvas.drawRect(Rect.fromLTWH(-.32,scan,.64,.035),Paint()..color=color.withValues(alpha:.22));
    final scanPaint=Paint()..color=color.withValues(alpha:.075)..strokeWidth=.004;
    for(var i=0;i<24;i++) {
      final y=-.70+i*.04;
      canvas.drawLine(Offset(-.32,y),Offset(.32,y),scanPaint);
    }
    canvas.restore();
    canvas.restore();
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
