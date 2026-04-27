import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;

class OnboardingScreen extends StatefulWidget {
  final VoidCallback onComplete;

  const OnboardingScreen({super.key, required this.onComplete});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen>
    with SingleTickerProviderStateMixin {
  List<String> _paragraphs = [];
  int _currentIndex = 0;
  bool _showText = false;
  bool _loading = true;
  late AnimationController _fadeController;
  late Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _fadeAnim = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeIn,
    );
    _loadText();
  }

  Future<void> _loadText() async {
    final text = await rootBundle.loadString('assets/leadin.txt');
    final segments = text
        .split('\n\n')
        .map((p) => p.replaceAll('\n', '').trim())
        .where((p) => p.isNotEmpty)
        .toList();
    setState(() {
      _paragraphs = segments;
      _loading = false;
    });
    _showCurrentParagraph();
  }

  void _showCurrentParagraph() {
    _showText = true;
    _fadeController.forward(from: 0);
  }

  void _onTap() {
    if (_currentIndex < _paragraphs.length - 1) {
      setState(() {
        _currentIndex++;
        _showText = false;
      });
      _showCurrentParagraph();
    }
  }

  @override
  void dispose() {
    _fadeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final isLast = _currentIndex >= _paragraphs.length - 1;

    return Scaffold(
      body: GestureDetector(
        onTap: isLast ? null : _onTap,
        child: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color(0xFF0D1B2A),
                Color(0xFF1B2838),
                Color(0xFF415A77),
              ],
            ),
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 48),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (_currentIndex == 0) ...[
                    const Text(
                      '人生打卡系统',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        letterSpacing: 4,
                      ),
                    ),
                    const SizedBox(height: 48),
                  ],
                  Expanded(
                    child: Center(
                      child: AnimatedOpacity(
                        opacity: _showText ? 1.0 : 0.0,
                        duration: const Duration(milliseconds: 800),
                        curve: Curves.easeIn,
                        child: FadeTransition(
                          opacity: _fadeAnim,
                          child: Text(
                            _paragraphs[_currentIndex],
                            style: const TextStyle(
                              fontSize: 18,
                              height: 1.8,
                              color: Color(0xFFE0E1DD),
                              letterSpacing: 1,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  if (isLast)
                    SizedBox(
                      width: 200,
                      height: 48,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFE0E1DD),
                          foregroundColor: const Color(0xFF0D1B2A),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(24),
                          ),
                        ),
                        onPressed: widget.onComplete,
                        child: const Text(
                          '开始游戏',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 2,
                          ),
                        ),
                      ),
                    )
                  else
                    const Text(
                      '点击继续',
                      style: TextStyle(
                        color: Color(0x80E0E1DD),
                        fontSize: 14,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
