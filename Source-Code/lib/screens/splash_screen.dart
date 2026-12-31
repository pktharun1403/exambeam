import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

class ExamBeamSplashScreen extends StatelessWidget {
  const ExamBeamSplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _ExamCalendarLogo(),
            SizedBox(height: 28),
            Text(
              'ExamBeam',
              style: TextStyle(
                color: AppTheme.seed,
                fontSize: 34,
                fontWeight: FontWeight.w800,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'Your exam planner',
              style: TextStyle(color: Color(0xFF6B6261), fontSize: 16),
            ),
            SizedBox(height: 24),
            SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: AppTheme.seed,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ExamCalendarLogo extends StatelessWidget {
  const _ExamCalendarLogo();

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Exam calendar',
      child: SizedBox(
        width: 116,
        height: 116,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              decoration: BoxDecoration(
                color: AppTheme.seed,
                borderRadius: BorderRadius.circular(30),
              ),
              child: const Center(
                child: Icon(
                  Icons.calendar_month_rounded,
                  color: Colors.white,
                  size: 72,
                ),
              ),
            ),
            Positioned(
              right: -6,
              bottom: -6,
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppTheme.seed, width: 2),
                ),
                child: const Icon(
                  Icons.check_rounded,
                  color: AppTheme.seed,
                  size: 25,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
