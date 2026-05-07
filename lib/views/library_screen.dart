import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/app_provider.dart';
import '../models/word_model.dart';
import 'notifications_screen.dart';

class LibraryScreen extends StatefulWidget {
  const LibraryScreen({super.key});

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  String _selectedFilter = 'All';
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: _buildAppBar(),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            _buildSearchBar(),
            const SizedBox(height: 20),
            _buildFilterChips(),
            const SizedBox(height: 20),
            _buildStatsRow(context),
            const SizedBox(height: 24),
            _buildWordList(),
          ],
        ),
      ),
    );
  }

  AppBar _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      title: const Text(
        'Library',
        style: TextStyle(color: Color(0xFF0A0A5A), fontWeight: FontWeight.bold),
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.notifications_none, color: Color(0xFF0A0A5A)),
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const NotificationsScreen()),
            );
          },
        )
      ],
    );
  }

  Widget _buildSearchBar() {
    return TextField(
      onChanged: (value) {
        setState(() {
          _searchQuery = value.toLowerCase();
        });
      },
      decoration: InputDecoration(
        hintText: 'Search your vocabulary...',
        hintStyle: TextStyle(color: Colors.grey.shade500),
        prefixIcon: const Icon(Icons.search, color: Colors.grey),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(color: Color(0xFF0A0A5A)),
        ),
      ),
    );
  }

  Widget _buildFilterChips() {
    final filters = ['All', 'Favorites', 'Recently Added'];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: filters.map((filter) {
          return Padding(
            padding: const EdgeInsets.only(right: 10),
            child: _buildChip(filter, isActive: _selectedFilter == filter),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildChip(String label, {required bool isActive}) {
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedFilter = label;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        decoration: BoxDecoration(
          color: isActive ? const Color(0xFF0A0A5A) : Colors.white,
          borderRadius: BorderRadius.circular(25),
          border: isActive ? null : Border.all(color: Colors.grey.shade300),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isActive ? Colors.white : const Color(0xFF0A0A5A),
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Widget _buildStatsRow(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final totalWords = provider.words.length;
    final masteryRate = provider.masteryRate.toInt();

    return Row(
      children: [
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(15),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withValues(alpha: 0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                )
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Total Words', style: TextStyle(color: Colors.black54, fontSize: 13)),
                const SizedBox(height: 8),
                Text('$totalWords', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF0A0A5A))),
              ],
            ),
          ),
        ),
        const SizedBox(width: 15),
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: const Color(0xFFA5EBAA), borderRadius: BorderRadius.circular(15)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Mastery Rate', style: TextStyle(color: Color(0xFF0A0A5A), fontSize: 13)),
                const SizedBox(height: 8),
                Text('$masteryRate%', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF0A0A5A))),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildWordList() {
    return Consumer<AppProvider>(
      builder: (context, provider, child) {
        // Terapkan filter pencarian terlebih dahulu
        List<WordModel> words = provider.words.where((w) {
          return w.word.toLowerCase().contains(_searchQuery);
        }).toList();

        // Terapkan filter kategori
        if (_selectedFilter == 'Favorites') {
          words = words.where((w) => w.isFavorite).toList();
        } else if (_selectedFilter == 'Recently Added') {
          words = words.take(10).toList();
        }

        if (words.isEmpty) {
          String message = 'Your library is empty. Let\'s add your first word!';
          if (_searchQuery.isNotEmpty) {
            message = 'No words match "$_searchQuery".';
          } else if (_selectedFilter == 'Favorites') {
            message = 'No favorite words yet.';
          }
          return Padding(
            padding: const EdgeInsets.only(top: 40.0),
            child: Text(message, style: const TextStyle(color: Colors.grey, fontSize: 16), textAlign: TextAlign.center),
          );
        }

        return ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: words.length,
          itemBuilder: (context, index) {
            return _buildWordCard(words[index], context);
          },
        );
      },
    );
  }

  Widget _buildWordCard(WordModel data, BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Text(data.word, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF0A0A5A))),
                  const SizedBox(width: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(color: Colors.blue.shade50, borderRadius: BorderRadius.circular(12)),
                    child: Text(data.partOfSpeech.toUpperCase(), style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF0A0A5A), letterSpacing: 0.5)),
                  ),
                ],
              ),
              Row(
                children: [
                  GestureDetector(
                    onTap: () {
                      context.read<AppProvider>().toggleFavorite(data);
                    },
                    child: Icon(
                      data.isFavorite ? Icons.favorite : Icons.favorite_border,
                      color: data.isFavorite ? Colors.red : Colors.grey.shade400,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  GestureDetector(
                    onTap: () {
                      _showDeleteDialog(context, data);
                    },
                    child: Icon(
                      Icons.delete_outline,
                      color: Colors.grey.shade400,
                      size: 24,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(data.meaning, style: const TextStyle(fontSize: 15, color: Colors.black87, height: 1.4)),
        ],
      ),
    );
  }

  void _showDeleteDialog(BuildContext context, WordModel word) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Word?'),
        content: Text('Are you sure you want to delete "${word.word}" from your library?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
          ),
          TextButton(
            onPressed: () {
              context.read<AppProvider>().deleteWord(word);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('"${word.word}" has been deleted')),
              );
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
