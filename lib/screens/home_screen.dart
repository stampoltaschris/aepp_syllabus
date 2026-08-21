// === FILE: lib/screens/home_screen.dart ===
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'chapter_details_screen.dart';
import 'all_questions_screen.dart';
import 'add_question_screen.dart';
import 'generate_test_screen.dart';
import 'past_exams_screen.dart';
import 'syllabus_selection_screen.dart';
import 'main_dashboard_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Widget _buildChapterList(
    List<QueryDocumentSnapshot> allDocs,
    bool showBook2,
  ) {
    final filteredDocs = allDocs.where((doc) {
      final data = doc.data() as Map<String, dynamic>;
      return (data['isBook2'] ?? false) == showBook2;
    }).toList();

    if (filteredDocs.isEmpty) {
      return const Center(child: Text('Δεν βρέθηκαν κεφάλαια στη βάση.'));
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 12),
      itemCount: filteredDocs.length,
      itemBuilder: (context, index) {
        final String docId = filteredDocs[index].id;
        final chapter = filteredDocs[index].data() as Map<String, dynamic>;
        final title = chapter['title'] ?? 'Χωρίς Τίτλο';
        final number = chapter['number'] ?? 0;

        final List keyPoints = chapter['keyPoints'] ?? [];
        final int kpCount = keyPoints.length;

        final Map<String, dynamic> subTasks = chapter['subTasks'] != null
            ? Map<String, dynamic>.from(chapter['subTasks'] as Map)
            : {};

        int totalTasks = subTasks.length;
        int completedTasks = subTasks.values.where((val) => val == true).length;
        double progress = totalTasks > 0 ? completedTasks / totalTasks : 0.0;
        int progressPercent = (progress * 100).round();

        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => ChapterDetailsScreen(
                    docId: docId,
                    chapterNumber: number,
                    chapterTitle: title,
                    isBook2: showBook2,
                    subTasks: subTasks,
                  ),
                ),
              );
            },
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        backgroundColor: progress == 1.0
                            ? Colors.green.withValues(alpha: 0.1)
                            : (showBook2
                                ? const Color(
                                    0xFF0284C7,
                                  ).withValues(alpha: 0.1)
                                : const Color(0xFFF1F5F9)),
                        child: Icon(
                          progress == 1.0 ? Icons.done_all : Icons.menu_book,
                          color: progress == 1.0
                              ? Colors.green
                              : (showBook2
                                  ? const Color(0xFF0284C7)
                                  : const Color(0xFF0F172A)),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              showBook2
                                  ? 'Ενότητα $number'
                                  : 'Κεφάλαιο $number',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            Text(
                              title,
                              style: const TextStyle(color: Colors.black54),
                            ),
                          ],
                        ),
                      ),
                      if (kpCount > 0)
                        Chip(
                          label: Text(
                            '$kpCount KP',
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          backgroundColor: Colors.amber.withValues(alpha: 0.2),
                          padding: EdgeInsets.zero,
                          visualDensity: VisualDensity.compact,
                        ),
                      const SizedBox(width: 8),
                      Text(
                        '$progressPercent%',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF0284C7),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  LinearProgressIndicator(
                    value: progress,
                    backgroundColor: Colors.grey[200],
                    color: progress == 1.0
                        ? Colors.green
                        : const Color(0xFF0284C7),
                    minHeight: 6,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text(
            'ΑΕΠΠ Syllabus 📚',
            style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
          ),
          backgroundColor: const Color(0xFF0F172A),
          centerTitle: true,
          // 1. Κάνει το βέλος επιστροφής (Back button) λευκό και ορατό
          iconTheme: const IconThemeData(color: Colors.white),
          actions: [
            // 2. ΕΠΑΝΑΦΟΡΑ ΚΟΥΜΠΙΟΥ MAIN DASHBOARD
            IconButton(
              icon: const Icon(Icons.dashboard, color: Colors.white, size: 26),
              tooltip: 'Main Dashboard',
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const MainDashboardScreen(),
                  ),
                );
              },
            ),
            IconButton(
              icon: const Icon(Icons.list_alt, color: Colors.white, size: 26),
              tooltip: 'All Questions',
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const AllQuestionsScreen(),
                ),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.add_box, color: Colors.white, size: 26),
              tooltip: 'Add Question',
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const AddQuestionScreen(),
                ),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.menu_book_rounded,
                  color: Color(0xFF2DD4BF), size: 26),
              tooltip: 'Ύλη & Οδηγίες',
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const SyllabusSelectionScreen(),
                ),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.picture_as_pdf,
                  color: Colors.amber, size: 26),
              tooltip: 'Τράπεζα Παλαιών Θεμάτων (PDF)',
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const PastExamsScreen(),
                ),
              ),
            ),
          ],
          bottom: const TabBar(
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white60,
            indicatorColor: Color(0xFF0284C7),
            tabs: [
              Tab(
                  text:
                      'Βιβλίο 1 (Ανάπτυξη Εφαρμογών σε Προγραμματιστικό Περιβάλλον)',
                  icon: Icon(Icons.looks_one)),
              Tab(
                  text: 'Βιβλίο 2 (Πληροφορική Συμπληρωματικό Τεύχος)',
                  icon: Icon(Icons.looks_two)),
            ],
          ),
        ),
        body: StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance
              .collection('chapters')
              .orderBy('number')
              .snapshots(),
          builder: (context, chaptersSnapshot) {
            if (chaptersSnapshot.hasError) {
              return Center(child: Text('Σφάλμα: ${chaptersSnapshot.error}'));
            }
            if (chaptersSnapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            final allDocs = chaptersSnapshot.data?.docs ?? [];
            return TabBarView(
              children: [
                _buildChapterList(allDocs, false),
                _buildChapterList(allDocs, true),
              ],
            );
          },
        ),
        floatingActionButton: FloatingActionButton.extended(
          backgroundColor: const Color(0xFF0284C7),
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const GenerateTestScreen(),
              ),
            );
          },
          label: const Text(
            'Παραγωγή Τεστ 🎯',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
          icon: const Icon(Icons.quiz, color: Colors.white),
        ),
      ),
    );
  }
}
