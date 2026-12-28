import 'package:material_ui/material_ui.dart';
import '../models/user_model.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';
import 'login_page.dart';

/// Modern SaaS-style IdeaSpace landing page adapted for Flutter mobile.
class LandingPage extends StatelessWidget {
  final ApiService apiService;
  final void Function(String token, UserModel user, bool rememberMe)
      onAuthenticated;

  const LandingPage({
    super.key,
    required this.apiService,
    required this.onAuthenticated,
  });

  void _openAuth(BuildContext context, {required bool register}) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => LoginPage(
          apiService: apiService,
          onAuthenticated: onAuthenticated,
          initialRegister: register,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          // Subtle white-to-lavender gradient + dotted pattern
          Positioned.fill(
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFFFFFFFF), Color(0xFFF6F2FF), Color(0xFFFFFFFF)],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
              child: CustomPaint(painter: _DotPatternPainter()),
            ),
          ),

          SafeArea(
            child: Column(
              children: [
                // Top Navigation Bar
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                  child: Row(
                    children: [
                      Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          gradient: AppTheme.primaryGradient,
                          borderRadius: BorderRadius.circular(10),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x337C4DFF),
                              blurRadius: 10,
                              offset: Offset(0, 4),
                            ),
                          ],
                        ),
                        alignment: Alignment.center,
                        child: const Text(
                          '✳',
                          style: TextStyle(color: Colors.white, fontSize: 16),
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Text(
                        'IdeaSpace',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.textPrimary,
                          letterSpacing: -0.4,
                        ),
                      ),
                      const Spacer(),
                      OutlinedButton(
                        onPressed: () => _openAuth(context, register: false),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 8,
                          ),
                          side: const BorderSide(color: AppTheme.borderSoft),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: const Text(
                          'Login',
                          style: TextStyle(
                            color: AppTheme.pinkAccent,
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      GestureDetector(
                        onTap: () => _openAuth(context, register: true),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 9,
                          ),
                          decoration: BoxDecoration(
                            gradient: AppTheme.primaryGradient,
                            borderRadius: BorderRadius.circular(10),
                            boxShadow: const [
                              BoxShadow(
                                color: Color(0x337C4DFF),
                                blurRadius: 12,
                                offset: Offset(0, 4),
                              ),
                            ],
                          ),
                          child: const Text(
                            'Get Started',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Scrollable Hero + Floating Cards
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(18, 12, 18, 28),
                    child: Column(
                      children: [
                        // Top Floating Cards Row (Idea Post + Collaboration Request)
                        Row(
                          children: const [
                            Expanded(
                              child: _FloatingPreviewCard(
                                icon: '💡',
                                iconBg: AppTheme.lavenderBg,
                                title: 'Smart Campus',
                                subtitle: '128 likes · Trending',
                              ),
                            ),
                            SizedBox(width: 10),
                            Expanded(
                              child: _FloatingPreviewCard(
                                icon: '🤝',
                                iconBg: AppTheme.mintBg,
                                title: 'Priya joined',
                                subtitle: 'EcoTrack · UI/UX',
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 22),

                        // Centered App Badge with Purple Glow
                        Container(
                          width: 62,
                          height: 62,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: AppTheme.borderSoft),
                            boxShadow: const [
                              BoxShadow(
                                color: Color(0x2E7C4DFF),
                                blurRadius: 24,
                                offset: Offset(0, 10),
                              ),
                            ],
                          ),
                          alignment: Alignment.center,
                          child: ShaderMask(
                            shaderCallback: (bounds) =>
                                AppTheme.primaryGradient.createShader(bounds),
                            child: const Text(
                              '✳',
                              style: TextStyle(
                                fontSize: 30,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 18),

                        // Hero Headline with Purple Gradient Highlight
                        const Text(
                          'Where Great Ideas',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 31,
                            fontWeight: FontWeight.w900,
                            color: AppTheme.textPrimary,
                            height: 1.12,
                            letterSpacing: -0.8,
                          ),
                        ),
                        ShaderMask(
                          shaderCallback: (bounds) =>
                              AppTheme.primaryGradient.createShader(bounds),
                          child: const Text(
                            'Become Reality.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 32,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                              height: 1.15,
                              letterSpacing: -0.8,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),

                        // Subtitle
                        const Text(
                          'Share your ideas, connect with creative minds and build amazing projects together.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 14.5,
                            color: AppTheme.textSecondary,
                            height: 1.5,
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Social Proof Avatars
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            SizedBox(
                              width: 82,
                              height: 28,
                              child: Stack(
                                children: const [
                                  Positioned(
                                    left: 0,
                                    child: _MiniAvatar('A', Color(0xFF7C4DFF)),
                                  ),
                                  Positioned(
                                    left: 18,
                                    child: _MiniAvatar('P', Color(0xFF229A62)),
                                  ),
                                  Positioned(
                                    left: 36,
                                    child: _MiniAvatar('R', Color(0xFFE06D3B)),
                                  ),
                                  Positioned(
                                    left: 54,
                                    child: _MiniAvatar('M', Color(0xFFD64579)),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Text(
                              'Trusted by student innovators',
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                                color: AppTheme.textSecondary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),

                        // Primary Purple Gradient CTA
                        GestureDetector(
                          onTap: () => _openAuth(context, register: true),
                          child: Container(
                            width: double.infinity,
                            height: 52,
                            decoration: BoxDecoration(
                              gradient: AppTheme.primaryGradient,
                              borderRadius: BorderRadius.circular(14),
                              boxShadow: const [
                                BoxShadow(
                                  color: Color(0x407C4DFF),
                                  blurRadius: 20,
                                  offset: Offset(0, 8),
                                ),
                              ],
                            ),
                            alignment: Alignment.center,
                            child: const Text(
                              'Get Started for Free',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 15.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),

                        // Secondary Login Option
                        TextButton(
                          onPressed: () => _openAuth(context, register: false),
                          child: const Text(
                            'Already have an account? Login',
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.pinkAccent,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Decorative Innovation / Creativity / Teamwork Icons
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: const [
                            _DecorBadge(icon: Icons.lightbulb_outline, label: 'Innovate'),
                            SizedBox(width: 12),
                            _DecorBadge(icon: Icons.palette_outlined, label: 'Create'),
                            SizedBox(width: 12),
                            _DecorBadge(icon: Icons.groups_outlined, label: 'Teamwork'),
                          ],
                        ),
                        const SizedBox(height: 18),

                        // Bottom Floating Cards Row (Project Progress + Creative Profile)
                        Row(
                          children: const [
                            Expanded(
                              child: _FloatingPreviewCard(
                                icon: '🚀',
                                iconBg: AppTheme.peachBg,
                                title: 'Campus Connect',
                                subtitle: '75% · 4 members',
                              ),
                            ),
                            SizedBox(width: 10),
                            Expanded(
                              child: _FloatingPreviewCard(
                                icon: '🎨',
                                iconBg: AppTheme.roseBg,
                                title: 'Arun Kumar',
                                subtitle: 'Full-Stack · AI',
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DotPatternPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFD8CFF0).withValues(alpha: 0.45)
      ..style = PaintingStyle.fill;

    const spacing = 22.0;
    for (double x = 10; x < size.width; x += spacing) {
      for (double y = 10; y < size.height; y += spacing) {
        canvas.drawCircle(Offset(x, y), 1.1, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _FloatingPreviewCard extends StatelessWidget {
  final String icon;
  final Color iconBg;
  final String title;
  final String subtitle;

  const _FloatingPreviewCard({
    required this.icon,
    required this.iconBg,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.95),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.borderSoft),
        boxShadow: const [
          BoxShadow(
            color: Color(0x147C4DFF),
            blurRadius: 16,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: BorderRadius.circular(10),
            ),
            alignment: Alignment.center,
            child: Text(icon, style: const TextStyle(fontSize: 18)),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 12.5,
                    color: AppTheme.textPrimary,
                  ),
                ),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppTheme.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniAvatar extends StatelessWidget {
  final String letter;
  final Color color;
  const _MiniAvatar(this.letter, this.color);

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      radius: 13,
      backgroundColor: Colors.white,
      child: CircleAvatar(
        radius: 11,
        backgroundColor: color,
        child: Text(
          letter,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 10,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }
}

class _DecorBadge extends StatelessWidget {
  final IconData icon;
  final String label;
  const _DecorBadge({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.borderSoft),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0D7C4DFF),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: AppTheme.pinkAccent),
          const SizedBox(width: 5),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: AppTheme.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
