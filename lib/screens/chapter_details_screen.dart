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

  Future<void> _markAllAsCompleted() async {
    setState(() => localSubTasks.updateAll((key, value) => true));
    await FirebaseFirestore.instance
        .collection('chapters')
        .doc(widget.docId)
        .update({'subTasks': localSubTasks});
  }

  void _updateTask(String key, bool value) async {
    setState(() => localSubTasks[key] = value);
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
                    // Έλεγχος αν είναι υποενότητα 3ου επιπέδου (π.χ. 2.4.1)
                    final bool isSubItem = _subItemRegex.hasMatch(key.trim());

                    return Padding(
                      padding: EdgeInsets.only(
                        left: isSubItem ? 24.0 : 0.0, // Εσοχή δεξιά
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
                            ),
                          ),
                          value: localSubTasks[key],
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
