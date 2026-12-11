class Program {
  const Program({required this.id, required this.name, required this.faculty});

  final String id;
  final String name;
  final String faculty;

  static List<Program> search(List<Program> catalog, String text) {
    final query = text.trim().toLowerCase();
    if (query.isEmpty) return [];
    final exact = <Program>[];
    final prefixes = <Program>[];
    final words = <Program>[];
    for (final program in catalog) {
      final name = program.name.toLowerCase();
      if (name == query) {
        exact.add(program);
      } else if (name.startsWith(query)) {
        prefixes.add(program);
      } else if (name
          .split(RegExp(r'[^a-z0-9]+'))
          .any((word) => word.startsWith(query))) {
        words.add(program);
      }
    }
    return [...exact, ...prefixes, ...words];
  }
}

class ProgramUnavailable implements Exception {
  const ProgramUnavailable();
  @override
  String toString() =>
      'This program has changed. Choose a program from the list again.';
}
