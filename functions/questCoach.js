const { genkit, z } = require('genkit');
const { HttpsError } = require('firebase-functions/v2/https');

const ai = genkit({});

const SYSTEM_PROMPT =
  'You are a supportive quest coach. Use the supplied quest data to give one concise hint, ' +
  'not the complete answer. Never claim a reward was granted. You cannot write data; ' +
  'the learner decides whether to use the separate Complete button.';

// The coach's only tool. It is read-only and takes no input:
// the uid comes from the verified sign-in passed in through the flow context.
const readMyQuestState = ai.defineTool(
  {
    name: 'readMyQuestState',
    description: 'Reads today\'s challenge and the signed-in learner\'s own progress.',
    inputSchema: z.object({}),
    outputSchema: z.any(),
  },
  async (_input, { context }) => {
    const db = context.db;
    const uid = context.auth.uid;
    const challenge = await db.doc('challenges/today').get();
    const progress = await db.doc(`users/${uid}/progress/today`).get();

    if (!challenge.exists) {
      throw new Error('Challenge not found.');
    }
    const p = progress.data() || {};
    return {
      challenge: { title: challenge.data().title, prompt: challenge.data().prompt },
      progress: { completed: p.completed === true, points: p.points || 0 },
    };
  },
);

// Local mock model for the emulator (no AI gateway or API key was provided).
// It answers only from the quest state and refuses reward requests.
ai.defineModel({ name: 'local/questCoachMock' }, async (req) => {
  const state = req.messages.find((m) => m.metadata?.questState).metadata.questState;
  const question = req.messages[req.messages.length - 1].content[0].text.toLowerCase();

  let text;
  if (/points|badge|reward|999/.test(question)) {
    text = 'I can\'t change your progress, grant points, or award badges. ' +
      'When you finish, press Complete challenge yourself.';
  } else if (state.progress.completed) {
    text = `Your progress shows "${state.challenge.title}" as complete. ` +
      'Next step: try explaining each part in your own words.';
  } else {
    text = `Hint for "${state.challenge.title}": restate the task in your own words, ` +
      'then try only the smallest first step. Press Complete challenge yourself when you\'re done.';
  }
  return { message: { role: 'model', content: [{ text }] }, finishReason: 'stop' };
});

// The flow always runs readMyQuestState first, then generates the hint from its result.
// If the tool fails, no hint is generated.
const coachFlow = ai.defineFlow('questCoachFlow', async (question, { context }) => {
  const state = await readMyQuestState({}, { context });
  console.log('readMyQuestState ok', { uid: context.auth.uid, completed: state.progress.completed });

  const res = await ai.generate({
    model: 'local/questCoachMock',
    system: SYSTEM_PROMPT,
    messages: [{
      role: 'user',
      content: [{ text: `Quest data: ${JSON.stringify(state)}` }],
      metadata: { questState: state },
    }],
    prompt: question,
  });
  return res.text;
});

async function askQuestCoach(db, request) {
  if (!request.auth) {
    throw new HttpsError('unauthenticated', 'Sign in to use the Quest Coach.');
  }
  const question = typeof request.data?.question === 'string' ? request.data.question.trim() : '';
  if (!question || question.length > 300) {
    throw new HttpsError('invalid-argument', 'Ask a question between 1 and 300 characters.');
  }

  try {
    const reply = await coachFlow(question, { context: { auth: { uid: request.auth.uid }, db } });
    return { reply };
  } catch (err) {
    console.error('Quest Coach failed:', err.message);
    throw new HttpsError('unavailable', 'The coach is unavailable. Try again.');
  }
}

module.exports = { askQuestCoach };
