import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_text_styles.dart';
import '../../constants/app_constants.dart';
import '../../routes/app_routes.dart';

class TherapyScreen extends StatelessWidget {
  const TherapyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final therapyTypes = [
      {
        'title': 'Speech Therapy',
        'icon': Icons.record_voice_over,
        'color': AppColors.primary,
        'description': 'Helps develop communication and language skills',
        'benefits': [
          'Language development',
          'Articulation',
          'Social communication',
          'Feeding difficulties',
        ],
      },
      {
        'title': 'Occupational Therapy',
        'icon': Icons.back_hand,
        'color': AppColors.accent,
        'description': 'Improves daily living and motor skills',
        'benefits': [
          'Fine motor skills',
          'Sensory processing',
          'Self-care skills',
          'Handwriting',
        ],
      },
      {
        'title': 'Applied Behavior Analysis',
        'icon': Icons.psychology,
        'color': AppColors.info,
        'description': 'Evidence-based therapy for autism spectrum',
        'benefits': [
          'Behavior management',
          'Social skills',
          'Academic skills',
          'Independence',
        ],
      },
      {
        'title': 'Physical Therapy',
        'icon': Icons.directions_run,
        'color': AppColors.success,
        'description': 'Strengthens movement and physical abilities',
        'benefits': [
          'Gross motor skills',
          'Balance & coordination',
          'Strength',
          'Mobility',
        ],
      },
      {
        'title': 'Developmental Therapy',
        'icon': Icons.child_care,
        'color': AppColors.warning,
        'description': 'Supports overall developmental milestones',
        'benefits': [
          'Cognitive development',
          'Emotional regulation',
          'Play skills',
          'Learning',
        ],
      },
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Therapy & Resources')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppConstants.spacingLg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Explore Therapy Options',
                style: AppTextStyles.displaySmall,
              ),
              const SizedBox(height: AppConstants.spacingSm),
              Text(
                'Learn about different therapies that can support your child\'s development',
                style: AppTextStyles.bodyLarge.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: AppConstants.spacingXl),
              ...therapyTypes.map(
                (therapy) => _TherapyCard(
                  title: therapy['title'] as String,
                  icon: therapy['icon'] as IconData,
                  color: therapy['color'] as Color,
                  description: therapy['description'] as String,
                  benefits: therapy['benefits'] as List<String>,
                  onTap: () => Navigator.pushNamed(
                    context,
                    AppRoutes.therapyDetail,
                    arguments: therapy,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TherapyCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color color;
  final String description;
  final List<String> benefits;
  final VoidCallback onTap;

  const _TherapyCard({
    required this.title,
    required this.icon,
    required this.color,
    required this.description,
    required this.benefits,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: AppConstants.spacingMd),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppConstants.radiusLg),
        child: Padding(
          padding: const EdgeInsets.all(AppConstants.spacingLg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(AppConstants.spacingMd),
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(
                        AppConstants.radiusMd,
                      ),
                    ),
                    child: Icon(icon, color: color, size: 32),
                  ),
                  const SizedBox(width: AppConstants.spacingMd),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(title, style: AppTextStyles.titleLarge),
                        Text(
                          description,
                          style: AppTextStyles.bodyMedium.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right),
                ],
              ),
              const SizedBox(height: AppConstants.spacingMd),
              Wrap(
                spacing: AppConstants.spacingSm,
                runSpacing: AppConstants.spacingSm,
                children: benefits
                    .take(3)
                    .map(
                      (benefit) => Chip(
                        label: Text(benefit, style: AppTextStyles.labelSmall),
                        backgroundColor: color.withOpacity(0.1),
                        side: BorderSide.none,
                      ),
                    )
                    .toList(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
