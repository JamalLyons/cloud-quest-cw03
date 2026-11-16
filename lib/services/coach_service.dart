import 'package:cloud_functions/cloud_functions.dart';

class CoachService {
  final _askQuestCoach = FirebaseFunctions.instance.httpsCallable(
    'askQuestCoach',
  );

  Future<String> getHint(String question) async {
    final result = await _askQuestCoach.call({'question': question.trim()});
    return result.data['reply'] as String;
  }
}
