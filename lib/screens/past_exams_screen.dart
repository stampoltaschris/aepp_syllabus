//19-08-2026 δουλεύει σωστά η τράπεζα θεμάτων με δυνατότητα προσθήκης και διαγραφής PDF από το Firestore

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';
import '../constants.dart';

class PastExamsScreen extends StatefulWidget {
  const PastExamsScreen({super.key});

  @override
  State<PastExamsScreen> createState() => _PastExamsScreenState();
}

class _PastExamsScreenState extends State<PastExamsScreen> {
  int selectedYear = DateTime.now().year;
  String selectedCategory = 'Ημερήσια';
  bool _showPdf = false; // Ελέγχει αν ο χρήστης πάτησε "Προβολή"

  final List<String> defaultCategories = [
    'Ημερήσια',
    'Ημερήσια Επαναληπτικές',
    'Το στέκι των Πληροφορικών',
    'ΟΕΦΕ',
    'Ξεχωριστά θέματα',
  ];

  List<String> customCategories = [];

  String _convertToDirectLink(String originalUrl) {
    if (originalUrl.contains('drive.google.com')) {
      final RegExp regExp = RegExp(r'/d/([a-zA-Z0-9_-]+)');
      final match = regExp.firstMatch(originalUrl);
      if (match != null && match.groupCount >= 1) {
        final fileId = match.group(1);
        return 'https://drive.google.com/uc?export=download&id=$fileId';
      }
    }
    return originalUrl;
  }

