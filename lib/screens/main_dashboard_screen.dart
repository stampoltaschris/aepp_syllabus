import 'package:flutter/material.dart';
import 'home_screen.dart';
import 'school_books_screen.dart'; // Θα το φτιάξουμε στο επόμενο βήμα

class MainDashboardScreen extends StatelessWidget {
  const MainDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Πληροφορική Πανελλαδικών',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        backgroundColor: const Color(0xFF0F172A),
        centerTitle: true,
      ),
      body: Container(
        //εδώ ξεκινάνε οι αλλαγές για το background
        color: const Color(0xFFF8FAFC),
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              'Καλώς ήρθατε!',
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
                color: Color(0xFF0F172A),
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Επιλέξτε την ενέργεια που θέλετε να πραγματοποιήσετε:',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 15, color: Colors.black54),
            ),
            const SizedBox(height: 40),

            // Κάρτα 1: Σχολικά Βιβλία
            _buildDashboardCard(
              context,
              title: '1. Σχολικά Βιβλία',
              subtitle:
                  'Προβολή διδακτικών βιβλίων ΑΕΠΠ & Συμπληρωματικού Τεύχους (PDF)',
              icon: Icons.menu_book_rounded,
              color: const Color(0xFF0284C7),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const SchoolBooksScreen()),
                );
              },
            ),

            const SizedBox(height: 20),

            // Κάρτα 2: Syllabus (Προγραμματισμός Ύλης & Θέματα)
            _buildDashboardCard(
              context,
              title: '2. Syllabus & Διαχείριση',
              subtitle:
                  'Παρακολούθηση ύλης, διαχείριση ερωτήσεων & παραγωγή τεστ',
              icon: Icons.assignment_turned_in_rounded,
              color: const Color(0xFF0F172A),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const HomeScreen()),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDashboardCard(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, size: 40, color: color),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style:
                          const TextStyle(fontSize: 13, color: Colors.black54),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.arrow_forward_ios_rounded,
                  color: Colors.grey, size: 18),
            ],
          ),
        ),
      ),
    );
  }
}
