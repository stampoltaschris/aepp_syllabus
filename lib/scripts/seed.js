const admin = require('firebase-admin');
const { cert } = require('firebase-admin/app');
const { getFirestore } = require('firebase-admin/firestore');
const fs = require('fs');

const serviceAccount = require('./serviceAccountKey.json');

// Αρχικοποίηση Firebase Admin
admin.initializeApp({
  credential: cert(serviceAccount)
});

const db = getFirestore();
const chapters = JSON.parse(fs.readFileSync('./chapters.json', 'utf8'));

async function uploadData() {
  const collectionRef = db.collection('chapters');
  
  console.log('Έναρξη εισαγωγής κεφαλαίων...');
  for (const chapter of chapters) {
    await collectionRef.add(chapter);
    console.log(`Προστέθηκε: ${chapter.isBook2 ? 'Βιβλίο 2' : 'Βιβλίο 1'} - Κεφάλαιο ${chapter.number}: ${chapter.title}`);
  }
  console.log('Ολοκληρώθηκε η εισαγωγή όλων των κεφαλαίων!');
}

uploadData().catch(console.error);