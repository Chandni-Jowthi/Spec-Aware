import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:geolocator/geolocator.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_text_styles.dart';
import '../../constants/app_constants.dart';
import '../../providers/auth_provider.dart';

class EmergencyScreen extends StatelessWidget {
  const EmergencyScreen({super.key});

  Future<void> _makeEmergencyCall() async {
    final uri = Uri.parse('tel:${AppConstants.emergencyHotline}');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  Future<void> _sendSOS(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Send SOS'),
        content: const Text(
          'This will send your location and an SOS alert. Continue?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.emergency,
            ),
            child: const Text('Send SOS'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      try {
        Position? position;
        try {
          final permission = await Geolocator.checkPermission();
          if (permission == LocationPermission.denied) {
            await Geolocator.requestPermission();
          }
          position = await Geolocator.getCurrentPosition();
        } catch (e) {
          position = null;
        }

        final authProvider = Provider.of<AuthProvider>(context, listen: false);
        await FirebaseFirestore.instance.collection('sos_requests').add({
          'userId': authProvider.user?.uid,
          'userName': authProvider.user?.name,
          'timestamp': FieldValue.serverTimestamp(),
          'latitude': position?.latitude,
          'longitude': position?.longitude,
          'status': 'active',
        });

        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('SOS alert sent successfully'),
              backgroundColor: AppColors.success,
            ),
          );
        }
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Failed to send SOS: $e'),
              backgroundColor: AppColors.error,
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Emergency Help'),
        backgroundColor: AppColors.emergency,
        foregroundColor: AppColors.white,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppConstants.spacingLg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Emergency Call Button
              Container(
                padding: const EdgeInsets.all(AppConstants.spacingXl),
                decoration: BoxDecoration(
                  color: AppColors.emergency,
                  borderRadius: BorderRadius.circular(AppConstants.radiusLg),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.emergency.withOpacity(0.3),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    const Icon(Icons.phone, size: 64, color: AppColors.white),
                    const SizedBox(height: AppConstants.spacingMd),
                    Text(
                      'Call Emergency',
                      style: AppTextStyles.displaySmall.copyWith(
                        color: AppColors.white,
                      ),
                    ),
                    const SizedBox(height: AppConstants.spacingSm),
                    Text(
                      AppConstants.emergencyHotline,
                      style: AppTextStyles.headlineLarge.copyWith(
                        color: AppColors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: AppConstants.spacingLg),
                    ElevatedButton(
                      onPressed: _makeEmergencyCall,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.white,
                        foregroundColor: AppColors.emergency,
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppConstants.spacingXl,
                          vertical: AppConstants.spacingMd,
                        ),
                      ),
                      child: const Text('Call Now'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppConstants.spacingLg),
              ElevatedButton.icon(
                onPressed: () => _sendSOS(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.warning,
                  padding: const EdgeInsets.all(AppConstants.spacingLg),
                ),
                icon: const Icon(Icons.sos),
                label: const Text('Send SOS Alert'),
              ),
              const SizedBox(height: AppConstants.spacingXl),
              Text('Quick Calming Tips', style: AppTextStyles.headlineSmall),
              const SizedBox(height: AppConstants.spacingMd),
              _TipCard(
                icon: Icons.volume_off,
                title: 'Reduce Noise',
                description: 'Move to a quiet, calm environment',
              ),
              _TipCard(
                icon: Icons.spa,
                title: 'Stay Calm',
                description: 'Take deep breaths and speak softly',
              ),
              _TipCard(
                icon: Icons.toys,
                title: 'Comfort Items',
                description: 'Offer favorite toy or blanket',
              ),
              _TipCard(
                icon: Icons.lightbulb_outline,
                title: 'Adjust Lighting',
                description: 'Dim lights if sensory sensitive',
              ),
              const SizedBox(height: AppConstants.spacingXl),
              Text('Crisis Resources', style: AppTextStyles.headlineSmall),
              const SizedBox(height: AppConstants.spacingMd),
              _ResourceCard(
                icon: Icons.message,
                title: 'Crisis Text Line',
                subtitle: 'Text "HELLO" to ${AppConstants.crisisTextLine}',
                onTap: () async {
                  final uri = Uri.parse('sms:${AppConstants.crisisTextLine}');
                  if (await canLaunchUrl(uri)) await launchUrl(uri);
                },
              ),
              _ResourceCard(
                icon: Icons.local_hospital,
                title: 'Nearest Hospital',
                subtitle: 'Find emergency medical care',
                onTap: () async {
                  final uri = Uri.parse(
                    'https://www.google.com/maps/search/hospital+near+me',
                  );
                  if (await canLaunchUrl(uri))
                    await launchUrl(uri, mode: LaunchMode.externalApplication);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TipCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;
  const _TipCard({
    required this.icon,
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: AppConstants.spacingSm),
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.spacingMd),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(AppConstants.spacingSm),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(AppConstants.radiusSm),
              ),
              child: Icon(icon, color: AppColors.primary),
            ),
            const SizedBox(width: AppConstants.spacingMd),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppTextStyles.titleMedium),
                  Text(
                    description,
                    style: AppTextStyles.bodySmall.copyWith(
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

class _ResourceCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  const _ResourceCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: AppConstants.spacingSm),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(AppConstants.spacingSm),
          decoration: BoxDecoration(
            color: AppColors.info.withOpacity(0.1),
            borderRadius: BorderRadius.circular(AppConstants.radiusSm),
          ),
          child: Icon(icon, color: AppColors.info),
        ),
        title: Text(title, style: AppTextStyles.titleMedium),
        subtitle: Text(subtitle, style: AppTextStyles.bodySmall),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: onTap,
      ),
    );
  }
}
