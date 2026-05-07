import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/app_provider.dart';
import '../models/word_model.dart';

class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  bool _quizStarted = false;
  int _currentQuestionIndex = 0;
  int _selectedOptionIndex = -1;
  int _score = 0;
  bool _isAnswered = false;
  bool _quizFinished = false;

  List<WordModel> _quizWords = [];
  List<String> _currentOptions = [];
  String _correctAnswer = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _prepareQuiz();
    });
  }

  void _prepareQuiz() {
    final allWords = context.read<AppProvider>().words;
    if (allWords.length >= 4) {
      _quizWords = List.from(allWords)..shuffle();
      if (_quizWords.length > 10) {
        _quizWords = _quizWords.sublist(0, 10);
      }
      _generateQuestion();
    }
  }

  void _generateQuestion() {
    if (_currentQuestionIndex >= _quizWords.length) {
      setState(() {
        _quizFinished = true;
      });
      return;
    }

    final currentWord = _quizWords[_currentQuestionIndex];
    _correctAnswer = currentWord.meaning;

    List<String> distractions = context
        .read<AppProvider>()
        .words
        .where((w) => w.meaning != _correctAnswer)
        .map((w) => w.meaning)
        .toList();
    
    distractions.shuffle();
    distractions = distractions.take(3).toList();

    _currentOptions = [_correctAnswer, ...distractions];
    _currentOptions.shuffle();

    setState(() {
      _selectedOptionIndex = -1;
      _isAnswered = false;
    });
  }

  void _handleOptionSelect(int index) {
    if (_isAnswered) return;

    final currentWord = _quizWords[_currentQuestionIndex];
    bool isCorrect = _currentOptions[index] == _correctAnswer;

    setState(() {
      _selectedOptionIndex = index;
      _isAnswered = true;
      if (isCorrect) {
        _score++;
      }
    });

    context.read<AppProvider>().updateWordMastery(currentWord, isCorrect);
  }

  void _nextQuestion() {
    setState(() {
      _currentQuestionIndex++;
      _generateQuestion();
    });
  }

  void _resetQuiz() {
    setState(() {
      _quizStarted = false;
      _quizFinished = false;
      _currentQuestionIndex = 0;
      _score = 0;
      _prepareQuiz();
    });
  }

  @override
  Widget build(BuildContext context) {
    final allWords = context.watch<AppProvider>().words;

    if (allWords.length < 4) {
      return Scaffold(
        appBar: _buildAppBar(),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(30.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.library_books_outlined, size: 80, color: Colors.grey),
                const SizedBox(height: 20),
                const Text(
                  'Not Enough Words',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF0A0A5A)),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 10),
                const Text(
                  'Add at least 4 words to your Library to start the Quiz.',
                  style: TextStyle(color: Colors.grey),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      );
    }

    if (!_quizStarted) {
      return _buildStartScreen();
    }

    if (_quizFinished) {
      return _buildResultScreen();
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: _buildAppBar(),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildProgressSection(),
            const SizedBox(height: 32),
            _buildQuestionCard(),
            const SizedBox(height: 32),
            ...List.generate(_currentOptions.length, (index) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 16.0),
                child: _buildOptionButton(index, _currentOptions[index]),
              );
            }),
            const SizedBox(height: 32),
            _buildNextButton(),
          ],
        ),
      ),
    );
  }

  AppBar _buildAppBar() {
    return AppBar(
      backgroundColor: const Color(0xFFF8F9FA),
      elevation: 0,
      centerTitle: true,
      title: const Text('Daily Quiz', style: TextStyle(color: Color(0xFF0A0A5A), fontWeight: FontWeight.bold)),
    );
  }

  Widget _buildStartScreen() {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(30.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.psychology, size: 100, color: Color(0xFF0A0A5A)),
              const SizedBox(height: 32),
              const Text(
                'Ready for your Quiz?',
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Color(0xFF0A0A5A)),
              ),
              const SizedBox(height: 12),
              const Text(
                'Test your knowledge with 10 random words from your library.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
              const SizedBox(height: 48),
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  onPressed: () {
                    setState(() {
                      _quizStarted = true;
                    });
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0A0A5A),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                  ),
                  child: const Text('Start Quiz', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProgressSection() {
    double progress = (_currentQuestionIndex + 1) / _quizWords.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Question ${_currentQuestionIndex + 1} of ${_quizWords.length}', 
              style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)),
            Text('Score: $_score', style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF0A0A5A))),
          ],
        ),
        const SizedBox(height: 12),
        LinearProgressIndicator(
          value: progress,
          backgroundColor: Colors.grey.shade300,
          valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF0A0A5A)),
          minHeight: 8,
          borderRadius: BorderRadius.circular(4),
        ),
      ],
    );
  }

  Widget _buildQuestionCard() {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.grey.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Column(
        children: [
          const Text('What is the meaning of', style: TextStyle(fontSize: 16, color: Colors.grey)),
          const SizedBox(height: 12),
          Text(_quizWords[_currentQuestionIndex].word, 
            style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Color(0xFF0A0A5A))),
        ],
      ),
    );
  }

  Widget _buildOptionButton(int index, String text) {
    bool isSelected = _selectedOptionIndex == index;
    bool isCorrect = text == _correctAnswer;

    Color borderColor = Colors.grey.shade300;
    Color bgColor = Colors.white;
    Widget? icon;

    if (_isAnswered) {
      if (isCorrect) {
        borderColor = Colors.green;
        bgColor = Colors.green.shade50;
        icon = const Icon(Icons.check_circle, color: Colors.green, size: 20);
      } else if (isSelected) {
        borderColor = Colors.red;
        bgColor = Colors.red.shade50;
        icon = const Icon(Icons.cancel, color: Colors.red, size: 20);
      }
    } else if (isSelected) {
      borderColor = const Color(0xFF0A0A5A);
      bgColor = const Color(0xFF0A0A5A).withValues(alpha: 0.05);
    }

    return InkWell(
      onTap: () => _handleOptionSelect(index),
      borderRadius: BorderRadius.circular(15),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: borderColor, width: isSelected || (_isAnswered && isCorrect) ? 2 : 1),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                text,
                style: TextStyle(
                  fontSize: 15,
                  color: isSelected || (_isAnswered && isCorrect) ? const Color(0xFF0A0A5A) : Colors.black87,
                  fontWeight: isSelected || (_isAnswered && isCorrect) ? FontWeight.bold : FontWeight.normal,
                ),
              ),
            ),
            if (icon != null) icon,
          ],
        ),
      ),
    );
  }

  Widget _buildNextButton() {
    return SizedBox(
      height: 55,
      child: ElevatedButton(
        onPressed: _isAnswered ? _nextQuestion : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF0A0A5A),
          disabledBackgroundColor: Colors.grey.shade300,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        ),
        child: Text(
          _currentQuestionIndex == _quizWords.length - 1 ? 'Show Results' : 'Continue',
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)
        ),
      ),
    );
  }

  Widget _buildResultScreen() {
    double percentage = (_score / _quizWords.length) * 100;
    String feedback = percentage >= 80 ? 'Excellent!' : percentage >= 50 ? 'Good Job!' : 'Keep Practicing!';

    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(30.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(feedback, style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Color(0xFF0A0A5A))),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(40),
                decoration: BoxDecoration(
                  color: const Color(0xFFF0F2F5),
                  shape: BoxShape.circle,
                ),
                child: Column(
                  children: [
                    Text('$_score/${_quizWords.length}', style: const TextStyle(fontSize: 40, fontWeight: FontWeight.bold, color: Color(0xFF0A0A5A))),
                    const Text('Correct', style: TextStyle(color: Colors.grey)),
                  ],
                ),
              ),
              const SizedBox(height: 40),
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  onPressed: () {
                    _resetQuiz();
                    context.read<AppProvider>().setTabIndex(1); // Index 1 adalah Library
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0A0A5A),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                  ),
                  child: const Text('Back to Library', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                ),
              ),
              const SizedBox(height: 16),
              TextButton(
                onPressed: _resetQuiz,
                child: const Text('Try Again', style: TextStyle(color: Color(0xFF0A0A5A), fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
