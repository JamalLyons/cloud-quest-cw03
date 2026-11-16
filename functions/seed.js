// Adds challenges/today to the Firestore emulator. Run: npm run seed
process.env.FIRESTORE_EMULATOR_HOST = '127.0.0.1:8080';
const { initializeApp } = require('firebase-admin/app');
const { getFirestore } = require('firebase-admin/firestore');

initializeApp({ projectId: 'my-product-app-e359e' });

getFirestore().doc('challenges/today').set({
  title: 'Build Your First Cloud Quest',
  prompt: 'Sign in, read today\'s challenge from Firestore, ask Quest Coach for one hint, then press Complete challenge.',
}).then(() => console.log('Seeded challenges/today'));
