import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../constants.dart';
import '../services/import_wizard_service.dart';

class AddQuestionScreen extends StatefulWidget {
  const AddQuestionScreen({super.key});

  @override
  State<AddQuestionScreen> createState() => _AddQuestionScreenState();
}

class _AddQuestionScreenState extends State<AddQuestionScreen> {
  final ImportWizardService _wizardService = ImportWizardService();
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _textController = TextEditingController();
  final TextEditingController _pointsController = TextEditingController();
  final TextEditingController _imageController = TextEditingController();
  final TextEditingController _customCategoryController =
      TextEditingController();

  bool isNationalExam = false;
  int selectedYear = DateTime.now().year;

  // Wizard States
  List<Map<String, dynamic>> _wizardQueue = [];
  int _currentWizardIndex = -1;
  bool _isWizardActive = false;

  final List<String> standardCategories = [
    'Σωστό/Λάθος',
    'Ανάπτυξης',
    'Μετατροπή',
    'Διάγραμμα Ροής',
    'Συμπλήρωση κενών',
    'Θέμα Γ',
    'Θέμα Δ',
  ];

  List<String> customCategories = [];
  List<String> selectedCategories = [];

  @override
  void dispose() {
    _textController.dispose();
    _pointsController.dispose();
    _imageController.dispose();
    _customCategoryController.dispose();
    super.dispose();
  }

  void toggleCategory(String category) {
    setState(() {
      if (selectedCategories.contains(category)) {
        selectedCategories.remove(category);
      } else {
        selectedCategories.add(category);
      }
    });
  }

