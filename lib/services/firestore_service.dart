import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreService {
  static Future<void> initializeChaptersIfNeeded() async {
    final chaptersRef = FirebaseFirestore.instance.collection('chapters');
    final snapshot = await chaptersRef.limit(1).get();

    if (snapshot.docs.isEmpty) {
      final List<Map<String, dynamic>> initialChapters = [
        {
          'number': 1,
          'title': 'Ανάλυση Προβλήματος',
          'isBook2': false,
          'subTasks': {
            '1.1 Η έννοια του προβλήματος': false,
            '1.2 Κατηγορίες προβλημάτων': false,
          },
        },
        {
          'number': 2,
          'title': 'Βασικές Έννοιες Αλγορίθμων',
          'isBook2': false,
          'subTasks': {
            '2.1 Τι είναι αλγόριθμος': false,
            '2.4 Κριτήρια αλγορίθμου': false,
            '2.4.1 Δομή Επιλογής': false,
          },
        },
        {
          'number': 3,
          'title': 'Δομές Δεδομένων και Αλγόριθμοι',
          'isBook2': false,
          'subTasks': {
            '3.1 Στατικές Δομές': false,
            '3.2 Δυναμικές Δομές': false,
          },
        },
        {
          'number': 4,
          'title': 'Τεχνικές Σχεδίασης Αλγορίθμων',
          'isBook2': false,
          'subTasks': {'4.1 Μέθοδος Διαίρει και Βασίλευε': false},
        },
        {
          'number': 6,
          'title': 'Εισαγωγή στον Προγραμματισμό',
          'isBook2': false,
          'subTasks': {'6.1 Φιλοσοφία γλωσσών': false},
        },
        {
          'number': 7,
          'title': 'Βασικές Έννοιες Προγραμματισμού',
          'isBook2': false,
          'subTasks': {'7.1 Σταθερές': false, '7.2 Μεταβλητές': false},
        },
        {
          'number': 8,
          'title': 'Επιλογή και Επανάληψη',
          'isBook2': false,
          'subTasks': {'8.1 Δομή Όσο': false, '8.2 Δομή Μέχρις Ότου': false},
        },
        {
          'number': 9,
          'title': 'Πίνακες',
          'isBook2': false,
          'subTasks': {
            '9.1 Μονοδιάστατοι πίνακες': false,
            '9.2 Δισδιάστατοι πίνακες': false,
          },
        },
        {
          'number': 10,
          'title': 'Υποπρογράμματα',
          'isBook2': false,
          'subTasks': {'10.1 Διαδικασίες': false, '10.2 Συναρτήσεις': false},
        },
        {
          'number': 13,
          'title': 'Εκσφαλμάτωση Προγράμματος',
          'isBook2': false,
          'subTasks': {'13.1 Κατηγορίες λαθών': false},
        },
        {
          'number': 1,
          'title': 'Δομές Δεδομένων και Αλγόριθμοι',
          'isBook2': true,
          'subTasks': {'1.1 Στοίβα': false, '1.2 Ουρά': false},
        },
        {
          'number': 2,
          'title': 'Τεχνικές Σχεδίασης Αλγορίθμων',
          'isBook2': true,
          'subTasks': {'2.1 Δυναμικός Προγραμματισμός': false},
        },
        {
          'number': 3,
          'title': 'Επιλογή και Επανάληψη',
          'isBook2': true,
          'subTasks': {'3.1 Σύνθετες Δομές': false},
        },
        {
          'number': 4,
          'title': 'Σύγχρονα Προγραμματιστικά Περιβάλλοντα',
          'isBook2': true,
          'subTasks': {'4.1 Αντικειμενοστρέφεια': false},
        },
        {
          'number': 5,
          'title': 'Εκσφαλμάτωση Προγράμματος',
          'isBook2': true,
          'subTasks': {'5.1 Διαγνωστικά εργαλεία': false},
        },
      ];

      for (var ch in initialChapters) {
        await chaptersRef.add(ch);
      }
    }
  }
}
