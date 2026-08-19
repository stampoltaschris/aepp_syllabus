import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../constants.dart';

class EditQuestionScreen extends StatefulWidget {
  final String docId;
  final List<String> currentCategories;
  final String currentText;
  final String currentImageUrl;
  final bool currentIsNationalExam;
  final int? currentExamYear;
  final int currentPoints;

  const EditQuestionScreen({
    super.key,
    required this.docId,
    required this.currentCategories,
    required this.currentText,
    required this.currentImageUrl,
    required this.currentIsNationalExam,
    this.currentExamYear,
    required this.currentPoints,
  });

  @override
  State<EditQuestionScreen> createState() => _EditQuestionScreenState();
}

class _EditQuestionScreenState extends State<EditQuestionScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _textController;
  late TextEditingController _pointsController;
  late TextEditingController _imageController;
  final TextEditingController _customCategoryController =
      TextEditingController();

  late bool isNationalExam;
  late int selectedYear;
  late List<String> selectedCategories;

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

  @override
  void initState() {
    super.initState();
    selectedCategories = List.from(widget.currentCategories);
    isNationalExam = widget.currentIsNationalExam;

    // Αυτόματος ορισμός στο τρέχον έτος αν δεν υπάρχει αποθηκευμένο έτος
    selectedYear = widget.currentExamYear ?? DateTime.now().year;

    _textController = TextEditingController(text: widget.currentText);
    _pointsController = TextEditingController(
      text: widget.currentPoints.toString(),
    );
    _imageController = TextEditingController(text: widget.currentImageUrl);

    for (var cat in selectedCategories) {
      if (!standardCategories.contains(cat) && !cat.startsWith('Βιβλίο')) {
        customCategories.add(cat);
      }
    }
  }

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

  void _confirmDelete(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Row(
            children: [
              Icon(Icons.warning_amber_rounded, color: Colors.red),
              SizedBox(width: 10),
              Text('Διαγραφή Ερώτησης'),
            ],
          ),
          content: const Text(
            'Είστε σίγουροι ότι θέλετε να διαγράψετε οριστικά αυτή την ερώτηση; Η ενέργεια αυτή δεν αναιρείται.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text(
                'Ακύρωση',
                style: TextStyle(color: Colors.black54),
              ),
            ),
            TextButton(
              onPressed: () async {
                Navigator.pop(dialogContext);
                await FirebaseFirestore.instance
                    .collection('questions')
                    .doc(widget.docId)
                    .delete();
                if (context.mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Η ερώτηση διαγράφηκε επιτυχώς.'),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              },
              child: const Text(
                'Διαγραφή',
                style: TextStyle(
                  color: Colors.red,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Επεξεργασία Ερώτησης ✏️',
          style: TextStyle(color: Colors.white, fontSize: 18),
        ),
        backgroundColor: const Color(0xFF0F172A),
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: const Icon(
              Icons.delete_forever,
              color: Colors.redAccent,
              size: 24,
            ),
            tooltip: 'Διαγραφή Ερώτησης',
            onPressed: () => _confirmDelete(context),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16.0),
          children: [
            const Text(
              'Κατηγορίες / Τύποι:',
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
                          ? 'Βιβλίο 2 - Ενότητα $num: $title'
                          : 'Βιβλίο 1 - Κεφάλαιο $num: $title';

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
                labelText: 'Direct Link Εικόνας',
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
                  await FirebaseFirestore.instance
                      .collection('questions')
                      .doc(widget.docId)
                      .update({
                    'categories': selectedCategories,
                    'text': _textController.text,
                    'imageUrl': _imageController.text.trim(),
                    'isNationalExam': isNationalExam,
                    'examYear': isNationalExam ? selectedYear : null,
                    'points': int.tryParse(_pointsController.text) ?? 0,
                  });
                  if (context.mounted) Navigator.pop(context);
                }
              },
              child: const Text(
                'Αποθήκευση Αλλαγών',
                style: TextStyle(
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
