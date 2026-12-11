import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/program.dart';

class ProgramRepository {
  ProgramRepository({FirebaseFirestore? firestore})
    : _programs = (firestore ?? FirebaseFirestore.instance).collection(
        'programs',
      );

  final CollectionReference<Map<String, dynamic>> _programs;

  Future<List<Program>> loadActive() async {
    final result = await _programs.where('active', isEqualTo: true).get();
    final programs = [
      for (final doc in result.docs)
        Program(
          id: doc.id,
          name: doc.data()['name'] as String,
          faculty: doc.data()['faculty'] as String,
        ),
    ]..sort((a, b) => a.name.compareTo(b.name));
    if (programs.isEmpty) throw StateError('No active programs are available.');
    return programs;
  }

  Future<bool> isCurrent(String id, String name) async {
    final data =
        (await _programs.doc(id).get(const GetOptions(source: Source.server)))
            .data();
    return data?['active'] == true && data?['name'] == name;
  }
}
