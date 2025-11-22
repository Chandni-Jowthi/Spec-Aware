import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_text_styles.dart';
import '../../constants/app_constants.dart';
import '../../providers/auth_provider.dart';
import '../../providers/screening_provider.dart';
import '../../routes/app_routes.dart';

class ScreeningScreen extends StatefulWidget {
  const ScreeningScreen({super.key});

  @override
  State<ScreeningScreen> createState() => _ScreeningScreenState();
}

class _ScreeningScreenState extends State<ScreeningScreen> {
  String? _selectedAnswer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final screeningProvider = Provider.of<ScreeningProvider>(
        context,
        listen: false,
      );
      final authProvider = Provider.of<AuthProvider>(context, listen: false);

      // Start screening with child age if available
      int? childAge;
      if (authProvider.user?.children != null &&
          authProvider.user!.children!.isNotEmpty) {
        childAge = authProvider.user!.children!.first.ageInMonths;
      }

      screeningProvider.startScreening(childAge: childAge);
    });
  }

  void _handleAnswer(String answer, int points) {
    setState(() => _selectedAnswer = answer);
  }

  void _handleNext() {
    if (_selectedAnswer == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Please select an answer')));
      return;
    }

    final screeningProvider = Provider.of<ScreeningProvider>(
      context,
      listen: false,
    );
    final currentQuestion = screeningProvider.currentQuestion;

    if (currentQuestion != null) {
      final points = currentQuestion.options[_selectedAnswer] ?? 0;
      screeningProvider.answerQuestion(_selectedAnswer!, points);
      setState(() => _selectedAnswer = null);

      // If no more questions, save and show results
      if (!screeningProvider.hasMoreQuestions) {
        _saveScreening();
      }
    }
  }

  void _handlePrevious() {
    final screeningProvider = Provider.of<ScreeningProvider>(
      context,
      listen: false,
    );
    screeningProvider.previousQuestion();
    setState(() => _selectedAnswer = null);
  }

  Future<void> _saveScreening() async {
    final screeningProvider = Provider.of<ScreeningProvider>(
      context,
      listen: false,
    );
    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    String? childName;
    int? childAge;
    if (authProvider.user?.children != null &&
        authProvider.user!.children!.isNotEmpty) {
      childName = authProvider.user!.children!.first.name;
      childAge = authProvider.user!.children!.first.ageInMonths;
    }

    final screeningId = await screeningProvider.saveScreening(
      userId: authProvider.user!.uid,
      childName: childName,
      childAgeMonths: childAge,
    );

    if (screeningId != null && mounted) {
      Navigator.of(context).pushReplacementNamed(
        AppRoutes.screeningResult,
        arguments: screeningProvider.currentScreening,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Screening Assessment'),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: Consumer<ScreeningProvider>(
        builder: (context, screeningProvider, _) {
          if (screeningProvider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (screeningProvider.error != null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.error_outline,
                    size: 64,
                    color: AppColors.error,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Error loading questions',
                    style: AppTextStyles.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    screeningProvider.error!,
                    style: AppTextStyles.bodyMedium,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Go Back'),
                  ),
                ],
              ),
            );
          }

          final currentQuestion = screeningProvider.currentQuestion;
          if (currentQuestion == null) {
            return const Center(child: Text('No questions available'));
          }

          final questionNumber = screeningProvider.currentQuestionIndex + 1;
          final totalQuestions = screeningProvider.questions.length;
          final progress = screeningProvider.progress;

          return SafeArea(
            child: Column(
              children: [
                // Progress indicator
                Container(
                  padding: const EdgeInsets.all(AppConstants.spacingMd),
                  color: AppColors.primary.withOpacity(0.1),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Question $questionNumber of $totalQuestions',
                            style: AppTextStyles.titleMedium,
                          ),
                          Text(
                            '${(progress * 100).toInt()}%',
                            style: AppTextStyles.titleMedium.copyWith(
                              color: AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppConstants.spacingSm),
                      LinearProgressIndicator(
                        value: progress,
                        backgroundColor: AppColors.grey200,
                        valueColor: const AlwaysStoppedAnimation(
                          AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                ),

                // Question content
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(AppConstants.spacingLg),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Category badge
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppConstants.spacingMd,
                            vertical: AppConstants.spacingSm,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(
                              AppConstants.radiusFull,
                            ),
                          ),
                          child: Text(
                            currentQuestion.category,
                            style: AppTextStyles.labelMedium.copyWith(
                              color: AppColors.primary,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),

                        const SizedBox(height: AppConstants.spacingXl),

                        // Question text
                        Text(
                          currentQuestion.question,
                          style: AppTextStyles.displaySmall,
                          textAlign: TextAlign.center,
                        ),

                        const SizedBox(height: AppConstants.spacingXl),

                        // Answer options
                        ...currentQuestion.options.entries.map((option) {
                          final isSelected = _selectedAnswer == option.key;
                          return Padding(
                            padding: const EdgeInsets.only(
                              bottom: AppConstants.spacingMd,
                            ),
                            child: Material(
                              color: isSelected
                                  ? AppColors.primary
                                  : AppColors.white,
                              borderRadius: BorderRadius.circular(
                                AppConstants.radiusMd,
                              ),
                              elevation: isSelected ? 4 : 2,
                              child: InkWell(
                                onTap: () =>
                                    _handleAnswer(option.key, option.value),
                                borderRadius: BorderRadius.circular(
                                  AppConstants.radiusMd,
                                ),
                                child: Container(
                                  padding: const EdgeInsets.all(
                                    AppConstants.spacingLg,
                                  ),
                                  decoration: BoxDecoration(
                                    border: Border.all(
                                      color: isSelected
                                          ? AppColors.primary
                                          : AppColors.grey300,
                                      width: 2,
                                    ),
                                    borderRadius: BorderRadius.circular(
                                      AppConstants.radiusMd,
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      Icon(
                                        isSelected
                                            ? Icons.check_circle
                                            : Icons.radio_button_unchecked,
                                        color: isSelected
                                            ? AppColors.white
                                            : AppColors.grey400,
                                      ),
                                      const SizedBox(
                                        width: AppConstants.spacingMd,
                                      ),
                                      Expanded(
                                        child: Text(
                                          option.key,
                                          style: AppTextStyles.titleMedium
                                              .copyWith(
                                                color: isSelected
                                                    ? AppColors.white
                                                    : AppColors.textPrimary,
                                              ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          );
                        }),
                      ],
                    ),
                  ),
                ),

                // Navigation buttons
                Container(
                  padding: const EdgeInsets.all(AppConstants.spacingMd),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.black.withOpacity(0.05),
                        blurRadius: 10,
                        offset: const Offset(0, -5),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      if (questionNumber > 1)
                        Expanded(
                          child: OutlinedButton(
                            onPressed: _handlePrevious,
                            child: const Text('Previous'),
                          ),
                        ),
                      if (questionNumber > 1)
                        const SizedBox(width: AppConstants.spacingMd),
                      Expanded(
                        flex: 2,
                        child: ElevatedButton(
                          onPressed: _handleNext,
                          child: Text(
                            screeningProvider.hasMoreQuestions
                                ? 'Next'
                                : 'Submit',
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
