import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ChapterDetailsScreen extends StatefulWidget {
  final String docId;
  final int chapterNumber;
  final String chapterTitle;
  final bool isBook2;
  final Map<String, dynamic> subTasks;

  const ChapterDetailsScreen({
    super.key,
    required this.docId,
    required this.chapterNumber,
    required this.chapterTitle,
    required this.isBook2,
    required this.subTasks,
  });

  @override
  State<ChapterDetailsScreen> createState() => _ChapterDetailsScreenState();
}

class _ChapterDetailsScreenState extends State<ChapterDetailsScreen> {
  late Map<String, dynamic> localSubTasks;
  final TextEditingController _pointController = TextEditingController();

  // RegExp για αναγνώριση υποενοτήτων με 2 τελείες (π.χ. 2.4.1, 1.1.2)
  final RegExp _subItemRegex = RegExp(r'^\d+\.\d+\.\d+');

  @override
  void initState() {
    super.initState();
    localSubTasks = Map<String, dynamic>.from(widget.subTasks);
  }

  // Helper συνάρτηση για να ελέγχουμε αν ένα task είναι ολοκληρωμένο
  bool _isTaskCompleted(dynamic taskData) {
    if (taskData is bool) return taskData;
    if (taskData is Map) return taskData['completed'] ?? false;
    return false;
  }

  // Helper συνάρτηση για ανάκτηση της ημερομηνίας/ώρας
  String? _getTaskCompletedAt(dynamic taskData) {
    if (taskData is Map && taskData['completedAt'] != null) {
      DateTime dt = DateTime.parse(taskData['completedAt']);
      String day = dt.day.toString().padLeft(2, '0');
      String month = dt.month.toString().padLeft(2, '0');
      String year = dt.year.toString();
      String hour = dt.hour.toString().padLeft(2, '0');
      String minute = dt.minute.toString().padLeft(2, '0');
      return '$day/$month/$year στις $hour:$minute';
    }
    return null;
  }

  // Παράθυρο επιβεβαίωσης κατά το ξε-τσέκαρισμα
  Future<bool> _showUncheckConfirmationDialog() async {
    return await showDialog<bool>(
          context: context,
          builder: (BuildContext context) {
            return AlertDialog(
              title: const Text('Επιβεβαίωση'),
              content: const Text(
                'Είστε σίγουροι ότι θέλετε να ακυρώσετε τη διδασκαλία αυτής της ενότητας;',
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(false),
                  child: const Text('Ακύρωση'),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () => Navigator.of(context).pop(true),
                  child: const Text('Ναι, ακύρωση'),
                ),
              ],
            );
          },
        ) ??
        false;
  }

  Future<void> _markAllAsCompleted() async {
    final now = DateTime.now().toIso8601String();
    setState(() {
      localSubTasks.forEach((key, value) {
        localSubTasks[key] = {
          'completed': true,
          'completedAt': now,
        };
      });
    });
    await FirebaseFirestore.instance
        .collection('chapters')
        .doc(widget.docId)
        .update({'subTasks': localSubTasks});
  }

  void _updateTask(String key, bool newValue) async {
    if (!newValue) {
      // Αν πάει να ξε-τσεκάρει -> Ζητάμε επιβεβαίωση
      bool confirmed = await _showUncheckConfirmationDialog();
      if (!confirmed) return; // Αν πατήσει Ακύρωση, δεν κάνουμε τίποτα

      setState(() {
        localSubTasks[key] = {
          'completed': false,
          'completedAt': null,
        };
      });
    } else {
      // Αν τσεκάρει -> Καταγράφουμε τρέχουσα ημερομηνία/ώρα
      setState(() {
        localSubTasks[key] = {
          'completed': true,
          'completedAt': DateTime.now().toIso8601String(),
        };
      });
    }

    await FirebaseFirestore.instance
        .collection('chapters')
        .doc(widget.docId)
        .update({'subTasks': localSubTasks});
  }

  Future<void> _addKeyPoint(String point) async {
    if (point.isEmpty) return;
    await FirebaseFirestore.instance
        .collection('chapters')
        .doc(widget.docId)
        .update({
      'keyPoints': FieldValue.arrayUnion([point]),
    });
    _pointController.clear();
  }

  Future<void> _removeKeyPoint(String point) async {
    await FirebaseFirestore.instance
        .collection('chapters')
        .doc(widget.docId)
        .update({
      'keyPoints': FieldValue.arrayRemove([point]),
    });
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            '${widget.isBook2 ? 'Ενότητα' : 'Κεφάλαιο'} ${widget.chapterNumber}',
            style: const TextStyle(color: Colors.white),
          ),
          backgroundColor: const Color(0xFF0F172A),
          iconTheme: const IconThemeData(color: Colors.white),
          actions: [
            IconButton(
              icon: const Icon(Icons.done_all),
              onPressed: _markAllAsCompleted,
            ),
          ],
          bottom: const TabBar(
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            tabs: [
              Tab(text: "Ενότητες"),
              Tab(text: "Key Points"),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            // Tab 1: Ενότητες
            ListView(
              padding: const EdgeInsets.all(16.0),
              children: [
                Text(
                  widget.chapterTitle,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                ...localSubTasks.keys.map(
                  (key) {
                    final bool isSubItem = _subItemRegex.hasMatch(key.trim());
                    final taskData = localSubTasks[key];
                    final bool isCompleted = _isTaskCompleted(taskData);
                    final String? completedAtText =
                        _getTaskCompletedAt(taskData);

                    return Padding(
                      padding: EdgeInsets.only(
                        left: isSubItem ? 24.0 : 0.0,
                      ),
                      child: Card(
                        color:
                            isSubItem ? const Color(0xFFF1F5F9) : Colors.white,
                        elevation: isSubItem ? 0 : 1,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                          side: isSubItem
                              ? BorderSide(color: Colors.grey[300]!)
                              : BorderSide.none,
                        ),
                        child: CheckboxListTile(
                          title: Text(
                            key,
                            style: TextStyle(
                              fontSize: isSubItem ? 13.5 : 15.0,
                              fontWeight: isSubItem
                                  ? FontWeight.normal
                                  : FontWeight.w600,
                              color: isSubItem
                                  ? Colors.black87
                                  : const Color(0xFF0F172A),
                              decoration: isCompleted
                                  ? TextDecoration.lineThrough
                                  : TextDecoration.none,
                            ),
                          ),
                          subtitle: isCompleted && completedAtText != null
                              ? Text(
                                  'Διδάχθηκε: $completedAtText',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Colors.green,
                                    fontWeight: FontWeight.w500,
                                  ),
                                )
                              : null,
                          value: isCompleted,
                          activeColor: const Color(0xFF0284C7),
                          dense: isSubItem,
                          onChanged: (val) => _updateTask(key, val!),
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
            // Tab 2: Key Points
            StreamBuilder<DocumentSnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('chapters')
                  .doc(widget.docId)
                  .snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                List points = (snapshot.data!.data()
                        as Map<String, dynamic>)['keyPoints'] ??
                    [];

                return Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _pointController,
                              decoration: const InputDecoration(
                                hintText: "Νέο Key Point...",
                              ),
                            ),
                          ),
                          IconButton(
                            icon: const Icon(
                              Icons.add_circle,
                              color: Color(0xFF0284C7),
                            ),
                            onPressed: () =>
                                _addKeyPoint(_pointController.text),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: ListView.builder(
                        itemCount: points.length,
                        itemBuilder: (context, index) => ListTile(
                          title: Text(points[index]),
                          trailing: IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () => _removeKeyPoint(points[index]),
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
