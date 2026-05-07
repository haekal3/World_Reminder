import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/app_provider.dart';
import '../models/word_model.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  // 1. Membuat Bank Kata Sederhana
  // Kamu bisa menambahkan puluhan kata lain ke dalam daftar ini nanti
  final List<Map<String, String>> _dailyWordsBank = const [
    {
      'word': 'Serendipity',
      'type': 'Noun',
      'pronunciation': '/ˌserənˈdipədē/',
      'meaning': 'The occurrence and development of events by chance in a happy or beneficial way.',
      'example': 'Finding that rare, out-of-print book was a stroke of pure serendipity.'
    },
    {
      'word': 'Ephemeral',
      'type': 'Adjective',
      'pronunciation': '/əˈfem(ə)rəl/',
      'meaning': 'Lasting for a very short time.',
      'example': 'Fashions are ephemeral, but true style is timeless.'
    },
    {
      'word': 'Resilience',
      'type': 'Noun',
      'pronunciation': '/rəˈzilyəns/',
      'meaning': 'The capacity to withstand or to recover quickly from difficulties.',
      'example': 'The people showed remarkable resilience during the crisis.'
    },
    {
      'word': 'Ubiquitous',
      'type': 'Adjective',
      'pronunciation': '/yo͞oˈbikwədəs/',
      'meaning': 'Present, appearing, or found everywhere.',
      'example': 'Mobile phones have become ubiquitous in our daily lives.'
    },
  ];

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final totalWords = provider.words.length;
    final wordsAddedToday = provider.wordsAddedTodayCount;
    final double progressValue = wordsAddedToday / 15.0;

    // 2. Logika Pemilihan Kata Berdasarkan Tanggal
    final int todayIndex = DateTime.now().day % _dailyWordsBank.length;
    final Map<String, String> todayWord = _dailyWordsBank[todayIndex];

    return Scaffold(
      appBar: _buildAppBar(context),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildGreetingSection(provider.isLoggedIn, provider.userName),
            const SizedBox(height: 24),
            // Mengirim data kata hari ini ke komponen kartu
            _buildWordOfTheDayCard(context, provider, todayWord),
            const SizedBox(height: 32),
            const Text(
              'Learning Progress',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Color(0xFF0A0A5A),
              ),
            ),
            const SizedBox(height: 16),
            _buildDailyGoalCard(wordsAddedToday, progressValue),
            const SizedBox(height: 12),
            _buildStatCard(Icons.school, 'Words Learned', '$totalWords'),
            const SizedBox(height: 12),
            _buildStatCard(Icons.local_fire_department, 'Daily Streak', '${provider.streak} days', iconColor: Colors.red),
          ],
        ),
      ),
    );
  }

  AppBar _buildAppBar(BuildContext context) {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      title: const Text(
        'Word Reminder',
        style: TextStyle(
          color: Color(0xFF0A0A5A),
          fontWeight: FontWeight.bold,
        ),
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.notifications_none, color: Color(0xFF0A0A5A)),
          onPressed: () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('No new notifications today.')),
            );
          },
        ),
      ],
    );
  }

  Widget _buildGreetingSection(bool isLoggedIn, String name) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          isLoggedIn ? 'Welcome, $name!' : 'Welcome!',
          style: const TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.bold,
            color: Color(0xFF0A0A5A),
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Ready to expand your vocabulary today?',
          style: TextStyle(
            fontSize: 16,
            color: Colors.black87,
          ),
        ),
      ],
    );
  }

  Widget _buildWordOfTheDayCard(BuildContext context, AppProvider provider, Map<String, String> todayWord) {
    // Mengecek apakah kata hari ini sudah ada di dalam database
    bool isAlreadyAdded = provider.words.any((w) => w.word.toLowerCase() == todayWord['word']!.toLowerCase());

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.1),
            spreadRadius: 2,
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                todayWord['word']!,
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF0A0A5A),
                ),
              ),
              // Ikon Speaker Dihapus, hanya menyisakan label
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text('WORD OF THE DAY', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF0A0A5A))),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(todayWord['type']!, style: const TextStyle(fontWeight: FontWeight.w600, color: Color(0xFF0A0A5A))),
              ),
              const SizedBox(width: 12),
              Text(todayWord['pronunciation']!, style: const TextStyle(color: Colors.grey)),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            todayWord['meaning']!,
            style: const TextStyle(fontSize: 16, height: 1.5),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              ElevatedButton(
                onPressed: isAlreadyAdded
                    ? null
                    : () {
                  final suggestedWord = WordModel(
                    word: todayWord['word']!,
                    meaning: todayWord['meaning']!,
                    exampleSentence: todayWord['example']!,
                    partOfSpeech: todayWord['type']!,
                  );

                  provider.addWord(suggestedWord);

                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('"${todayWord['word']}" added to Library!'),
                      backgroundColor: Colors.green.shade700,
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: isAlreadyAdded ? Colors.grey.shade400 : const Color(0xFF0A0A5A),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                ),
                child: Text(
                    isAlreadyAdded ? 'Saved' : 'Add to Library',
                    style: const TextStyle(color: Colors.white)
                ),
              ),
              const SizedBox(width: 16),
              TextButton(
                onPressed: () {
                  showDialog(
                    context: context,
                    builder: (BuildContext context) {
                      return AlertDialog(
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                        title: const Text('Example Sentence', style: TextStyle(color: Color(0xFF0A0A5A), fontWeight: FontWeight.bold)),
                        content: Text(
                          '"${todayWord['example']}"',
                          style: const TextStyle(fontSize: 16, height: 1.5),
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.of(context).pop(),
                            child: const Text('Close', style: TextStyle(color: Color(0xFF0A0A5A), fontWeight: FontWeight.bold)),
                          ),
                        ],
                      );
                    },
                  );
                },
                child: const Row(
                  children: [
                    Text('View Example', style: TextStyle(color: Color(0xFF0A0A5A), fontWeight: FontWeight.bold)),
                    SizedBox(width: 4),
                    Icon(Icons.arrow_forward, size: 16, color: Color(0xFF0A0A5A)),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDailyGoalCard(int totalWords, double progressValue) {
    final double safeProgress = progressValue > 1.0 ? 1.0 : progressValue;
    final int percentage = (safeProgress * 100).toInt();

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.grey.withValues(alpha: 0.05), spreadRadius: 2, blurRadius: 10)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(color: Colors.green.shade50, shape: BoxShape.circle),
                child: const Icon(Icons.check_circle_outline, color: Colors.green),
              ),
              Text('$percentage%', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.green)),
            ],
          ),
          const SizedBox(height: 12),
          const Text('Daily Goal', style: TextStyle(color: Colors.grey)),
          const SizedBox(height: 8),
          LinearProgressIndicator(
            value: safeProgress,
            backgroundColor: Colors.grey.shade200,
            valueColor: const AlwaysStoppedAnimation<Color>(Colors.green),
            minHeight: 8,
            borderRadius: BorderRadius.circular(4),
          ),
          const SizedBox(height: 8),
          Text('$totalWords/15 Words', style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildStatCard(IconData icon, String title, String value, {Color iconColor = const Color(0xFF0A0A5A)}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.grey.withValues(alpha: 0.05), spreadRadius: 2, blurRadius: 10)],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: iconColor.withValues(alpha: 0.1), shape: BoxShape.circle),
            child: Icon(icon, color: iconColor),
          ),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(color: Colors.grey, fontSize: 12)),
              const SizedBox(height: 4),
              Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF0A0A5A))),
            ],
          ),
        ],
      ),
    );
  }
}