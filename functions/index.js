const { initializeApp } = require('firebase-admin/app');
const { getFirestore, FieldValue } = require('firebase-admin/firestore');
const { onCall, HttpsError } = require('firebase-functions/v2/https');
const { askQuestCoach } = require('./questCoach');

initializeApp();
const db = getFirestore();

// Awards 10 points and the First Quest badge once.
// The uid comes from the verified sign-in, never from the request data.
exports.completeToday = onCall(async (request) => {
  if (!request.auth) {
    throw new HttpsError('unauthenticated', 'Sign in first.');
  }
  if (request.data?.challengeId !== 'today') {
    throw new HttpsError('invalid-argument', 'Unknown challenge.');
  }

  const uid = request.auth.uid;
  const challengeRef = db.doc('challenges/today');
  const progressRef = db.doc(`users/${uid}/progress/today`);

  return db.runTransaction(async (tx) => {
    const challenge = await tx.get(challengeRef);
    const progress = await tx.get(progressRef);

    if (!challenge.exists) {
      throw new HttpsError('not-found', 'Today\'s challenge is not available.');
    }

    // Already completed: return the existing reward and write nothing.
    if (progress.exists) {
      const p = progress.data();
      return { alreadyCompleted: true, completed: true, points: p.points, badgeId: p.badgeId };
    }

    tx.create(progressRef, {
      completed: true,
      points: 10,
      badgeId: 'first-quest',
      completedAt: FieldValue.serverTimestamp(),
    });
    return { alreadyCompleted: false, completed: true, points: 10, badgeId: 'first-quest' };
  });
});

exports.askQuestCoach = onCall((request) => askQuestCoach(db, request));
