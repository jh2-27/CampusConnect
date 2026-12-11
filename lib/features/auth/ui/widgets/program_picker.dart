import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

import '../../../../core/theme/app_theme.dart';
import '../../models/program.dart';

class ProgramPicker extends StatefulWidget {
  const ProgramPicker({
    super.key,
    required this.label,
    required this.controller,
    required this.enabled,
    required this.loadPrograms,
    required this.onSelection,
  });

  final String label;
  final TextEditingController controller;
  final bool enabled;
  final Future<List<Program>> Function() loadPrograms;
  final ValueChanged<Program?> onSelection;

  @override
  State<ProgramPicker> createState() => _ProgramPickerState();
}

class _ProgramPickerState extends State<ProgramPicker> {
  final _focus = FocusNode();
  Future<List<Program>>? _search;
  String? _query;

  Future<List<Program>> _matches(String text) {
    if (text.trim().isEmpty) return Future.value([]);
    if (_query != text || _search == null) {
      _query = text;
      _search = widget.loadPrograms().then(
        (catalog) => Program.search(catalog, text),
      );
    }
    return _search!;
  }

  void _retry() {
    final value = widget.controller.value;
    _query = null;
    _focus.requestFocus();
    widget.controller.clear();
    widget.controller.value = value;
    setState(() {});
  }

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = ShadTheme.of(context).colorScheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(widget.label, style: AppTheme.caption(context)),
        const SizedBox(height: 6),
        RawAutocomplete<Program>(
          textEditingController: widget.controller,
          focusNode: _focus,
          optionsViewOpenDirection: OptionsViewOpenDirection.mostSpace,
          displayStringForOption: (program) => program.name,
          optionsBuilder: (value) async {
            if (!_focus.hasFocus || !widget.enabled) return [];
            try {
              return await _matches(value.text);
            } catch (_) {
              return [];
            }
          },
          onSelected: (program) {
            setState(() {
              _search = null;
              _query = null;
            });
            widget.onSelection(program);
            _focus.unfocus();
          },
          fieldViewBuilder: (context, controller, focus, submit) => ShadInput(
            controller: controller,
            focusNode: focus,
            enabled: widget.enabled,
            placeholder: const Text('Search programs'),
            onChanged: (text) {
              widget.onSelection(null);
              setState(() {
                if (text.trim().isEmpty) {
                  _search = null;
                  _query = null;
                }
              });
            },
            onSubmitted: (_) => submit(),
          ),
          optionsViewBuilder: (context, select, options) {
            final highlighted = AutocompleteHighlightedOption.of(context);
            final programs = options.toList();
            return Material(
              color: colors.popover,
              elevation: 4,
              borderRadius: BorderRadius.circular(8),
              clipBehavior: Clip.antiAlias,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 240),
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      for (var i = 0; i < programs.length; i++)
                        Builder(
                          builder: (rowContext) {
                            if (i == highlighted) {
                              WidgetsBinding.instance.addPostFrameCallback((_) {
                                if (rowContext.mounted) {
                                  Scrollable.ensureVisible(
                                    rowContext,
                                    alignment: 0.5,
                                  );
                                }
                              });
                            }
                            final program = programs[i];
                            return ListTile(
                              tileColor: i == highlighted
                                  ? colors.accent
                                  : null,
                              title: Text(program.name),
                              subtitle: Text(program.faculty),
                              onTap: () => select(program),
                            );
                          },
                        ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
        if (_search != null && widget.controller.text.trim().isNotEmpty)
          FutureBuilder<List<Program>>(
            key: ObjectKey(_search),
            future: _search,
            builder: (_, snapshot) {
              if (snapshot.hasError) {
                return Row(
                  children: [
                    const Expanded(child: Text('Couldn’t load programs.')),
                    TextButton(
                      onPressed: widget.enabled ? _retry : null,
                      child: const Text('Retry'),
                    ),
                  ],
                );
              }
              if (!snapshot.hasData) return const LinearProgressIndicator();
              if (snapshot.data!.isEmpty) {
                return const Text('No programs found. Try another name.');
              }
              return const SizedBox.shrink();
            },
          ),
      ],
    );
  }
}
