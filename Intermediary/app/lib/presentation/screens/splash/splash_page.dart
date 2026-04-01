import 'package:app/bases/layout/footer_page.dart';
import 'package:flutter/material.dart';
import '../../../core/constans/app_constants.dart';
import '../../../core/constans/app_routes.dart';
import 'package:get/get.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: AppConst.animationDuration);

    // Listener para la animación
    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _navigateAfterDelay();
      }
    });

    // Inicia la animación
    _controller.forward();
  }

  void _navigateAfterDelay() async {
    await Future.delayed(AppConst.splashDelay);
    if (mounted) {
      Get.offAllNamed(AppRoutes.login);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BaseLayout(
      child: Stack(
        children: [
          _buildBackground(),
          _buildAnimatedText(),

          // Botón temporal para diagnóstico (puedes quitarlo después)
          Positioned(
            bottom: 20,
            left: 20,
            child: FloatingActionButton(
              mini: true,
              backgroundColor: Colors.green,
              onPressed: _navigateAfterDelay,
              child: const Icon(Icons.login, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBackground() {
    return Container(decoration: BoxDecoration(image: DecorationImage(image: AssetImage(AppConst.backgroundImagePath), fit: BoxFit.cover)));
  }

  Widget _buildAnimatedText() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Texto principal centrado
          _buildMainText(),
          const SizedBox(height: 8),
          // Widget para alinear el slogan con el texto principal
          _buildSloganAlignedWithMainText(),
        ],
      ),
    );
  }

  Widget _buildSloganAlignedWithMainText() {
    return LayoutBuilder(
      builder: (context, constraints) {
        return Center(
          child: Container(
            // Mismo ancho que el texto principal aproximado
            width: _estimateMainTextWidth(),
            alignment: Alignment.center, // Cambiado a center para centrar todo
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center, // Centra verticalmente
              crossAxisAlignment: CrossAxisAlignment.center, // Centra horizontalmente
              children: [_buildSubtitleText1(), _buildSubtitleText2()],
            ),
          ),
        );
      },
    );
  }

  double _estimateMainTextWidth() {
    // Calcula un ancho aproximado basado en la cantidad de caracteres
    final avgCharWidth = 24.0; // Valor aproximado para tu fuente
    return AppConst.appText.length * avgCharWidth;
  }

  Widget _buildMainText() {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return RichText(
          text: TextSpan(
            style: const TextStyle(
              fontSize: 38,
              fontStyle: FontStyle.italic,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.2,
              fontFamily: 'Roboto',
              shadows: [Shadow(blurRadius: 4, color: Colors.black45, offset: Offset(2, 2))],
            ),
            children: List.generate(
              AppConst.appText.length,
              (index) => TextSpan(
                text: AppConst.appText[index],
                style: TextStyle(
                  color: AppConst.getLetterColor(index, _controller.value),
                  shadows: [
                    Shadow(blurRadius: 10, color: Color.fromRGBO(105, 240, 174, 0.8), offset: Offset.zero),
                    const Shadow(blurRadius: 6, color: Colors.black38, offset: Offset(2, 2)),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildSubtitleText1() {
    return Text(
      AppConst.sloganText,
      style: const TextStyle(
        color: AppConst.textLight,
        fontSize: 20,
        fontWeight: FontWeight.w600,
        shadows: [Shadow(blurRadius: 3, color: Colors.black, offset: Offset(1, 1))],
      ),
    );
  }

  Widget _buildSubtitleText2() {
    return Text(
      AppConst.byText,
      style: TextStyle(
        color: Color(0xFF424242),
        fontSize: 16,
        fontWeight: FontWeight.bold,
        fontStyle: FontStyle.italic,
        shadows: [Shadow(blurRadius: 2, color: Colors.white30, offset: Offset(1, 1))],
      ),
    );
  }
}
