import 'package:flutter/material.dart';
import '../../../core/theme/neon_tokens.dart';
import '../../../core/widgets/neon_border.dart';
import '../../../core/widgets/neon_button.dart';
import '../../../core/widgets/neon_card.dart';
import '../../../core/widgets/neon_loading.dart';
import '../../../core/widgets/neon_text_field.dart';

/// Demo screen showcasing the Dark Cyberpunk Neon UI components from DESIGN.MD.
class NeonShowcaseScreen extends StatefulWidget {
  const NeonShowcaseScreen({super.key});

  @override
  State<NeonShowcaseScreen> createState() => _NeonShowcaseScreenState();
}

class _NeonShowcaseScreenState extends State<NeonShowcaseScreen> {
  final _textController = TextEditingController();
  int _selectedTab = 0;

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  void _showNeonSheet() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(NeonTokens.space16),
        child: NeonBorder(
          duration: NeonTokens.durationDialog,
          radius: NeonTokens.radiusCard,
          fillColor: NeonTokens.surface,
          padding: const EdgeInsets.all(NeonTokens.space24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Neon Bottom Sheet (6s loop)',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: NeonTokens.weightHeading,
                  color: NeonTokens.textPrimary,
                ),
              ),
              const SizedBox(height: NeonTokens.space8),
              const Text(
                'Solid surface #0A0A0F with slow rotating neon border.',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: NeonTokens.weightBody,
                  color: NeonTokens.textSecondary,
                ),
              ),
              const SizedBox(height: NeonTokens.space24),
              NeonButton(
                label: 'Close',
                isPrimary: false,
                onPressed: () => Navigator.pop(ctx),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NeonTokens.background,
      appBar: AppBar(
        title: const Text('Neon UI Showcase'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(NeonTokens.space16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 1. Animated NeonCard (4s loop)
              const NeonCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Active Neon Card',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: NeonTokens.weightHeading,
                            color: NeonTokens.textPrimary,
                          ),
                        ),
                        Text(
                          '60 FPS',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: NeonTokens.weightMetric,
                            color: NeonTokens.neonGreen,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: NeonTokens.space8),
                    Text(
                      'Pure #000000 screen background, #0A0A0F solid card fill, '
                      '4s SweepGradient border with outer colored glow.',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: NeonTokens.weightBody,
                        color: NeonTokens.textSecondary,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: NeonTokens.space24),

              // 2. Primary CTA & Secondary Button
              NeonButton(
                label: 'Primary Neon CTA (2s)',
                icon: Icons.bolt_rounded,
                onPressed: _showNeonSheet,
              ),
              const SizedBox(height: NeonTokens.space12),
              NeonButton(
                label: 'Secondary Idle Button',
                isPrimary: false,
                onPressed: () {},
              ),
              const SizedBox(height: NeonTokens.space24),

              // 3. TextField (Idle -> Focus -> NeonBorder)
              NeonTextField(
                controller: _textController,
                labelText: 'Focus me for Neon Border',
                hintText: 'Type something...',
                prefixIcon: Icons.edit_rounded,
              ),
              const SizedBox(height: NeonTokens.space24),

              // 4. Neon Loading Indicator
              const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  NeonLoading(),
                  SizedBox(width: NeonTokens.space16),
                  Text(
                    'SweepGradient Neon Spinner',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: NeonTokens.weightBody,
                      color: NeonTokens.textSecondary,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: NeonTokens.background,
          border: Border(
            top: BorderSide(color: NeonTokens.borderIdle, width: 1.0),
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: NeonTokens.space12,
              vertical: NeonTokens.space8,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildNavTab(0, Icons.home_rounded, 'Home'),
                _buildNavTab(1, Icons.calendar_month_rounded, 'Timeline'),
                _buildNavTab(2, Icons.people_rounded, 'Crew'),
                _buildNavTab(3, Icons.person_rounded, 'Profile'),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavTab(int index, IconData icon, String label) {
    final isSelected = _selectedTab == index;
    final color = isSelected ? NeonTokens.neonCyan : NeonTokens.textSecondary;

    return InkWell(
      onTap: () => setState(() => _selectedTab = index),
      borderRadius: BorderRadius.circular(NeonTokens.radiusButton),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: NeonTokens.space16,
          vertical: NeonTokens.space8,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: color,
              shadows: isSelected
                  ? [
                      Shadow(
                        color: NeonTokens.neonCyan.withValues(alpha: 0.7),
                        blurRadius: NeonTokens.glowBlur,
                      ),
                    ]
                  : null,
            ),
            const SizedBox(height: NeonTokens.space4),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: isSelected
                    ? NeonTokens.weightHeading
                    : NeonTokens.weightBody,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
