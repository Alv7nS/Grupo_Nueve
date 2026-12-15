import 'package:flutter/material.dart';

import '../../models/app_user.dart';
import '../../routes/app_routes.dart';
import '../../services/auth_service.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text.dart';

/// Ecrã de abertura: mostra o logótipo da Nuevé ReWare durante ~2 segundos
/// (com uma animação suave) enquanto recupera a sessão guardada.
/// Depois segue para a entrada (iniciar sessão / criar conta), para a app
/// do doador ou para a área do gestor.
///
/// O logótipo é lido de assets/images/brand/logo.png. Se o ficheiro não
/// existir, aparece o nome escrito na letra da marca.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  static const _logo = 'assets/images/brand/logo.png';
  static const _minDuration = Duration(milliseconds: 2200);
  static const _ink = Color(0xFF3C3A38); // cinzento-carvão do logótipo

  late final AnimationController _anim = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  );
  late final Animation<double> _fade = CurvedAnimation(parent: _anim, curve: Curves.easeOut);
  late final Animation<double> _scale = Tween(begin: 0.92, end: 1.0).animate(
    CurvedAnimation(parent: _anim, curve: Curves.easeOutBack),
  );
  late final Animation<double> _taglineFade = CurvedAnimation(
    parent: _anim,
    curve: const Interval(0.5, 1, curve: Curves.easeOut),
  );

  @override
  void initState() {
    super.initState();
    _anim.forward();
    _start();
  }

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  Future<void> _start() async {
    // O logótipo fica visível pelo menos _minDuration, mesmo que a sessão
    // seja recuperada mais depressa.
    final results = await Future.wait<Object?>([
      AuthService.restore(),
      Future<void>.delayed(_minDuration),
    ]);
    if (!mounted) return;
    final user = results.first as AppUser?;
    final route = user == null
        ? AppRoutes.login
        : (user.isManager ? AppRoutes.admin : AppRoutes.shell);
    Navigator.pushReplacementNamed(
      context,
      route,
      arguments: route == AppRoutes.shell ? 0 : null,
    );
  }

  /// Só se o ficheiro do logótipo faltar: nome em maiúsculas, no estilo da marca.
  Widget _wordmark() {
    return const Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'NUEVÉ',
          style: TextStyle(fontFamily: 'serif', fontSize: 52, letterSpacing: 6, color: _ink),
        ),
        SizedBox(height: 4),
        Text('R E W A R E', style: TextStyle(fontSize: 13, letterSpacing: 4, color: _ink)),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    return Scaffold(
      backgroundColor: AppColors.cream,
      body: SafeArea(
        child: Stack(
          children: [
            Center(
              child: FadeTransition(
                opacity: _fade,
                child: ScaleTransition(
                  scale: _scale,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Image.asset(
                        _logo,
                        width: (width * 0.7).clamp(180.0, 360.0),
                        fit: BoxFit.contain,
                        semanticLabel: 'Nuevé ReWare',
                        errorBuilder: (_, __, ___) => _wordmark(),
                      ),
                      const SizedBox(height: 18),
                      FadeTransition(
                        opacity: _taglineFade,
                        child: Text(
                          'Uma nova vida para o seu tecido',
                          style: AppText.bodyMuted.copyWith(letterSpacing: 0.4),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const Positioned(
              left: 0,
              right: 0,
              bottom: 32,
              child: Center(
                child: SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(strokeWidth: 2, color: _ink),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
