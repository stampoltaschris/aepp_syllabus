import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class GenerateTestScreen extends StatefulWidget {
  const GenerateTestScreen({super.key});

  @override
  State<GenerateTestScreen> createState() => _GenerateTestScreenState();
}

class _GenerateTestScreenState extends State<GenerateTestScreen> {
  bool filterNational = false;
  bool filterCompletedOnly = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Παραγωγή Τεστ 🎯',
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: const Color(0xFF0F172A),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('chapters').snapshots(),
        builder: (context, chapterSnapshot) {
          if (!chapterSnapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          List<String> taughtLabels = [];
          for (var doc in chapterSnapshot.data!.docs) {
            final data = doc.data() as Map<String, dynamic>;
            final int num = data['number'] ?? 0;
            final String title = data['title'] ?? '';
            final bool isB2 = data['isBook2'] ?? false;
            final Map subTasks = data['subTasks'] ?? {};
            subTasks.forEach((key, val) {
              if (val == true) {
                taughtLabels.add(
                  isB2
                      ? 'Βιβλίο 2 (Πληροφορική Συμπληρωματικό Τεύχος) - Ενότητα $num: $title'
                      : 'Βιβλίο 1 (Ανάπτυξη Εφαρμογών σε Προγραμματιστικό Περιβάλλον) - Κεφάλαιο $num: $title',
                );
              }
            });
          }

          return Column(
            children: [
              SwitchListTile(
                title: const Text("Μόνο θέματα Πανελληνίων"),
                value: filterNational,
                onChanged: (v) => setState(() => filterNational = v),
              ),
              SwitchListTile(
                title: const Text("Μόνο από ολοκληρωμένα κεφάλαια"),
                value: filterCompletedOnly,
                onChanged: (v) => setState(() => filterCompletedOnly = v),
              ),
              const Divider(),
              Expanded(
                child: StreamBuilder<QuerySnapshot>(
                  stream: FirebaseFirestore.instance
                      .collection('questions')
                      .snapshots(),
                  builder: (context, qSnapshot) {
                    if (!qSnapshot.hasData) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    final testQuestions = qSnapshot.data!.docs.where((doc) {
                      final data = doc.data() as Map<String, dynamic>;

                      if (filterNational && data['isNationalExam'] != true) {
                        return false;
                      }

                      if (filterCompletedOnly) {
                        final List cats = data['categories'] ?? [];
                        if (!cats
                            .any((c) => taughtLabels.contains(c.toString()))) {
                          return false;
                        }
                      }
                      return true;
                    }).toList();

                    if (testQuestions.isEmpty) {
                      return const Center(
                        child:
                            Text("Δεν βρέθηκαν ερωτήσεις με αυτά τα κριτήρια."),
                      );
                    }

                    return ListView.builder(
                      itemCount: testQuestions.length,
                      itemBuilder: (context, index) {
                        final q =
                            testQuestions[index].data() as Map<String, dynamic>;
                        final String text = q['text'] ?? '';
                        final int points = q['points'] ?? 0;
                        final String imageUrl = q['imageUrl'] ?? '';

                        return Card(
                          margin: const EdgeInsets.symmetric(
                              vertical: 8, horizontal: 16),
                          child: Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Ερώτηση ${index + 1} ($points μ.)',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Colors.black54,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  text,
                                  style: const TextStyle(fontSize: 15),
                                ),
                                if (imageUrl.isNotEmpty &&
                                    imageUrl.trim().startsWith('http')) ...[
                                  const SizedBox(height: 12),
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(8),
                                    child: AspectRatio(
                                      aspectRatio: 2 / 1,
                                      child: Image.network(
                                        imageUrl,
                                        fit: BoxFit.contain,
                                        width: double.infinity,
                                        errorBuilder:
                                            (context, error, stackTrace) {
                                          return const Center(
                                            child:
                                                Text('Σφάλμα φόρτωσης εικόνας'),
                                          );
                                        },
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
