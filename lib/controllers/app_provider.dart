import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/word_model.dart';
import '../models/user_model.dart';
import '../services/database_helper.dart';

class AppProvider extends ChangeNotifier {
  List<WordModel> _words = [];
  List<WordModel> get words => _words;

  double get masteryRate {
    if (_words.isEmpty) return 0.0;
    double totalMastery = 0;
    for (var word in _words) {
      totalMastery += word.masteryLevel;
    }
    return totalMastery / _words.length;
  }

  int get wordsAddedTodayCount {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return _words.where((word) {
      if (word.createdAt == null) return false;
      final wordDate = DateTime(word.createdAt!.year, word.createdAt!.month, word.createdAt!.day);
      return wordDate.isAtSameMomentAs(today);
    }).length;
  }

  // User data
  UserModel? _currentUser;
  UserModel? get currentUser => _currentUser;
  bool get isLoggedIn => _currentUser != null;
  String get userName => _currentUser?.name ?? '';

  // Settings data
  bool _isDailyReminderEnabled = true;
  String _reminderTime = '09:00 AM';

  bool get isDailyReminderEnabled => _isDailyReminderEnabled;
  String get reminderTime => _reminderTime;

  // Streak data
  int _streak = 0;
  int get streak => _streak;

  // Navigation data
  int _currentTabIndex = 0;
  int get currentTabIndex => _currentTabIndex;

  void setTabIndex(int index) {
    _currentTabIndex = index;
    notifyListeners();
  }

  // Inisialisasi
  Future<void> initApp() async {
    await loadWords();
    // Jika kata kurang dari 5, kita tambahkan kata awal agar tidak sepi
    if (_words.length < 5) {
      await _seedInitialWords();
    }
    await _updateDailyStreak();
    await _loadSettings();
    await _checkPersistedUser();
  }

  Future<void> _seedInitialWords() async {
    final List<WordModel> initialWords = [
      WordModel(word: 'Serendipity', meaning: 'The occurrence and development of events by chance in a happy or beneficial way.', exampleSentence: 'Finding that rare book was a stroke of pure serendipity.', partOfSpeech: 'Noun'),
      WordModel(word: 'Ephemeral', meaning: 'Lasting for a very short time.', exampleSentence: 'Fashions are ephemeral, but true style is timeless.', partOfSpeech: 'Adjective'),
      WordModel(word: 'Resilience', meaning: 'The capacity to withstand or to recover quickly from difficulties.', exampleSentence: 'The people showed remarkable resilience during the crisis.', partOfSpeech: 'Noun'),
      WordModel(word: 'Ubiquitous', meaning: 'Present, appearing, or found everywhere.', exampleSentence: 'Mobile phones have become ubiquitous in our daily lives.', partOfSpeech: 'Adjective'),
      WordModel(word: 'Eloquence', meaning: 'Fluent or persuasive speaking or writing.', exampleSentence: 'The speaker\'s eloquence moved the entire audience to tears.', partOfSpeech: 'Noun'),
      WordModel(word: 'Nefarious', meaning: 'Wicked or criminal.', exampleSentence: 'The villain laid out his nefarious plan for world domination.', partOfSpeech: 'Adjective'),
      WordModel(word: 'Mellifluous', meaning: 'Sweet or musical; pleasant to hear.', exampleSentence: 'The singer had a mellifluous voice that captivated everyone.', partOfSpeech: 'Adjective'),
      WordModel(word: 'Petrichor', meaning: 'A pleasant smell that frequently accompanies the first rain after a long period of warm, dry weather.', exampleSentence: 'I love the fresh petrichor that fills the air after a summer storm.', partOfSpeech: 'Noun'),
      WordModel(word: 'Solitude', meaning: 'The state or situation of being alone.', exampleSentence: 'She enjoyed the solitude of the mountains.', partOfSpeech: 'Noun'),
      WordModel(word: 'Aurora', meaning: 'A natural electrical phenomenon characterized by reddish or greenish light in the sky.', exampleSentence: 'We traveled to Norway to see the Aurora Borealis.', partOfSpeech: 'Noun'),
      WordModel(word: 'Luminous', meaning: 'Full of or shedding light; bright or shining, especially in the dark.', exampleSentence: 'The watch has luminous hands so you can see it at night.', partOfSpeech: 'Adjective'),
      WordModel(word: 'Paradox', meaning: 'A seemingly absurd or self-contradictory statement or proposition that when investigated or explained may prove to be well founded or true.', exampleSentence: 'The paradox of modern life is that we are more connected than ever but feel more alone.', partOfSpeech: 'Noun'),
    ];

    for (var word in initialWords) {
      await DatabaseHelper.instance.create(word);
    }
    await loadWords(); // Muat ulang setelah di-seed
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    _isDailyReminderEnabled = prefs.getBool('isDailyReminderEnabled') ?? true;
    _reminderTime = prefs.getString('reminderTime') ?? '09:00 AM';
    notifyListeners();
  }

