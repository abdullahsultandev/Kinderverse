import 'package:flutter/material.dart';

import '../widgets/animated_background.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AnimatedBackground(
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: 12,
                  horizontal: 8,
                ),
                child: Stack(
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: IconButton(
                        icon: const Icon(
                          Icons.arrow_back,
                          color: Colors.deepPurple,
                          size: 28,
                        ),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ),
                    const Align(
                      alignment: Alignment.center,
                      child: Text(
                        'Privacy Policy',
                        style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                          color: Colors.deepPurple,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                  children: const [
                    _IntroCard(),
                    SizedBox(height: 16),
                    _PolicySection(
                      title: 'Information We Collect',
                      body:
                          'Learn Play does not require users to create an account or submit personal details such as name, email address, or home address.\n\nThe app stores limited progress data on the device, such as quiz scores, stars, and quiz history, so children can continue using the app and see their rewards.\n\nIf Speech Practice is used, the app requests microphone access only while that feature is active. The app does not store microphone recordings itself.',
                    ),
                    SizedBox(height: 16),
                    _PolicySection(
                      title: 'How Information Is Used',
                      body:
                          'Any locally stored progress data is used only to support the app experience, including remembering quiz results and rewards.\n\nMicrophone input is used only to help the Speech Practice feature recognize spoken words and give feedback inside the app.',
                    ),
                    SizedBox(height: 16),
                    _PolicySection(
                      title: 'Permissions',
                      body:
                          'Microphone: used only for the Speech Practice feature when the user taps the microphone button.\n\nInternet: used to load online poem videos and other content that depends on a network connection.',
                    ),
                    SizedBox(height: 16),
                    _PolicySection(
                      title: 'Third-Party Services',
                      body:
                          'Learn Play may rely on device speech recognition services and YouTube to provide some features. Those third-party services may process data according to their own privacy policies.\n\nThe app itself does not sell personal information and does not use its own analytics or advertising SDKs.',
                    ),
                    SizedBox(height: 16),
                    _PolicySection(
                      title: 'Children\'s Privacy',
                      body:
                          'Learn Play is designed for educational use by children. We aim to collect as little information as possible and keep the experience focused on learning activities. Parents and guardians should supervise use of features that rely on microphone access or online video services.',
                    ),
                    SizedBox(height: 16),
                    _PolicySection(
                      title: 'Data Retention and Control',
                      body:
                          'Progress data stays on the device unless it is removed by clearing the app\'s data or uninstalling the app. The app does not maintain user accounts or remote profile data.',
                    ),
                    SizedBox(height: 16),
                    _PolicySection(
                      title: 'Contact',
                      body:
                          'For privacy questions about Learn Play, please use the developer contact information listed on the Play Store page.',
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

class _IntroCard extends StatelessWidget {
  const _IntroCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.white.withValues(alpha: 0.95),
            const Color(0xFFF5EEFF),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.deepPurple.withValues(alpha: 0.10),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.privacy_tip_rounded,
                color: Colors.deepPurple,
                size: 30,
              ),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Learn Play Privacy Policy',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: Colors.deepPurple,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 12),
          Text(
            'Last updated: April 26, 2026',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Colors.deepPurple,
            ),
          ),
          SizedBox(height: 12),
          Text(
            'This Privacy Policy explains what information Learn Play uses, how that information supports the app experience, and how permissions such as microphone and internet access are handled.',
            style: TextStyle(
              fontSize: 16,
              height: 1.5,
              color: Color(0xFF4A4A68),
            ),
          ),
        ],
      ),
    );
  }
}

class _PolicySection extends StatelessWidget {
  final String title;
  final String body;

  const _PolicySection({required this.title, required this.body});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.65),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: Colors.deepPurple,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            body,
            style: const TextStyle(
              fontSize: 15,
              height: 1.6,
              color: Color(0xFF4A4A68),
            ),
          ),
        ],
      ),
    );
  }
}
