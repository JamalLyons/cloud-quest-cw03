import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import '../services/challenge_service.dart';
import '../services/coach_service.dart';
import '../services/reward_service.dart';

class ChallengeScreen extends StatefulWidget {
  const ChallengeScreen({super.key, required this.user});
  final User user;

  @override
  State<ChallengeScreen> createState() => _ChallengeScreenState();
}

class _ChallengeScreenState extends State<ChallengeScreen> {
  late final _challengeService = ChallengeService(widget.user.uid);
  final _coach = CoachService();
  final _rewards = RewardService();
  final _question = TextEditingController();

  bool _loadingHint = false;
  bool _completing = false;
  String? _hint;
  String? _message;

  @override
  void dispose() {
    _question.dispose();
    super.dispose();
  }

  Future<void> _getHint() async {
    if (_question.text.trim().isEmpty) {
      setState(() => _hint = 'Type a question first.');
      return;
    }
    setState(() => _loadingHint = true);
    try {
      final reply = await _coach.getHint(_question.text);
      if (mounted) setState(() => _hint = reply);
    } on FirebaseFunctionsException {
      if (mounted) {
        setState(() => _hint = 'The coach is unavailable. Try again.');
      }
    } finally {
      if (mounted) setState(() => _loadingHint = false);
    }
  }

  Future<void> _complete() async {
    setState(() => _completing = true);
    try {
      final result = await _rewards.completeChallenge();
      if (!mounted) return;
      setState(() {
        _message = result['alreadyCompleted'] == true
            ? 'Already completed. Your reward is unchanged.'
            : 'Quest complete! +10 points and the First Quest badge.';
      });
    } on FirebaseFunctionsException catch (e) {
      if (mounted) {
        setState(
          () => _message = e.message ?? 'Could not complete. Try again.',
        );
      }
    } finally {
      if (mounted) setState(() => _completing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Today\'s Quest'),
        actions: [
          IconButton(
            tooltip: 'Sign out',
            icon: const Icon(Icons.logout),
            onPressed: () => AuthService().signOut(),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Signed in as ${widget.user.email}'),
              const SizedBox(height: 12),

              // Today's challenge
              StreamBuilder(
                stream: _challengeService.challenge(),
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return const Text('Could not load the challenge.');
                  }
                  if (!snapshot.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  final data = snapshot.data!.data();
                  if (data == null) {
                    return const Text(
                      'Today\'s challenge is not available yet.',
                    );
                  }
                  return Card(
                    child: ListTile(
                      title: Text(data['title'] ?? ''),
                      subtitle: Text(data['prompt'] ?? ''),
                    ),
                  );
                },
              ),

              // This learner's progress
              StreamBuilder(
                stream: _challengeService.progress(),
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return const Text('Could not load your progress.');
                  }
                  if (!snapshot.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  final data = snapshot.data!.data();
                  final completed = data?['completed'] == true;
                  final points = data?['points'] ?? 0;
                  final badge = completed ? 'First Quest' : 'None';
                  return Card(
                    child: ListTile(
                      leading: Icon(
                        completed ? Icons.emoji_events : Icons.flag_outlined,
                      ),
                      title: Text(
                        completed ? 'Completed' : 'Not completed yet',
                      ),
                      subtitle: Text('Points: $points • Badge: $badge'),
                    ),
                  );
                },
              ),
              const SizedBox(height: 16),

              // Quest Coach
              TextField(
                controller: _question,
                maxLength: 300,
                decoration: const InputDecoration(
                  labelText: 'Ask the Quest Coach for a hint',
                  border: OutlineInputBorder(),
                ),
              ),
              OutlinedButton(
                onPressed: _loadingHint ? null : _getHint,
                child: Text(_loadingHint ? 'Thinking…' : 'Get hint'),
              ),
              // Shown as plain text only.
              if (_hint != null)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Text(_hint!),
                  ),
                ),
              const Divider(height: 32),

              // Only this button can request a reward.
              FilledButton(
                onPressed: _completing ? null : _complete,
                child: const Text('Complete challenge'),
              ),
              if (_message != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(_message!),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