  Future<void> _deleteExamPdf(String docId) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: Colors.red),
            SizedBox(width: 8),
            Text('Διαγραφή PDF'),
          ],
        ),
        content: Text(
            'Είστε σίγουροι ότι θέλετε να διαγράψετε το PDF για: $selectedCategory ($selectedYear);'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Ακύρωση'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Διαγραφή', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await FirebaseFirestore.instance
          .collection('past_exams')
          .doc(docId)
          .delete();

      setState(() {
        _showPdf = false;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Το PDF διαγράφηκε επιτυχώς.'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _addDriveLinkDialog() async {
    int uploadYear = selectedYear;
    String uploadCategory = selectedCategory;
    final TextEditingController linkController = TextEditingController();
    final TextEditingController newCatController = TextEditingController();

    await showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) {
          final allCategories = [...defaultCategories, ...customCategories];

          return AlertDialog(
            title: const Text('Προσθήκη Θέματος 📄'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButtonFormField<int>(
                    initialValue: uploadYear,
                    decoration: const InputDecoration(
                      labelText: 'Έτος Εξετάσεων',
                      border: OutlineInputBorder(),
                    ),
                    items: availableYears
                        .map((y) => DropdownMenuItem(
                              value: y,
                              child: Text('Πανελλαδικές $y'),
                            ))
                        .toList(),
                    onChanged: (val) {
                      if (val != null) setDialogState(() => uploadYear = val);
                    },
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: allCategories.contains(uploadCategory)
                        ? uploadCategory
                        : allCategories.first,
                    decoration: const InputDecoration(
                      labelText: 'Κατηγορία / Πηγή',
                      border: OutlineInputBorder(),
                    ),
                    items: allCategories
                        .map((cat) => DropdownMenuItem(
                              value: cat,
                              child: Text(cat),
                            ))
                        .toList(),
                    onChanged: (val) {
                      if (val != null) {
                        setDialogState(() => uploadCategory = val);
                      }
                    },
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: newCatController,
                          decoration: const InputDecoration(
                            hintText: 'Νέα κατηγορία...',
                            isDense: true,
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF0F172A),
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                        ),
                        onPressed: () {
                          final text = newCatController.text.trim();
                          if (text.isNotEmpty &&
                              !allCategories.contains(text)) {
                            setState(() {
                              customCategories.add(text);
                            });
                            setDialogState(() {
                              uploadCategory = text;
                              newCatController.clear();
                            });
                          }
                        },
                        child: const Icon(Icons.add, color: Colors.white),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: linkController,
                    decoration: const InputDecoration(
                      labelText: 'Link από Google Drive (PDF)',
                      hintText: 'https://drive.google.com/file/d/...',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ],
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
                  final String rawUrl = linkController.text.trim();
                  if (rawUrl.isEmpty) return;

                  final messenger = ScaffoldMessenger.of(context);
                  Navigator.pop(dialogContext);

                  final directUrl = _convertToDirectLink(rawUrl);
                  final docId = '${uploadYear}_$uploadCategory';

                  await FirebaseFirestore.instance
                      .collection('past_exams')
                      .doc(docId)
                      .set({
                    'year': uploadYear,
                    'category': uploadCategory,
                    'pdfUrl': directUrl,
                    'updatedAt': FieldValue.serverTimestamp(),
                  });

                  if (!mounted) return;
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    setState(() {
                      selectedYear = uploadYear;
                      selectedCategory = uploadCategory;
                      _showPdf =
                          false; // Επαναφορά ώστε ο χρήστης να πατήσει προβολή
                    });
                  });

                  messenger.showSnackBar(
                    SnackBar(
                      content:
                          Text('Καταχωρήθηκε: $uploadCategory ($uploadYear)!'),
                      backgroundColor: Colors.green,
                    ),
                  );
                },
                child: const Text('Αποθήκευση',
                    style: TextStyle(color: Colors.white)),
              ),
            ],
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final docId = '${selectedYear}_$selectedCategory';

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Τράπεζα Παλαιών Θεμάτων 🏛️',
          style: TextStyle(color: Colors.white, fontSize: 18),
        ),
        backgroundColor: const Color(0xFF0F172A),
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_link, color: Colors.amber, size: 28),
            tooltip: 'Προσθήκη Συνδέσμου PDF',
            onPressed: _addDriveLinkDialog,
          ),
        ],
      ),
      body: Column(
        children: [
          // PANEL ΕΠΙΛΟΓΗΣ
          Container(
            padding: const EdgeInsets.all(12.0),
            color: const Color(0xFFF1F5F9),
            child: Column(
              children: [
                Row(
                  children: [
                    const Text('Έτος:',
                        style: TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 14)),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.grey[300]!),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<int>(
                            value: selectedYear,
                            isExpanded: true,
                            items: availableYears
                                .map((y) => DropdownMenuItem(
                                      value: y,
                                      child: Text('Πανελλαδικές $y'),
                                    ))
                                .toList(),
                            onChanged: (val) {
                              if (val != null) {
                                setState(() {
                                  selectedYear = val;
                                  _showPdf =
                                      false; // Κρύβει το PDF όταν αλλάζει έτος
                                });
                              }
                            },
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Text('Πηγή:',
                        style: TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 14)),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.grey[300]!),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: [...defaultCategories, ...customCategories]
                                    .contains(selectedCategory)
                                ? selectedCategory
                                : defaultCategories.first,
                            isExpanded: true,
                            items: [...defaultCategories, ...customCategories]
                                .map((cat) => DropdownMenuItem(
                                      value: cat,
                                      child: Text(cat),
                                    ))
                                .toList(),
                            onChanged: (val) {
                              if (val != null) {
                                setState(() {
                                  selectedCategory = val;
                                  _showPdf =
                                      false; // Κρύβει το PDF όταν αλλάζει πηγή
                                });
                              }
                            },
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // ΠΕΡΙΟΧΗ ΕΛΕΓΧΟΥ & ΠΡΟΒΟΛΗΣ
          Expanded(
            child: StreamBuilder<DocumentSnapshot>(
              key: ValueKey(docId),
              stream: FirebaseFirestore.instance
                  .collection('past_exams')
                  .doc(docId)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                // ΠΕΡΙΠΤΩΣΗ 1: ΔΕΝ ΥΠΑΡΧΕΙ ΕΓΓΡΑΦΗ ΣΤΗ ΒΑΣΗ
                if (!snapshot.hasData || !snapshot.data!.exists) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.picture_as_pdf_outlined,
                            size: 70, color: Colors.grey),
                        const SizedBox(height: 12),
                        Text(
                          'Δεν υπάρχει θέμα για: $selectedCategory ($selectedYear).',
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: Colors.black54),
                        ),
                        const SizedBox(height: 12),
                        ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green,
                            foregroundColor: Colors.white,
                          ),
                          onPressed: _addDriveLinkDialog,
                          icon: const Icon(Icons.add_link),
                          label: const Text('Προσθήκη Link τώρα'),
                        ),
                      ],
                    ),
                  );
                }

                final data = snapshot.data!.data() as Map<String, dynamic>;
                final String pdfUrl = data['pdfUrl'] ?? '';

                if (pdfUrl.isEmpty) {
                  return const Center(
                      child: Text('Μη έγκυρο URL αρχείου PDF.'));
                }

                // ΠΕΡΙΠΤΩΣΗ 2: ΥΠΑΡΧΕΙ LINK ΑΛΛΑ Ο ΧΡΗΣΤΗΣ ΔΕΝ ΠΑΤΗΣΕ ΑΚΟΜΑ "ΠΡΟΒΟΛΗ"
                if (!_showPdf) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.check_circle_outline,
                            size: 70, color: Colors.green),
                        const SizedBox(height: 12),
                        Text(
                          'Υπάρχει διαθέσιμο θέμα για: $selectedCategory ($selectedYear)',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                              fontSize: 15, fontWeight: FontWeight.w500),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF0284C7),
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 20, vertical: 12),
                              ),
                              icon: const Icon(Icons.picture_as_pdf),
                              label: const Text(
                                'Προβολή Θεμάτων',
                                style: TextStyle(
                                    fontSize: 16, fontWeight: FontWeight.bold),
                              ),
                              onPressed: () {
                                setState(() {
                                  _showPdf = true;
                                });
                              },
                            ),
                            const SizedBox(width: 12),
                            IconButton(
                              icon: const Icon(Icons.delete_forever,
                                  color: Colors.red, size: 28),
                              tooltip: 'Διαγραφή αυτού του PDF',
                              onPressed: () => _deleteExamPdf(docId),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                }

                // ΠΕΡΙΠΤΩΣΗ 3: Ο ΧΡΗΣΤΗΣ ΠΑΤΗΣΕ "ΠΡΟΒΟΛΗ" -> ΕΜΦΑΝΙΖΕΤΑΙ ΤΟ PDF
                return Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 6),
                      color: Colors.red[50],
                      child: Row(
                        children: [
                          const Icon(Icons.picture_as_pdf,
                              color: Colors.red, size: 20),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Προβολή: $selectedCategory ($selectedYear)',
                              style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 13,
                                  color: Colors.redAccent),
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.close, color: Colors.grey),
                            tooltip: 'Απόκρυψη PDF',
                            onPressed: () {
                              setState(() {
                                _showPdf = false;
                              });
                            },
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete_forever,
                                color: Colors.red),
                            tooltip: 'Διαγραφή αυτού του PDF',
                            onPressed: () => _deleteExamPdf(docId),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Container(
                        margin: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey[400]!),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: SfPdfViewer.network(
                          pdfUrl,
                          key: ValueKey(pdfUrl),
                          canShowScrollHead: true,
                          canShowScrollStatus: true,
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
