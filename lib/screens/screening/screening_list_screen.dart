import 'package:flutter/material.dart';
import '../../constants/app_text_styles.dart';
import '../../routes/app_routes.dart';

class ScreeningListScreen extends StatelessWidget {
  const ScreeningListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Screenings')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.assessment, size: 80),
            const SizedBox(height: 16),
            Text('No screenings yet', style: AppTextStyles.headlineMedium),
            const SizedBox(height: 8),
            Text(
              'Tap the button below to start your first screening',
              style: AppTextStyles.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () {
                Navigator.pushNamed(context, AppRoutes.screening);
              },
              icon: const Icon(Icons.add),
              label: const Text('Start Screening'),
            ),
          ],
        ),
      ),
    );
  }
}
