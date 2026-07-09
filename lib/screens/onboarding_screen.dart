import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../widgets/widgets.dart';
import 'login_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _controller = PageController();
  int _currentPage = 0;

  final List<Map<String, String>> _pages = [
    {
      'icon': '🗺️',
      'title': 'Rotanı Sen Belirle',
      'subtitle':
          'Sadece mesafeyi söyle. 5 km mi, 10 km mi? Sana özel rota hemen hazır.',
    },
    {
      'icon': '📖',
      'title': 'Her Adımda Bir Hikaye',
      'subtitle':
          'Yürüdükçe bulunduğun bölgenin tarihi ve kültürel hikayelerini keşfet.',
    },
    {
      'icon': '🔥',
      'title': 'Motive Kal',
      'subtitle':
          'Günlük seriler, rozetler ve istatistiklerle yürüyüş alışkanlığı kazan.',
    },
  ];

  Future<void> _completeOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('onboarding_complete', true);
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      body: SafeArea(
        child: Column(
          children: [
            // Sayfa göstergesi
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: List.generate(
                      _pages.length,
                      (i) => AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        margin: const EdgeInsets.only(right: 6),
                        width: _currentPage == i ? 24 : 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: _currentPage == i ? kGreen : kBorder,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: _completeOnboarding,
                    child: const Text('Geç',
                        style: TextStyle(color: kMuted, fontSize: 14)),
                  ),
                ],
              ),
            ),

            // Sayfalar
            Expanded(
              child: PageView.builder(
                controller: _controller,
                onPageChanged: (i) => setState(() => _currentPage = i),
                itemCount: _pages.length,
                itemBuilder: (context, index) {
                  final page = _pages[index];
                  return Padding(
                    padding: const EdgeInsets.all(32),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 120, height: 120,
                          decoration: BoxDecoration(
                            color: kGreenPale,
                            borderRadius: BorderRadius.circular(32),
                          ),
                          child: Center(
                            child: Text(page['icon']!,
                                style: const TextStyle(fontSize: 56)),
                          ),
                        ),
                        const SizedBox(height: 48),
                        Text(page['title']!,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                                color: kInk,
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                                height: 1.2)),
                        const SizedBox(height: 16),
                        Text(page['subtitle']!,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                                color: kMuted,
                                fontSize: 16,
                                height: 1.6)),
                      ],
                    ),
                  );
                },
              ),
            ),

            // Alt buton
            Padding(
              padding: const EdgeInsets.all(24),
              child: _currentPage == _pages.length - 1
                  ? GreenButton(
                      label: 'Başlayalım →',
                      isLoading: false,
                      onPressed: _completeOnboarding,
                    )
                  : GreenButton(
                      label: 'Devam Et',
                      isLoading: false,
                      onPressed: () {
                        _controller.nextPage(
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeInOut,
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}