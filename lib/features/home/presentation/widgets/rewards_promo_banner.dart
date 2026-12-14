import 'package:flutter/material.dart';

import 'package:swagportal/core/theme/app_colors.dart';
import 'package:swagportal/core/theme/app_radius.dart';
import 'package:swagportal/core/theme/app_text_styles.dart';

/// Compact in-app promotion built from native widgets (no screenshot asset).
class RewardsPromoBanner extends StatelessWidget {
  const RewardsPromoBanner({required this.onTap, super.key});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.transparent,
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.xl),
      child: Ink(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppRadius.xl),
          gradient: const LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: [Color(0xFFFFF8ED), Color(0xFFFFE9C5)],
          ),
          border: Border.all(color: const Color(0xFFF3E0C0)),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.xl),
          child: Stack(
            children: [
              Positioned(
                right: -12,
                top: -14,
                child: Container(
                  width: 145,
                  height: 145,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: Color(0x44FFFFFF),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 12, 16),
                child: Row(
                  children: [
                    Expanded(
                      flex: 6,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'SWAG SHOP',
                            style: AppTextStyles.tiny.copyWith(
                              color: const Color(0xFF64748B),
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.2,
                            ),
                          ),
                          const SizedBox(height: 7),
                          Text(
                            'Make your points count',
                            style: AppTextStyles.titleMedium.copyWith(
                              color: const Color(0xFF111827),
                              fontWeight: FontWeight.w800,
                              height: 1.12,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Explore rewards and redeem your Swagies.',
                            style: AppTextStyles.caption.copyWith(
                              color: const Color(0xFF52627A),
                              height: 1.3,
                            ),
                          ),
                          const SizedBox(height: 12),
                          FilledButton.icon(
                            onPressed: onTap,
                            iconAlignment: IconAlignment.end,
                            icon: const Icon(
                              Icons.arrow_forward_rounded,
                              size: 17,
                            ),
                            label: const Text('Browse rewards'),
                            style: FilledButton.styleFrom(
                              backgroundColor: AppColors.orange,
                              foregroundColor: const Color(0xFF111827),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 10,
                              ),
                              minimumSize: const Size(0, 40),
                              textStyle: AppTextStyles.caption.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                              shape: const StadiumBorder(),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 6),
                    const Expanded(flex: 4, child: _RewardsIllustration()),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _RewardsIllustration extends StatelessWidget {
  const _RewardsIllustration();

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 142,
    child: Stack(
      alignment: Alignment.center,
      children: [
        Positioned(
          bottom: 8,
          child: Container(
            width: 112,
            height: 25,
            decoration: BoxDecoration(
              color: const Color(0xFFFFD99A),
              borderRadius: BorderRadius.circular(14),
            ),
          ),
        ),
        Positioned(
          bottom: 25,
          left: 2,
          child: Transform.rotate(
            angle: -0.12,
            child: Container(
              width: 80,
              height: 58,
              decoration: BoxDecoration(
                color: const Color(0xFF142943),
                borderRadius: BorderRadius.circular(8),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x1F172033),
                    blurRadius: 8,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: const Center(
                child: Icon(
                  Icons.card_giftcard_rounded,
                  color: AppColors.orange,
                  size: 34,
                ),
              ),
            ),
          ),
        ),
        Positioned(
          right: 0,
          bottom: 16,
          child: Container(
            width: 64,
            height: 53,
            decoration: BoxDecoration(
              color: const Color(0xFFC9894B),
              borderRadius: BorderRadius.circular(7),
              border: Border.all(color: const Color(0xFFE4B47B), width: 2),
            ),
            child: const Center(
              child: Icon(
                Icons.redeem_rounded,
                color: Color(0xFF6B3D17),
                size: 31,
              ),
            ),
          ),
        ),
        const Positioned(
          top: 3,
          right: 19,
          child: Icon(Icons.stars_rounded, color: AppColors.orange, size: 29),
        ),
        const Positioned(
          top: 26,
          left: 5,
          child: Icon(Icons.auto_awesome, color: Color(0xFFFFB52E), size: 17),
        ),
      ],
    ),
  );
}
