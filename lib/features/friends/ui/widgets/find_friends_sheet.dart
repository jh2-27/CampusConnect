import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../../core/routing/signed_in_scope.dart';
import '../../models/student_profile.dart';
import '../friend_action.dart';
import '../student_row.dart';

Future<void> showFindFriendsSheet(BuildContext context) => showShadSheet<void>(
  context: context,
  builder: (_) => const _FindFriendsSheet(),
);

class _FindFriendsSheet extends StatefulWidget {
  const _FindFriendsSheet();

  @override
  State<_FindFriendsSheet> createState() => _FindFriendsSheetState();
}

class _FindFriendsSheetState extends State<_FindFriendsSheet> {
  final _form = GlobalKey<ShadFormState>();
  StudentProfile? _result;
  String? _message;
  bool _searching = false;

  Future<void> _search() async {
    final form = _form.currentState;
    if (_searching || form == null || !form.saveAndValidate()) return;
    final friends = SignedInScope.of(context).friends;
    setState(() {
      _searching = true;
      _message = null;
      _result = null;
    });
    try {
      final found = await friends.findByUsername(
        form.value['username'] as String,
      );
      if (mounted) {
        setState(() {
          _result = found;
          if (found == null) _message = 'No student found with that username.';
        });
      }
    } catch (_) {
      if (mounted) setState(() => _message = 'Search failed. Try again.');
    } finally {
      if (mounted) setState(() => _searching = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = SignedInScope.of(context);
    final result = _result;
    return ShadSheet(
      title: const Text('Find friends'),
      child: SingleChildScrollView(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ShadForm(
              key: _form,
              child: ShadInputFormField(
                id: 'username',
                label: const Text('Username'),
                placeholder: const Text('@username'),
                validator: (value) => StudentProfile.isValidUsername(value)
                    ? null
                    : 'Enter a valid username.',
                onSubmitted: (_) => _search(),
              ),
            ),
            const SizedBox(height: 12),
            ShadButton(
              onPressed: _searching ? null : _search,
              child: Text(_searching ? 'Searching…' : 'Search'),
            ),
            if (_message != null)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Text(_message!),
              ),
            if (result != null) ...[
              const SizedBox(height: 12),
              StreamBuilder(
                stream: state.connections,
                builder: (context, snapshot) => ShadCard(
                  child: StudentRow(
                    student: result,
                    trailing: snapshot.hasError
                        ? const Text('Could not load relationship status.')
                        : snapshot.data == null
                        ? const ShadProgress()
                        : FriendAction(
                            key: ValueKey(result.userId),
                            studentId: result.userId,
                            connections: snapshot.data!,
                          ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
