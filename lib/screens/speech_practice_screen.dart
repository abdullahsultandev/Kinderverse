import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:confetti/confetti.dart';
import '../providers/speech_provider.dart';
import '../widgets/animated_background.dart';
import '../data/speech_practice_data.dart';

class SpeechPracticeScreen extends StatefulWidget {
  final String label;
  final String imageAsset;
  final VoidCallback? onCorrect;

  const SpeechPracticeScreen({
    super.key,
    required this.label,
    required this.imageAsset,
    this.onCorrect,
  });

  @override
  State<SpeechPracticeScreen> createState() => _SpeechPracticeScreenState();
}

class _SpeechPracticeScreenState extends State<SpeechPracticeScreen> {
  late ConfettiController _confettiController;
  late String _currentLabel;
  late String _currentImage;
  late int _currentIndex;
  bool _handledCorrect = false;

  @override
  void initState() {
    super.initState();
    _confettiController = ConfettiController(duration: const Duration(seconds: 1));
    // determine starting index from provided label (fallback to 0)
    _currentIndex = speechItems.indexWhere((e) => e.label == widget.label);
    if (_currentIndex < 0) _currentIndex = 0;
    _currentLabel = speechItems[_currentIndex].label;
    _currentImage = speechItems[_currentIndex].imageAsset;
    // Initialize speech provider when screen loads
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final sp = context.read<SpeechProvider>();
      sp.init();
    });
  }

  @override
  void dispose() {
    _confettiController.dispose();
    super.dispose();
  }

  void _onMicTap() async {
    final sp = context.read<SpeechProvider>();
    if (sp.listening) {
      await sp.stopListening();
      return;
    }
    await sp.startListening(_currentLabel);
  }

  Future<void> _advanceToNext() async {
    _currentIndex = (_currentIndex + 1) % speechItems.length;
    setState(() {
      _currentLabel = speechItems[_currentIndex].label;
      _currentImage = speechItems[_currentIndex].imageAsset;
      _handledCorrect = false;
    });
    // optionally announce the next label
    try {
      await context.read<SpeechProvider>().speak(_currentLabel);
    } catch (_) {}
    // notify external listener if provided
    widget.onCorrect?.call();
  }

  Future<void> _showPicker() async {
    await showModalBottomSheet<void>(
      context: context,
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.all(12.0),
                child: Text('Choose an object', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.deepPurple)),
              ),
              const Divider(height: 1),
              Flexible(
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: speechItems.length,
                  separatorBuilder: (_, _) => const Divider(height: 1),
                  itemBuilder: (ctx, i) {
                    final it = speechItems[i];
                    return ListTile(
                      leading: (it.imageAsset.isNotEmpty)
                          ? Image.asset(
                              it.imageAsset,
                              width: 48,
                              height: 48,
                              fit: BoxFit.contain,
                              errorBuilder:
                                  (context, error, stackTrace) =>
                                      const SizedBox(),
                            )
                          : null,
                      title: Text(it.label, style: const TextStyle(fontWeight: FontWeight.w600)),
                      onTap: () {
                        setState(() {
                          _currentIndex = i;
                          _currentLabel = it.label;
                          _currentImage = it.imageAsset;
                          _handledCorrect = false;
                        });
                        Navigator.pop(context);
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      body: AnimatedBackground(
        child: SafeArea(
          child: Consumer<SpeechProvider>(builder: (context, sp, _) {
          // react to provider changes: if a correct result is detected, play celebration
          // but do NOT auto-advance — user will tap "Next" to proceed.
          if (sp.lastResultCorrect && !_handledCorrect) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              _handledCorrect = true;
              _confettiController.play();
            });
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header matching app style
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Stack(
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: IconButton(
                        icon: Icon(Icons.arrow_back, color: Colors.deepPurple, size: 28),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ),
                    Align(
                      alignment: Alignment.center,
                      child: Text(
                        'Speech Practice',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.deepPurple,
                        ),
                      ),
                    ),
                    Align(
                      alignment: Alignment.centerRight,
                      child: IconButton(
                        icon: const Icon(Icons.list, color: Colors.deepPurple),
                        onPressed: _showPicker,
                      ),
                    ),
                  ],
                ),
              ),

              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Image or placeholder
                      SizedBox(
                        height: 220,
                        child: (_currentImage.isNotEmpty)
                            ? Image.asset(
                                _currentImage,
                                fit: BoxFit.contain,
                                errorBuilder: (context, error, stackTrace) => Center(
                                  child: Text(
                                    _currentLabel,
                                    style: const TextStyle(fontSize: 36, fontWeight: FontWeight.bold, color: Colors.deepPurple),
                                  ),
                                ),
                              )
                            : Center(
                                child: Text(
                                  _currentLabel,
                                  style: const TextStyle(fontSize: 36, fontWeight: FontWeight.bold, color: Colors.deepPurple),
                                ),
                              ),
                      ),
                      const SizedBox(height: 20),
                      Text('Say $_currentLabel', style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.deepPurple)),
                      const SizedBox(height: 12),
                      if (sp.listening)
                        const Text('Listening...', style: TextStyle(color: Colors.green))
                    ],
                  ),
                ),
              ),

              // Mic and feedback area
              Padding(
                padding: const EdgeInsets.only(bottom: 36.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ConfettiWidget(
                      confettiController: _confettiController,
                      blastDirectionality: BlastDirectionality.explosive,
                      shouldLoop: false,
                    ),
                    GestureDetector(
                      onTap: _onMicTap,
                      child: Container(
                        width: 120,
                        height: 120,
                        decoration: BoxDecoration(
                          color: sp.listening ? Colors.redAccent : Colors.deepPurple,
                          shape: BoxShape.circle,
                          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.15), blurRadius: 8)],
                        ),
                        child: Icon(
                          sp.listening ? Icons.mic : Icons.mic_none,
                          color: Colors.white,
                          size: 56,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (sp.lastResultCorrect)
                      const Text('Correct!', style: TextStyle(color: Colors.green, fontSize: 20))
                    else if (sp.lastRecognized.isNotEmpty)
                      const Text('Try again', style: TextStyle(color: Colors.red, fontSize: 18)),
                    const SizedBox(height: 8),
                    ElevatedButton(
                      onPressed: _advanceToNext,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.deepPurple,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                      child: const Text('Next'),
                    ),
                  ],
                ),
              ),
            ],
          );
        }),
        ),
      ),
    );
  }
}