  Future<void> toggleDailyReminder(bool value) async {
    _isDailyReminderEnabled = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isDailyReminderEnabled', value);
    notifyListeners();
  }

  Future<void> setReminderTime(String time) async {
    _reminderTime = time;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('reminderTime', time);
    notifyListeners();
  }

  Future<void> _checkPersistedUser() async {
    final prefs = await SharedPreferences.getInstance();
    int? userId = prefs.getInt('userId');
    if (userId != null) {
      UserModel? user = await DatabaseHelper.instance.getUserById(userId);
      if (user != null) {
        _currentUser = user;
        notifyListeners();
      }
    }
  }

  // Auth Operations
  Future<bool> register(String username, String name, String password) async {
    bool exists = await DatabaseHelper.instance.checkUsernameExists(username);
    if (exists) return false;

    UserModel newUser = UserModel(username: username, name: name, password: password);
    await DatabaseHelper.instance.registerUser(newUser);
    return true;
  }

  Future<bool> login(String username, String password) async {
    UserModel? user = await DatabaseHelper.instance.loginUser(username, password);
    if (user != null) {
      _currentUser = user;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt('userId', user.id!);
      notifyListeners();
      return true;
    }
    return false;
  }

  Future<void> logout() async {
    _currentUser = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('userId');
    notifyListeners();
  }

  Future<void> updateProfile(String username, String name, String password) async {
    if (_currentUser != null) {
      UserModel updatedUser = UserModel(
        id: _currentUser!.id,
        username: username,
        name: name,
        password: password,
      );
      await DatabaseHelper.instance.updateUser(updatedUser);
      _currentUser = updatedUser;
      notifyListeners();
    }
  }

  // Word Operations
  Future<void> loadWords() async {
    _words = await DatabaseHelper.instance.readAllWords();
    notifyListeners();
  }

  Future<void> addWord(WordModel newWord) async {
    final wordWithId = await DatabaseHelper.instance.create(newWord);
    _words.insert(0, wordWithId);
    notifyListeners();
  }

  Future<void> toggleFavorite(WordModel word) async {
    word.isFavorite = !word.isFavorite;
    await DatabaseHelper.instance.update(word);
    notifyListeners();
  }

  Future<void> deleteWord(WordModel word) async {
    if (word.id != null) {
      await DatabaseHelper.instance.delete(word.id!);
      _words.removeWhere((w) => w.id == word.id);
      notifyListeners();
    }
  }

  Future<void> updateWordMastery(WordModel word, bool isCorrect) async {
    if (isCorrect) {
      if (word.masteryLevel < 100) {
        word.masteryLevel += 20; // 5 kali benar = 100%
        if (word.masteryLevel > 100) word.masteryLevel = 100;
        await DatabaseHelper.instance.update(word);
        notifyListeners();
      }
    } else {
      if (word.masteryLevel > 0) {
        word.masteryLevel -= 10; // Salah mengurangi mastery
        if (word.masteryLevel < 0) word.masteryLevel = 0;
        await DatabaseHelper.instance.update(word);
        notifyListeners();
      }
    }
  }

  // Streak logic
  Future<void> _updateDailyStreak() async {
    final prefs = await SharedPreferences.getInstance();
    _streak = prefs.getInt('streak') ?? 0;
    String? lastLoginStr = prefs.getString('lastLoginDate');
    
    DateTime now = DateTime.now();
    DateTime today = DateTime(now.year, now.month, now.day);
    
    if (lastLoginStr == null) {
      _streak = 1;
      await prefs.setInt('streak', _streak);
      await prefs.setString('lastLoginDate', today.toIso8601String());
    } else {
      DateTime lastLogin = DateTime.parse(lastLoginStr);
      DateTime lastLoginDateOnly = DateTime(lastLogin.year, lastLogin.month, lastLogin.day);
      int difference = today.difference(lastLoginDateOnly).inDays;
      
      if (difference == 1) {
        _streak++;
        await prefs.setInt('streak', _streak);
        await prefs.setString('lastLoginDate', today.toIso8601String());
      } else if (difference > 1) {
        _streak = 1;
        await prefs.setInt('streak', _streak);
        await prefs.setString('lastLoginDate', today.toIso8601String());
      }
    }
    notifyListeners();
  }
}
