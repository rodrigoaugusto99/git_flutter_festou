import 'package:flutter/material.dart';

class FeedbacksPanel extends StatefulWidget {
  final ValueChanged<String> onNotePressed;
  final String text;
  final List<String> selectedNotes;

  const FeedbacksPanel({
    super.key,
    required this.onNotePressed,
    required this.text,
    required this.selectedNotes,
  });

  @override
  _FeedbacksPanelState createState() => _FeedbacksPanelState();
}

class _FeedbacksPanelState extends State<FeedbacksPanel> {
  String selectedNote = '0+';

  void updateSelectedNote(String note) {
    setState(() {
      selectedNote = note;
      widget.onNotePressed(selectedNote);
    });
  }

  bool isButtonActive(String note) {
    double selectedValue = double.parse(selectedNote.replaceAll('+', ''));
    double noteValue = double.parse(note.replaceAll('+', ''));
    return noteValue >= selectedValue;
  }

  @override
  Widget build(BuildContext context) {
    selectedNote = widget.selectedNotes.isNotEmpty
        ? '${widget.selectedNotes.map((e) => double.parse(e.replaceAll('+', ''))).reduce((a, b) => a < b ? a : b)}+'
        : '0+';

    const notes = <({String label, Color color})>[
      (label: '1+', color: Colors.red),
      (label: '2+', color: Colors.orange),
      (label: '3+', color: Color.fromARGB(255, 108, 209, 112)),
      (label: '4+', color: Colors.green),
      (label: '5+', color: Color.fromARGB(255, 9, 134, 13)),
    ];

    return SizedBox(
      width: double.infinity,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.text,
            style: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: Color(0xFF1C1426),
            ),
          ),
          const SizedBox(height: 12),
          LayoutBuilder(
            builder: (context, constraints) {
              const spacing = 8.0;
              // Mesma largura dos dias (grid de 4 colunas)
              const columns = 4;
              final itemWidth =
                  (constraints.maxWidth - spacing * 4 * (columns - 1)) /
                      columns;

              Widget chip(({String label, Color color}) note) {
                return SizedBox(
                  width: itemWidth,
                  height: 44,
                  child: _NoteChip(
                    label: note.label,
                    isActive: isButtonActive(
                      note.label.replaceAll('+', ''),
                    ),
                    onNotePressed: updateSelectedNote,
                    color: note.color,
                  ),
                );
              }

              List<Widget> withGaps(List<Widget> items) {
                final out = <Widget>[];
                for (var i = 0; i < items.length; i++) {
                  if (i > 0) out.add(const SizedBox(width: spacing));
                  out.add(items[i]);
                }
                return out;
              }

              // 3 + 2 centralizados
              return Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: withGaps(notes.take(3).map(chip).toList()),
                  ),
                  const SizedBox(height: spacing),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: withGaps(notes.skip(3).map(chip).toList()),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _NoteChip extends StatelessWidget {
  final String label;
  final Color color;
  final bool isActive;
  final ValueChanged<String> onNotePressed;

  const _NoteChip({
    required this.label,
    required this.color,
    required this.isActive,
    required this.onNotePressed,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => onNotePressed(label),
        child: Ink(
          decoration: BoxDecoration(
            color: isActive ? color : Colors.grey,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Center(
            child: Text(
              label,
              style: const TextStyle(
                fontFamily: 'Inter',
                color: Colors.white,
                fontWeight: FontWeight.w700,
                fontSize: 12,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
