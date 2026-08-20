import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';
import '../constants.dart';

class PastExamsScreen extends StatefulWidget {
  const PastExamsScreen({super.key});

  @override
  State<PastExamsScreen> createState() => _PastExamsScreenState();
}

enum ExamViewMode { selection, panelladikes, other }

class _PastExamsScreenState extends State<PastExamsScreen> {
  ExamViewMode _currentView = ExamViewMode.selection;

  // Για την προβολή "Άλλα"
  String _selectedOtherCategory = 'ΟΕΦΕ';
  final List<String> _otherCategories = [
    'ΟΕΦΕ',
    'Το στέκι των Πληροφορικών',
    'Ξεχωριστά θέματα',
  ];

  // Προβολή PDF
  String? _pdfUrlToView;
  String? _pdfTitleToView;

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

  // Διάλογος Προσθήκης Link PDF
  Future<void> _showAddLinkDialog(int year, String category) async {
    final TextEditingController linkController = TextEditingController();

    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Προσθήκη Θεμάτων 📄\n$category ($year)'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Εισάγετε το σύνδεσμο (URL) του PDF από το Google Drive:',
              style: TextStyle(fontSize: 13, color: Colors.grey),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: linkController,
              autofocus: true,
              decoration: const InputDecoration(
                labelText: 'Link από Google Drive (PDF)',
                hintText: 'https://drive.google.com/file/d/...',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Ακύρωση'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF0284C7),
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              final String rawUrl = linkController.text.trim();
              if (rawUrl.isEmpty) return;

              Navigator.pop(context);

              final directUrl = _convertToDirectLink(rawUrl);
              final docId = '${year}_$category';

              await FirebaseFirestore.instance
                  .collection('past_exams')
                  .doc(docId)
                  .set({
                'year': year,
                'category': category,
                'pdfUrl': directUrl,
                'updatedAt': FieldValue.serverTimestamp(),
              });

              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Καταχωρήθηκε επιτυχώς: $category ($year)'),
                    backgroundColor: Colors.green,
                  ),
                );
              }
            },
            child: const Text('Αποθήκευση'),
          ),
        ],
      ),
    );
  }

  // Διαγραφή PDF
  Future<void> _deleteExamPdf(String docId, int year, String category) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Διαγραφή PDF'),
        content: Text('Θέλετε να διαγράψετε το PDF για $category ($year);'),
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

      if (_pdfTitleToView == '$category ($year)') {
        setState(() {
          _pdfUrlToView = null;
          _pdfTitleToView = null;
        });
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Το PDF διαγράφηκε.'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _pdfUrlToView != null
              ? _pdfTitleToView ?? 'Προβολή PDF'
              : _currentView == ExamViewMode.selection
                  ? 'Τράπεζα Παλαιών Θεμάτων 🏛️'
                  : _currentView == ExamViewMode.panelladikes
                      ? 'Πανελλήνιες Εξετάσεις 🏛️'
                      : 'Λοιπά Θέματα 📚',
          style: const TextStyle(color: Colors.white, fontSize: 18),
        ),
        backgroundColor: const Color(0xFF0F172A),
        iconTheme: const IconThemeData(color: Colors.white),
        leading: _pdfUrlToView != null
            ? IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () => setState(() {
                  _pdfUrlToView = null;
                  _pdfTitleToView = null;
                }),
              )
            : _currentView != ExamViewMode.selection
                ? IconButton(
                    icon: const Icon(Icons.arrow_back),
                    onPressed: () => setState(() {
                      _currentView = ExamViewMode.selection;
                    }),
                  )
                : null,
      ),
      body: _pdfUrlToView != null
          ? _buildPdfViewer()
          : StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('past_exams')
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                // Χάρτης με τα διαθέσιμα έγγραφα: Key = "YEAR_CATEGORY"
                final Map<String, Map<String, dynamic>> existingDocs = {};
                if (snapshot.hasData) {
                  for (var doc in snapshot.data!.docs) {
                    existingDocs[doc.id] = doc.data() as Map<String, dynamic>;
                  }
                }

                switch (_currentView) {
                  case ExamViewMode.selection:
                    return _buildSelectionMode();
                  case ExamViewMode.panelladikes:
                    return _buildPanelladikesGrid(existingDocs);
                  case ExamViewMode.other:
                    return _buildOtherGrid(existingDocs);
                }
              },
            ),
    );
  }

  // --- 1. ΑΡΧΙΚΗ ΟΘΟΝΗ ΕΠΙΛΟΓΗΣ (Πανελλήνιες / Άλλα) ---
  Widget _buildSelectionMode() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              'Επιλέξτε Κατηγορία Θεμάτων',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Color(0xFF0F172A),
              ),
            ),
            const SizedBox(height: 32),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildOptionCard(
                  title: 'Πανελλήνιες',
                  subtitle: 'Κανονικές & Επαναληπτικές',
                  icon: Icons.school,
                  color: const Color(0xFF0284C7),
                  onTap: () {
                    setState(() {
                      _currentView = ExamViewMode.panelladikes;
                    });
                  },
                ),
                const SizedBox(width: 24),
                _buildOptionCard(
                  title: 'Άλλα',
                  subtitle: 'ΟΕΦΕ, Στέκι, Θέματα',
                  icon: Icons.folder_special,
                  color: const Color(0xFF0D9488),
                  onTap: () {
                    setState(() {
                      _currentView = ExamViewMode.other;
                    });
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOptionCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Ink(
        width: 220,
        height: 180,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withOpacity(0.3), width: 2),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircleAvatar(
                radius: 32,
                backgroundColor: color.withOpacity(0.1),
                child: Icon(icon, size: 36, color: color),
              ),
              const SizedBox(height: 12),
              Text(
                title,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 12, color: Colors.grey),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // --- 2. ΠΡΟΒΟΛΗ ΠΑΝΕΛΛΗΝΙΕΣ (3 ΚΑΘΕΤΕΣ ΣΤΗΛΕΣ) ---
  Widget _buildPanelladikesGrid(
      Map<String, Map<String, dynamic>> existingDocs) {
    return Column(
      children: [
        // Επικεφαλίδες Στηλών
        Container(
          color: const Color(0xFFF1F5F9),
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
          child: const Row(
            children: [
              Expanded(
                flex: 2,
                child: Text(
                  'Έτος',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
              ),
              Expanded(
                flex: 4,
                child: Center(
                  child: Text(
                    'Κανονικές (Ημερήσια)',
                    style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                        color: Color(0xFF0284C7)),
                  ),
                ),
              ),
              Expanded(
                flex: 4,
                child: Center(
                  child: Text(
                    'Επαναληπτικές',
                    style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                        color: Color(0xFF0D9488)),
                  ),
                ),
              ),
            ],
          ),
        ),
        const Divider(height: 1),

        // Λίστα Ετών
        Expanded(
          child: ListView.separated(
            itemCount: availableYears.length,
            separatorBuilder: (context, index) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final year = availableYears[index];
              final normalDocId = '${year}_Ημερήσια';
              final repeatDocId = '${year}_Ημερήσια Επαναληπτικές';

              final hasNormal = existingDocs.containsKey(normalDocId);
              final hasRepeat = existingDocs.containsKey(repeatDocId);

              return Padding(
                padding:
                    const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                child: Row(
                  children: [
                    // Στήλη 1: Έτος
                    Expanded(
                      flex: 2,
                      child: Text(
                        '$year',
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                    ),

                    // Στήλη 2: Κανονικές
                    Expanded(
                      flex: 4,
                      child: _buildStatusButton(
                        exists: hasNormal,
                        year: year,
                        category: 'Ημερήσια',
                        pdfUrl: hasNormal
                            ? existingDocs[normalDocId]!['pdfUrl']
                            : null,
                        docId: normalDocId,
                      ),
                    ),
                    const SizedBox(width: 8),

                    // Στήλη 3: Επαναληπτικές
                    Expanded(
                      flex: 4,
                      child: _buildStatusButton(
                        exists: hasRepeat,
                        year: year,
                        category: 'Ημερήσια Επαναληπτικές',
                        pdfUrl: hasRepeat
                            ? existingDocs[repeatDocId]!['pdfUrl']
                            : null,
                        docId: repeatDocId,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  // --- 3. ΠΡΟΒΟΛΗ "ΑΛΛΑ" ---
  Widget _buildOtherGrid(Map<String, Map<String, dynamic>> existingDocs) {
    return Column(
      children: [
        // Dropdown επιλογής Κατηγορίας
        Container(
          padding: const EdgeInsets.all(12),
          color: const Color(0xFFF1F5F9),
          child: Row(
            children: [
              const Text('Κατηγορία:',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
              const SizedBox(width: 12),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.grey[300]!),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: _selectedOtherCategory,
                      isExpanded: true,
                      items: _otherCategories
                          .map((cat) => DropdownMenuItem(
                                value: cat,
                                child: Text(cat),
                              ))
                          .toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setState(() => _selectedOtherCategory = val);
                        }
                      },
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const Divider(height: 1),

        // Λίστα Ετών για την επιλεγμένη κατηγορία
        Expanded(
          child: ListView.separated(
            itemCount: availableYears.length,
            separatorBuilder: (context, index) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final year = availableYears[index];
              final docId = '${year}_$_selectedOtherCategory';
              final hasDoc = existingDocs.containsKey(docId);

              return Padding(
                padding:
                    const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                child: Row(
                  children: [
                    Expanded(
                      flex: 3,
                      child: Text(
                        'Έτος $year',
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                    ),
                    Expanded(
                      flex: 7,
                      child: _buildStatusButton(
                        exists: hasDoc,
                        year: year,
                        category: _selectedOtherCategory,
                        pdfUrl: hasDoc ? existingDocs[docId]!['pdfUrl'] : null,
                        docId: docId,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  // --- WIDGET ΚΟΥΜΠΙΟΥ (ΠΡΑΣΙΝΟ ΑΝ ΥΠΑΡΧΕΙ / ΚΟΚΚΙΝΟ ΑΝ ΔΕΝ ΥΠΑΡΧΕΙ) ---
  Widget _buildStatusButton({
    required bool exists,
    required int year,
    required String category,
    required String? pdfUrl,
    required String docId,
  }) {
    if (exists && pdfUrl != null && pdfUrl.isNotEmpty) {
      return Row(
        children: [
          Expanded(
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green.shade600,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 10),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              icon: const Icon(Icons.picture_as_pdf, size: 18),
              label: const Text(
                'Προβολή PDF',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
              ),
              onPressed: () {
                setState(() {
                  _pdfUrlToView = pdfUrl;
                  _pdfTitleToView = '$category ($year)';
                });
              },
            ),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline, color: Colors.red, size: 20),
            tooltip: 'Διαγραφή',
            onPressed: () => _deleteExamPdf(docId, year, category),
          ),
        ],
      );
    } else {
      return OutlinedButton.icon(
        style: OutlinedButton.styleFrom(
          foregroundColor: Colors.red.shade700,
          side: BorderSide(color: Colors.red.shade300),
          padding: const EdgeInsets.symmetric(vertical: 10),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        icon: const Icon(Icons.add_link, size: 18),
        label: const Text(
          'Προσθήκη αρχείου',
          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
        ),
        onPressed: () => _showAddLinkDialog(year, category),
      );
    }
  }

  // --- 4. VIEWER ΓΙΑ ΤΗΝ ΠΡΟΒΟΛΗ ΤΟΥ PDF ---
  Widget _buildPdfViewer() {
    return Column(
      children: [
        Container(
          color: Colors.red.shade50,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            children: [
              const Icon(Icons.picture_as_pdf, color: Colors.red),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  _pdfTitleToView ?? '',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.redAccent,
                  ),
                ),
              ),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0F172A),
                  foregroundColor: Colors.white,
                ),
                icon: const Icon(Icons.close, size: 16),
                label: const Text('Κλείσιμο'),
                onPressed: () => setState(() {
                  _pdfUrlToView = null;
                  _pdfTitleToView = null;
                }),
              ),
            ],
          ),
        ),
        Expanded(
          child: SfPdfViewer.network(
            _pdfUrlToView!,
            key: ValueKey(_pdfUrlToView),
            pageLayoutMode: PdfPageLayoutMode.single,
            initialZoomLevel: 1.0,
          ),
        ),
      ],
    );
  }
}