  // Διαδικασία Wizard με Groq API
  Future<void> _startWizardDialog() async {
    final TextEditingController pdfInputController = TextEditingController();

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Εισαγωγή Διαγωνίσματος (AI Wizard) 🧙‍♂️'),
        content: TextField(
          controller: pdfInputController,
          maxLines: 8,
          decoration: const InputDecoration(
            hintText: 'Επικολλήστε το κείμενο του διαγωνίσματος εδώ...',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Ακύρωση'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF0284C7),
            ),
            onPressed: () async {
              final rawText = pdfInputController.text.trim();
              if (rawText.isEmpty) return;

              Navigator.pop(dialogContext); // Κλείσιμο διαλόγου εισαγωγής

              // Εμφάνιση Progress Indicator
              showDialog(
                context: context,
                barrierDismissible: false,
                builder: (_) =>
                    const Center(child: CircularProgressIndicator()),
              );

              try {
                final String jsonResponse = await _wizardService.parsePdfText(
                  rawText,
                );
                final List<dynamic> decoded = jsonDecode(jsonResponse);

                if (mounted) Navigator.pop(context); // Κλείσιμο Loading

                setState(() {
                  _wizardQueue = List<Map<String, dynamic>>.from(decoded);
                  if (_wizardQueue.isNotEmpty) {
                    _isWizardActive = true;
                    _currentWizardIndex = 0;
                    _loadWizardQuestion(0);
                  }
                });
              } catch (e) {
                if (mounted) Navigator.pop(context); // Κλείσιμο Loading
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Σφάλμα AI Parsing: $e'),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            },
            child: const Text(
              'Ανάλυση με Groq AI',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  void _loadWizardQuestion(int index) {
    if (index >= 0 && index < _wizardQueue.length) {
      _textController.text = _wizardQueue[index]['text'] ?? '';
      _pointsController.text = _wizardQueue[index]['points']?.toString() ?? '0';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _isWizardActive
              ? 'Wizard (${_currentWizardIndex + 1}/${_wizardQueue.length})'
              : 'Νέα Ερώτηση 📝',
          style: const TextStyle(color: Colors.white, fontSize: 18),
        ),
        backgroundColor: const Color(0xFF0F172A),
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: const Icon(
              Icons.file_upload_outlined,
              color: Colors.amber,
              size: 26,
            ),
            tooltip: 'AI Import Wizard (Groq)',
            onPressed: _startWizardDialog,
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16.0),
          children: [
            const Text(
              'Επιλέξτε Κατηγορίες / Τύποι:',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [...standardCategories, ...customCategories].map((cat) {
                final bool isSelected = selectedCategories.contains(cat);
                return FilterChip(
                  label: Text(cat),
                  selected: isSelected,
                  selectedColor: const Color(0xFF0284C7).withValues(alpha: 0.2),
                  checkmarkColor: const Color(0xFF0284C7),
                  onSelected: (_) => toggleCategory(cat),
                );
              }).toList(),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _customCategoryController,
                    decoration: const InputDecoration(
                      labelText: 'Προσθήκη νέας κατηγορίας...',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0F172A),
                  ),
                  onPressed: () {
                    final text = _customCategoryController.text.trim();
                    if (text.isNotEmpty &&
                        !standardCategories.contains(text) &&
                        !customCategories.contains(text)) {
                      setState(() {
                        customCategories.add(text);
                        selectedCategories.add(text);
                        _customCategoryController.clear();
                      });
                    }
                  },
                  child: const Icon(Icons.add, color: Colors.white),
                ),
              ],
            ),
            const Divider(height: 32),
            const Text(
              'Αντιστοίχιση σε Κεφάλαια:',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
            ),
            const SizedBox(height: 8),
            StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('chapters')
                  .orderBy('number')
                  .snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) return const LinearProgressIndicator();
                final docs = snapshot.data!.docs;
                return Container(
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey[300]!),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  height: 180,
                  child: ListView.builder(
                    itemCount: docs.length,
                    itemBuilder: (context, index) {
                      final ch = docs[index].data() as Map<String, dynamic>;
                      final int num = ch['number'] ?? 0;
                      final String title = ch['title'] ?? '';
                      final bool isB2 = ch['isBook2'] ?? false;
                      final String label = isB2
                          ? 'Βιβλίο 2 (Πληροφορική Συμπληρωματικό Τεύχος) - Ενότητα $num: $title'
                          : 'Βιβλίο 1 (Ανάπτυξη Εφαρμογών σε Προγραμματιστικό Περιβάλλον) - Κεφάλαιο $num: $title';

                      return CheckboxListTile(
                        title: Text(
                          label,
                          style: const TextStyle(fontSize: 13),
                        ),
                        value: selectedCategories.contains(label),
                        dense: true,
                        activeColor: const Color(0xFF0284C7),
                        onChanged: (bool? val) => toggleCategory(label),
                      );
                    },
                  ),
                );
              },
            ),
            const Divider(height: 32),
            SwitchListTile(
              title: const Text(
                'Ερώτηση Πανελλαδικών Εξετάσεων;',
                style: TextStyle(fontWeight: FontWeight.w500, fontSize: 15),
              ),
              value: isNationalExam,
              activeThumbColor: const Color(0xFF0284C7),
              onChanged: (bool value) => setState(() => isNationalExam = value),
            ),
            if (isNationalExam) ...[
              const SizedBox(height: 12),
              DropdownButtonFormField<int>(
                initialValue: selectedYear,
                decoration: const InputDecoration(
                  labelText: 'Έτος Εξετάσεων',
                  border: OutlineInputBorder(),
                ),
                items: availableYears
                    .map(
                      (year) => DropdownMenuItem<int>(
                        value: year,
                        child: Text(year.toString()),
                      ),
                    )
                    .toList(),
                onChanged: (val) => setState(() => selectedYear = val!),
              ),
            ],
            const SizedBox(height: 12),
            TextFormField(
              controller: _textController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Εκφώνηση Ερώτησης',
                border: OutlineInputBorder(),
              ),
              validator: (val) => val == null || val.isEmpty
                  ? 'Παρακαλώ γράψτε την εκφώνηση'
                  : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _imageController,
              decoration: const InputDecoration(
                labelText: 'Direct Link Εικόνας (Προαιρετικό)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _pointsController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Μόρια',
                border: OutlineInputBorder(),
              ),
              validator: (val) =>
                  val == null || val.isEmpty ? 'Παρακαλώ βάλτε μόρια' : null,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF0284C7),
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              onPressed: () async {
                if (_formKey.currentState!.validate()) {
                  await FirebaseFirestore.instance.collection('questions').add({
                    'categories': selectedCategories,
                    'text': _textController.text,
                    'imageUrl': _imageController.text.trim(),
                    'isNationalExam': isNationalExam,
                    'examYear': isNationalExam ? selectedYear : null,
                    'points': int.tryParse(_pointsController.text) ?? 0,
                  });

                  if (_isWizardActive &&
                      _currentWizardIndex < _wizardQueue.length - 1) {
                    setState(() {
                      _currentWizardIndex++;
                      _loadWizardQuestion(_currentWizardIndex);
                    });
                  } else {
                    if (context.mounted) Navigator.pop(context);
                  }
                }
              },
              child: Text(
                _isWizardActive
                    ? 'Αποθήκευση & Επόμενη Wizard ➔'
                    : 'Αποθήκευση Ερώτησης',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
