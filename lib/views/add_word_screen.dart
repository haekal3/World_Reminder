import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/app_provider.dart';
import '../models/word_model.dart';

class AddWordScreen extends StatefulWidget {
  const AddWordScreen({super.key});

  @override
  State<AddWordScreen> createState() => _AddWordScreenState();
}

class _AddWordScreenState extends State<AddWordScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _wordController = TextEditingController();
  final TextEditingController _meaningController = TextEditingController();
  final TextEditingController _exampleController = TextEditingController();
  String _selectedSpeechPart = 'Noun';

  @override
  void dispose() {
    _wordController.dispose();
    _meaningController.dispose();
    _exampleController.dispose();
    super.dispose();
  }

  void _saveWord() {
    if (_formKey.currentState!.validate()) {
      final newWord = WordModel(
        word: _wordController.text.trim(),
        meaning: _meaningController.text.trim(),
        exampleSentence: _exampleController.text.trim(),
        partOfSpeech: _selectedSpeechPart,
      );

      context.read<AppProvider>().addWord(newWord);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.check_circle, color: Colors.white),
              const SizedBox(width: 10),
              Text('"${newWord.word}" added successfully!'),
            ],
          ),
          backgroundColor: const Color(0xFF2E7D32),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );

      // Reset form agar user bisa tambah kata lain tanpa layar jadi hitam
      _wordController.clear();
      _meaningController.clear();
      _exampleController.clear();
      setState(() {
        _selectedSpeechPart = 'Noun';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: _buildAppBar(),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              _buildHeader(),
              const SizedBox(height: 24),
              _buildFormCard(),
              const SizedBox(height: 24),
              _buildProTipCard(),
            ],
          ),
        ),
      ),
    );
  }

  AppBar _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      centerTitle: true,
      title: const Text(
        'Add New Word',
        style: TextStyle(color: Color(0xFF0A0A5A), fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildHeader() {
    return const Column(
      children: [
        Text(
          'Expand your vocabulary',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF0A0A5A)),
        ),
        SizedBox(height: 8),
        Text(
          'Fill in the details below to add a new word to\nyour daily reminder queue.',
          style: TextStyle(fontSize: 15, color: Colors.black54, height: 1.4),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildFormCard() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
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
          _buildInputLabel('Word'),
          _buildTextField(
            controller: _wordController,
            hintText: 'e.g., Ephemeral',
            validator: (value) => value == null || value.isEmpty ? 'Please enter a word' : null,
          ),
          const SizedBox(height: 20),
          _buildInputLabel('Meaning'),
          _buildTextField(
            controller: _meaningController,
            hintText: 'Enter the definition...',
            maxLines: 2,
            validator: (value) => value == null || value.isEmpty ? 'Please enter the meaning' : null,
          ),
          const SizedBox(height: 20),
          _buildInputLabel('Part of Speech'),
          _buildSpeechPartChips(),
          const SizedBox(height: 20),
          _buildInputLabel('Example Sentence (Optional)'),
          _buildTextField(
            controller: _exampleController,
            hintText: 'Use the word in a sentence...',
            maxLines: 3,
          ),
          const SizedBox(height: 32),
          SizedBox(
            width: double.infinity,
            height: 55,
            child: ElevatedButton(
              onPressed: _saveWord,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF0A0A5A),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                elevation: 0,
              ),
              child: const Text(
                'Save Word',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInputLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Text(
        label,
        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF0A0A5A)),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hintText,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      validator: validator,
      style: const TextStyle(color: Color(0xFF0A0A5A)),
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 14),
        filled: true,
        fillColor: const Color(0xFFF8F9FA),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade200),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF0A0A5A), width: 1),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.redAccent, width: 1),
        ),
      ),
    );
  }

  Widget _buildSpeechPartChips() {
    final List<String> parts = ['Noun', 'Verb', 'Adj', 'Adv'];
    return Wrap(
      spacing: 8,
      children: parts.map((part) {
        final isSelected = _selectedSpeechPart == part;
        return ChoiceChip(
          label: Text(part),
          selected: isSelected,
          onSelected: (selected) {
            if (selected) setState(() => _selectedSpeechPart = part);
          },
          selectedColor: const Color(0xFF0A0A5A),
          backgroundColor: Colors.white,
          labelStyle: TextStyle(
            color: isSelected ? Colors.white : const Color(0xFF0A0A5A),
            fontWeight: FontWeight.bold,
            fontSize: 13,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
            side: BorderSide(
              color: isSelected ? const Color(0xFF0A0A5A) : Colors.grey.shade300,
            ),
          ),
          showCheckmark: false,
        );
      }).toList(),
    );
  }

  Widget _buildProTipCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFE8F5E9),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: const Color(0xFF2E7D32), borderRadius: BorderRadius.circular(12)),
            child: const Icon(Icons.lightbulb_outline, color: Colors.white, size: 24),
          ),
          const SizedBox(width: 16),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Pro Tip', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF1B5E20))),
                SizedBox(height: 4),
                Text(
                  "Adding a personal context or an example sentence increases retention by 40%.",
                  style: TextStyle(fontSize: 14, color: Color(0xFF1B5E20), height: 1.4),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
