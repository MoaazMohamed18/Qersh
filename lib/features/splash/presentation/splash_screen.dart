import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// شاشة البداية: خلفية خضراء + عملة قرش بتلمع + اسم التطبيق.
///
/// الـ Splash الأصلي بتاع أندرويد (launch_background) بيعرض نفس العملة
/// في نفس المكان، فالانتقال بين الاتنين بيبان سلس.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  /// أقل مدة بتفضل فيها الشاشة ظاهرة (الأنيميشن بياخد نفس المدة).
  static const duration = Duration(milliseconds: 2200);

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  static const double _coinSize = 120;

  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: SplashScreen.duration,
  )..forward();

  late final Animation<double> _coinScale = Tween<double>(begin: 0.9, end: 1)
      .animate(CurvedAnimation(
    parent: _controller,
    curve: const Interval(0, 0.35, curve: Curves.easeOutBack),
  ));
  late final Animation<double> _pulse = CurvedAnimation(
    parent: _controller,
    curve: const Interval(0.2, 0.75, curve: Curves.easeOut),
  );
  late final Animation<double> _shine = CurvedAnimation(
    parent: _controller,
    curve: const Interval(0.3, 0.7, curve: Curves.easeInOut),
  );
  late final Animation<double> _text = CurvedAnimation(
    parent: _controller,
    curve: const Interval(0.3, 0.65, curve: Curves.easeOutCubic),
  );
  late final Animation<double> _loader = CurvedAnimation(
    parent: _controller,
    curve: const Interval(0.55, 0.85, curve: Curves.easeOut),
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: const Color(0xFF104C3D),
        systemNavigationBarIconBrightness: Brightness.light,
      ),
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(
          backgroundColor: const Color(0xFF176B55),
          body: Container(
            width: double.infinity,
            height: double.infinity,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFF176B55), Color(0xFF104C3D)],
              ),
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                const _BackgroundRings(),
                AnimatedBuilder(
                  animation: _controller,
                  builder: (context, _) => _buildContent(),
                ),
                Positioned(
                  bottom: 56,
                  child: SafeArea(
                    child: AnimatedBuilder(
                      animation: _loader,
                      builder: (context, _) => Opacity(
                        opacity: _loader.value,
                        child: const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.4,
                            color: Colors.white70,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildContent() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: _coinSize * 1.9,
          height: _coinSize * 1.9,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // حلقة خفيفة بتكبر وتختفي ورا العملة
              Opacity(
                opacity: (1 - _pulse.value) * 0.35,
                child: Container(
                  width: _coinSize * (1 + 0.8 * _pulse.value),
                  height: _coinSize * (1 + 0.8 * _pulse.value),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2),
                  ),
                ),
              ),
              Transform.scale(
                scale: _coinScale.value,
                child: Container(
                  width: _coinSize,
                  height: _coinSize,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withAlpha(71),
                        blurRadius: 28,
                        offset: const Offset(0, 12),
                      ),
                    ],
                  ),
                  child: _ShinyCoin(progress: _shine.value, size: _coinSize),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        Opacity(
          opacity: _text.value,
          child: Transform.translate(
            offset: Offset(0, 16 * (1 - _text.value)),
            child: const Column(
              children: [
                Text(
                  'قرش',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 46,
                    fontWeight: FontWeight.w800,
                    height: 1.2,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  'فلوسك تحت عينك',
                  style: TextStyle(
                    color: Color(0xFFFFE08A),
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// العملة مع لمعة بتعدي عليها بشكل قُطري.
class _ShinyCoin extends StatelessWidget {
  const _ShinyCoin({required this.progress, required this.size});

  final double progress;
  final double size;

  @override
  Widget build(BuildContext context) {
    return ShaderMask(
      blendMode: BlendMode.srcATop,
      shaderCallback: (bounds) => LinearGradient(
        begin: const Alignment(-1, -0.4),
        end: const Alignment(1, 0.4),
        colors: const [
          Color(0x00FFFFFF),
          Color(0x80FFFFFF),
          Color(0x00FFFFFF),
        ],
        stops: const [0.35, 0.5, 0.65],
        transform: _SlidingGradientTransform(-1 + 2 * progress),
      ).createShader(bounds),
      child: Image.asset(
        'assets/images/qersh_mark.png',
        width: size,
        height: size,
        filterQuality: FilterQuality.high,
      ),
    );
  }
}

class _SlidingGradientTransform extends GradientTransform {
  const _SlidingGradientTransform(this.slidePercent);

  final double slidePercent;

  @override
  Matrix4? transform(Rect bounds, {TextDirection? textDirection}) =>
      Matrix4.translationValues(bounds.width * slidePercent, 0, 0);
}

/// دواير شفافة كبيرة في الخلفية للزينة.
class _BackgroundRings extends StatelessWidget {
  const _BackgroundRings();

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final base = size.shortestSide;
    return IgnorePointer(
      child: Stack(
        children: [
          Positioned(
            top: -base * 0.35,
            right: -base * 0.3,
            child: _ring(base * 0.95, 0.06),
          ),
          Positioned(
            bottom: -base * 0.4,
            left: -base * 0.35,
            child: _ring(base * 1.1, 0.05),
          ),
        ],
      ),
    );
  }

  Widget _ring(double diameter, double alpha) => Container(
        width: diameter,
        height: diameter,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white.withAlpha((alpha * 255).round()),
        ),
      );
}
