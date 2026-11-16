import 'package:cloud_functions/cloud_functions.dart';

class RewardService {
  final _completeToday = FirebaseFunctions.instance.httpsCallable(
    'completeToday',
  );

  // Sends only the challenge id. The server decides who the user is and what they earn.
  Future<Map<String, dynamic>> completeChallenge() async {
    final result = await _completeToday.call({'challengeId': 'today'});
    return Map<String, dynamic>.from(result.data);
  }
}
