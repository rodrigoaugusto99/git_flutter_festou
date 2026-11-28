import 'package:flutter/material.dart';

class PerguntasFrequentes extends StatefulWidget {
  final List<Map<String, dynamic>> perguntas;

  const PerguntasFrequentes({super.key, required this.perguntas});

  @override
  State<PerguntasFrequentes> createState() => _PerguntasFrequentesState();
}

class _PerguntasFrequentesState extends State<PerguntasFrequentes>
    with TickerProviderStateMixin {
  static const _bg = Color(0xFFFAF7FC);
  static const _ink = Color(0xFF1C1426);
  static const _muted = Color(0xFF8A8096);
  static const _accent = Color(0xFF7C3AED);

  List<bool> _expandedStates = [];
  late List<AnimationController> _controllers;
  late List<Animation<double>> _heightAnimations;

  @override
  void initState() {
    super.initState();
    _expandedStates = List.generate(widget.perguntas.length, (index) => false);

    _controllers = List.generate(
      widget.perguntas.length,
      (index) => AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 300),
      ),
    );

    _heightAnimations = _controllers
        .map((controller) => CurvedAnimation(
              parent: controller,
              curve: Curves.easeInOut,
            ))
        .toList();
  }

  void _toggleExpansion(int index) {
    setState(() {
      if (_expandedStates[index]) {
        _controllers[index].reverse();
      } else {
        _controllers[index].forward();
      }
      _expandedStates[index] = !_expandedStates[index];
    });
  }

  @override
  void dispose() {
    for (var controller in _controllers) {
      controller.dispose();
    }
    super.dispose();
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
      child: Row(
        children: [
          Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () => Navigator.of(context).pop(),
              child: Ink(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  color: Colors.white,
                  border: Border.all(color: const Color(0xFFE8DFF8)),
                  boxShadow: [
                    BoxShadow(
                      color: _accent.withOpacity(0.07),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.arrow_back_rounded,
                  color: _ink,
                  size: 22,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Perguntas frequentes',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontWeight: FontWeight.w700,
                    fontSize: 22,
                    letterSpacing: -0.2,
                    color: _ink,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'Tire suas dúvidas rapidamente',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontWeight: FontWeight.w500,
                    fontSize: 13,
                    color: _muted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            Expanded(
              child: ListView.builder(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
                itemCount: widget.perguntas.length,
                itemBuilder: (context, index) {
                  final question = widget.perguntas[index]['question'];
                  final response = widget.perguntas[index]['response'];
                  final expanded = _expandedStates[index];

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: expanded
                              ? const Color(0xFFD8C4FF)
                              : const Color(0xFFE8DFF8),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: _accent.withOpacity(0.05),
                            blurRadius: 14,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          Material(
                            color: Colors.transparent,
                            child: InkWell(
                              borderRadius: BorderRadius.circular(18),
                              onTap: () => _toggleExpansion(index),
                              child: Padding(
                                padding: const EdgeInsets.fromLTRB(
                                    14, 14, 12, 14),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 36,
                                      height: 36,
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFF7F1FF),
                                        borderRadius:
                                            BorderRadius.circular(11),
                                      ),
                                      child: const Icon(
                                        Icons.help_outline_rounded,
                                        color: _accent,
                                        size: 18,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Text(
                                        question,
                                        style: const TextStyle(
                                          fontFamily: 'Inter',
                                          fontWeight: FontWeight.w700,
                                          fontSize: 14,
                                          color: _ink,
                                        ),
                                      ),
                                    ),
                                    AnimatedRotation(
                                      turns: expanded ? 0.5 : 0,
                                      duration:
                                          const Duration(milliseconds: 300),
                                      child: const Icon(
                                        Icons.keyboard_arrow_down_rounded,
                                        color: _accent,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          SizeTransition(
                            sizeFactor: _heightAnimations[index],
                            axisAlignment: -1.0,
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(
                                  14, 0, 14, 14),
                              child: Align(
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  response,
                                  style: const TextStyle(
                                    fontFamily: 'Inter',
                                    fontSize: 13,
                                    fontWeight: FontWeight.w500,
                                    color: _muted,
                                    height: 1.45,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
