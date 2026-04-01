import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_text_styles.dart';
import '../core/constants/app_constants.dart';
import '../features/catalog/presentation/pages/catalog_page_bloc.dart';

/// ─────────────────────────────────────────────
/// SPLASH SCREEN
/// Animated brand entry — gradient + logo reveal
/// ─────────────────────────────────────────────
class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> with TickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 0.95, end: 1.05).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    Future.delayed(const Duration(milliseconds: 2800), () {
      if (mounted) {
        Navigator.of(context).pushReplacement(
          PageRouteBuilder(
            pageBuilder: (_, __, ___) => const CatalogPage(),
            transitionDuration: AppConstants.animSlow,
            transitionsBuilder: (_, animation, __, child) {
              return FadeTransition(opacity: animation, child: child);
            },
          ),
        );
      }
    });
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(gradient: AppColors.splashGradient),
        child: SafeArea(
          child: Column(
            children: [
              const Spacer(flex: 2),
              _buildLogoSection(),
              const Spacer(flex: 1),
              _buildTagline(),
              const Spacer(flex: 2),
              _buildLoadingDots(),
              const SizedBox(height: 48),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLogoSection() {
    return Column(
      children: [
        ScaleTransition(
          scale: _pulseAnimation,
          child: Container(
            width: 88,
            height: 88,
            decoration: BoxDecoration(
              color: AppColors.white.withOpacity(0.12),
              borderRadius: BorderRadius.circular(28),
              border: Border.all(color: AppColors.white.withOpacity(0.25), width: 1.5),
              boxShadow: [
                BoxShadow(
                  color: AppColors.navyDark.withOpacity(0.4),
                  blurRadius: 32,
                  offset: const Offset(0, 12),
                ),
              ],
            ),
            child: const Icon(Icons.storefront_rounded, color: AppColors.white, size: 44),
          )
              .animate()
              .scale(
                duration: const Duration(milliseconds: 700),
                curve: Curves.elasticOut,
                begin: const Offset(0.3, 0.3),
              )
              .fadeIn(duration: const Duration(milliseconds: 400)),
        ),
        const SizedBox(height: 24),
        Text('Katalog', style: AppTextStyles.splashTitle)
            .animate()
            .fadeIn(delay: 300.ms, duration: 600.ms)
            .slideY(
              begin: 0.3,
              end: 0,
              delay: 300.ms,
              duration: 500.ms,
              curve: Curves.easeOutCubic,
            ),
      ],
    );
  }

  Widget _buildTagline() {
    return Text('DISCOVER · EXPLORE · SHOP', style: AppTextStyles.splashSubtitle)
        .animate()
        .fadeIn(delay: 700.ms, duration: 600.ms)
        .slideY(begin: 0.2, end: 0, delay: 700.ms, duration: 500.ms, curve: Curves.easeOutCubic);
  }

  Widget _buildLoadingDots() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(3, (index) {
        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 4),
          width: 6,
          height: 6,
          decoration: BoxDecoration(
            color: AppColors.white.withOpacity(0.6),
            shape: BoxShape.circle,
          ),
        )
            .animate(onPlay: (controller) => controller.repeat())
            .fadeIn(delay: Duration(milliseconds: 900 + (index * 150)), duration: 400.ms)
            .then()
            .fadeOut(duration: 400.ms)
            .then()
            .fadeIn(duration: 400.ms);
      }),
    );
  }
}