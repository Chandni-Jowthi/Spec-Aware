import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_text_styles.dart';
import '../../constants/app_constants.dart';
import '../../providers/auth_provider.dart';
import '../../routes/app_routes.dart';

class TherapyDetailScreen extends StatelessWidget {
  const TherapyDetailScreen({super.key});

  Future<void> _saveTip(
    BuildContext context,
    Map<String, dynamic> therapy,
  ) async {
    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      await FirebaseFirestore.instance.collection('saved_resources').add({
        'userId': authProvider.user?.uid,
        'type': 'therapy',
        'title': therapy['title'],
        'timestamp': FieldValue.serverTimestamp(),
      });

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Saved to your resources'),
            backgroundColor: AppColors.success,
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to save: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final therapy =
        ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;

    if (therapy == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Therapy Details')),
        body: const Center(child: Text('No therapy data available')),
      );
    }

    final title = therapy['title'] as String;
    final icon = therapy['icon'] as IconData;
    final color = therapy['color'] as Color;
    final description = therapy['description'] as String;
    final benefits = therapy['benefits'] as List<String>;

    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        actions: [
          IconButton(
            icon: const Icon(Icons.bookmark_border),
            onPressed: () => _saveTip(context, therapy),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AppConstants.spacingXl),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [color, color.withOpacity(0.7)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(AppConstants.spacingLg),
                      decoration: BoxDecoration(
                        color: AppColors.white.withOpacity(0.2),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(icon, size: 64, color: AppColors.white),
                    ),
                    const SizedBox(height: AppConstants.spacingMd),
                    Text(
                      title,
                      style: AppTextStyles.displaySmall.copyWith(
                        color: AppColors.white,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: AppConstants.spacingSm),
                    Text(
                      description,
                      style: AppTextStyles.bodyLarge.copyWith(
                        color: AppColors.white,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),

              Padding(
                padding: const EdgeInsets.all(AppConstants.spacingLg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Benefits
                    Text('Key Benefits', style: AppTextStyles.headlineSmall),
                    const SizedBox(height: AppConstants.spacingMd),
                    ...benefits.map(
                      (benefit) => Card(
                        margin: const EdgeInsets.only(
                          bottom: AppConstants.spacingSm,
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(AppConstants.spacingMd),
                          child: Row(
                            children: [
                              Icon(Icons.check_circle, color: color),
                              const SizedBox(width: AppConstants.spacingMd),
                              Expanded(
                                child: Text(
                                  benefit,
                                  style: AppTextStyles.bodyLarge,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppConstants.spacingXl),

                    // Tips
                    Text('Getting Started', style: AppTextStyles.headlineSmall),
                    const SizedBox(height: AppConstants.spacingMd),
                    _TipCard(
                      number: 1,
                      title: 'Consult a Specialist',
                      description:
                          'Get a professional evaluation to determine if this therapy is right for your child',
                    ),
                    _TipCard(
                      number: 2,
                      title: 'Find Qualified Providers',
                      description:
                          'Look for licensed therapists with experience in pediatric care',
                    ),
                    _TipCard(
                      number: 3,
                      title: 'Set Goals',
                      description:
                          'Work with your therapist to establish clear, achievable goals',
                    ),
                    _TipCard(
                      number: 4,
                      title: 'Practice at Home',
                      description:
                          'Reinforce therapy sessions with activities and exercises at home',
                    ),
                    const SizedBox(height: AppConstants.spacingXl),

                    // Find Provider Button
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () =>
                            Navigator.pushNamed(context, AppRoutes.doctorList),
                        icon: const Icon(Icons.search),
                        label: const Text('Find a Provider'),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TipCard extends StatelessWidget {
  final int number;
  final String title;
  final String description;

  const _TipCard({
    required this.number,
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: AppConstants.spacingMd),
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.spacingLg),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: AppColors.primary,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(
                  '$number',
                  style: AppTextStyles.labelLarge.copyWith(
                    color: AppColors.white,
                  ),
                ),
              ),
            ),
            const SizedBox(width: AppConstants.spacingMd),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppTextStyles.titleMedium),
                  const SizedBox(height: AppConstants.spacingSm),
                  Text(
                    description,
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
