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
import '../widgets/glass_container.dart';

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
      return const Center(
        child: Text(
          'Δεν βρέθηκαν κεφάλαια στη βάση.',
          style: TextStyle(color: Colors.white70),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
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

        return GlassContainer(
          margin: const EdgeInsets.only(bottom: 12),
          padding: EdgeInsets.zero,
          opacity: 0.1,
          blur: 12,
          borderRadius: BorderRadius.circular(16),
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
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
                            ? Colors.green.withOpacity(0.2)
                            : (showBook2
                                ? const Color(0xFF38BDF8).withOpacity(0.2)
                                : Colors.white.withOpacity(0.15)),
                        child: Icon(
                          progress == 1.0 ? Icons.done_all : Icons.menu_book,
                          color: progress == 1.0
                              ? Colors.greenAccent
                              : (showBook2
                                  ? const Color(0xFF38BDF8)
                                  : Colors.white),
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
                                color: Colors.white,
                              ),
                            ),
                            Text(
                              title,
                              style: const TextStyle(color: Colors.white70),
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
                              color: Colors.black87,
                            ),
                          ),
                          backgroundColor: Colors.amber.shade300,
                          padding: EdgeInsets.zero,
                          visualDensity: VisualDensity.compact,
                        ),
                      const SizedBox(width: 8),
                      Text(
                        '$progressPercent%',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF38BDF8),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  LinearProgressIndicator(
                    value: progress,
                    backgroundColor: Colors.white12,
                    color: progress == 1.0
                        ? Colors.greenAccent
                        : const Color(0xFF38BDF8),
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
        extendBodyBehindAppBar: true,
        appBar: AppBar(
          title: const Text(
            'ΑΕΠΠ Syllabus 📚',
            style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
          ),
          backgroundColor: Colors.transparent,
          centerTitle: true,
          elevation: 0,
          iconTheme: const IconThemeData(color: Colors.white),
          actions: [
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
            unselectedLabelColor: Colors.white54,
            indicatorColor: Color(0xFF38BDF8),
            indicatorWeight: 3,
            tabs: [
              Tab(
                text: 'Βιβλίο 1 (ΑΕΠΠ)',
                icon: Icon(Icons.looks_one),
              ),
              Tab(
                text: 'Βιβλίο 2 (Συμπληρωματικό)',
                icon: Icon(Icons.looks_two),
              ),
            ],
          ),
        ),
        body: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF0F172A), Color(0xFF1E293B)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: SafeArea(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('chapters')
                  .orderBy('number')
                  .snapshots(),
              builder: (context, chaptersSnapshot) {
                if (chaptersSnapshot.hasError) {
                  return Center(
                    child: Text(
                      'Σφάλμα: ${chaptersSnapshot.error}',
                      style: const TextStyle(color: Colors.white70),
                    ),
                  );
                }
                if (chaptersSnapshot.connectionState ==
                    ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(color: Colors.white),
                  );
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
          ),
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
