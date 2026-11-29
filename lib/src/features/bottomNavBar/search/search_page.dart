import 'dart:async';

import 'package:animate_do/animate_do.dart';
import 'package:festou/src/features/loading_indicator.dart';
import 'package:festou/src/features/register/space/widgets/services_panel.dart';
import 'package:festou/src/features/register/space/widgets/type_panel.dart';
import 'package:festou/src/features/register/space/widgets/weekdays_panel.dart';
import 'package:festou/src/features/show%20spaces/filter/widgets/feedbacks_panel.dart';
import 'package:flutter/material.dart';
import 'package:festou/src/features/bottomNavBar/search/search_page_vm.dart';
import 'package:festou/src/features/space%20card/widgets/new_space_card.dart';
import 'package:festou/src/models/space_model.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import '../bottom_navbar_locatario_page.dart';
import 'package:lottie/lottie.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  static const _bg = Color(0xFFFAF7FC);
  static const _ink = Color(0xFF1C1426);
  static const _muted = Color(0xFF8A8096);
  static const _accent = Color(0xFF7C3AED);

  final _controller = TextEditingController();
  final _focusNode = FocusNode();
  final SearchViewModel searchViewModel = SearchViewModel();

  final PagingController<int, SpaceModel> _pagingController =
      PagingController(firstPageKey: 0);

  static const int _pageSize = 8;
  Timer? _debounce;
  String _activeQuery = '';

  @override
  void initState() {
    super.initState();
    searchViewModel.init();
    searchViewModel.addListener(_onVmChanged);
    _controller.addListener(_onTextChanged);
    _focusNode.addListener(() => setState(() {}));
    _pagingController.addPageRequestListener((pageKey) {
      final query = _activeQuery;
      final hasFilters = searchViewModel.hasActiveFilters;
      if (query.isEmpty && !hasFilters) {
        _pagingController.appendLastPage([]);
        return;
      }
      _fetchPage(pageKey, query);
    });
  }

  void _onVmChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.removeListener(_onTextChanged);
    searchViewModel.removeListener(_onVmChanged);
    _controller.dispose();
    _focusNode.dispose();
    _pagingController.dispose();
    searchViewModel.dispose();
    super.dispose();
  }

  void _onTextChanged() {
    setState(() {});
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), () {
      final searchText = _controller.text.trim();
      _activeQuery = searchText;
      _pagingController.refresh();
    });
  }

  Future<void> _fetchPage(int pageKey, String query) async {
    try {
      final newItems =
          await searchViewModel.getPaginatedSpaces(pageKey, _pageSize, query);

      if (query != _activeQuery) return;

      final isLastPage = newItems.length < _pageSize;
      if (isLastPage) {
        _pagingController.appendLastPage(newItems);
      } else {
        final nextPageKey = pageKey + newItems.length;
        _pagingController.appendPage(newItems, nextPageKey);
      }
    } catch (error) {
      _pagingController.error = error;
    }
  }

  void _clearSearch() {
    _debounce?.cancel();
    _controller.clear();
    _activeQuery = '';
    _pagingController.refresh();
    _focusNode.requestFocus();
    setState(() {});
  }

  void _clearAppliedFilters() {
    searchViewModel.clearFilters();
    setState(() {});
    _pagingController.refresh();
  }

  void _goHome() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => const BottomNavBarLocatarioPage(),
      ),
    );
  }

  Future<void> _showFilterModal() async {
    var draft = searchViewModel.filters.copyWith(
      selectedTypes: [...searchViewModel.filters.selectedTypes],
      selectedServices: [...searchViewModel.filters.selectedServices],
      availableDays: [...searchViewModel.filters.availableDays],
      selectedNotes: [...searchViewModel.filters.selectedNotes],
    );

    final y = MediaQuery.of(context).size.height;

    await showModalBottomSheet<void>(
      isScrollControlled: true,
      context: context,
      backgroundColor: Colors.transparent,
      builder: (BuildContext context) {
        return StatefulBuilder(builder: (context, setModalState) {
          final bottom = MediaQuery.of(context).viewPadding.bottom;

          void toggleType(String value) {
            final next = [...draft.selectedTypes];
            next.contains(value) ? next.remove(value) : next.add(value);
            draft = draft.copyWith(selectedTypes: next);
            setModalState(() {});
          }

          void toggleService(String value) {
            final next = [...draft.selectedServices];
            next.contains(value) ? next.remove(value) : next.add(value);
            draft = draft.copyWith(selectedServices: next);
            setModalState(() {});
          }

          void toggleDay(String value) {
            final next = [...draft.availableDays];
            next.contains(value) ? next.remove(value) : next.add(value);
            draft = draft.copyWith(availableDays: next);
            setModalState(() {});
          }

          void selectNotes(String note) {
            const allNotes = ['1', '2', '3', '4', '5'];
            final cleanNote = note.replaceAll('+', '');
            final startIndex = allNotes.indexOf(cleanNote);
            final selectedNotes = <String>[];
            if (startIndex != -1) {
              for (var i = startIndex; i < allNotes.length; i++) {
                selectedNotes.add(allNotes[i]);
              }
            }
            draft = draft.copyWith(selectedNotes: selectedNotes);
            setModalState(() {});
          }

          return Container(
            height: y * 0.86,
            decoration: const BoxDecoration(
              color: Color(0xFFFAF7FC),
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
            child: Column(
              children: [
                const SizedBox(height: 10),
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: const Color(0xFFD9CFF0),
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 12, 8),
                  child: Row(
                    children: [
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Filtrar espaços',
                              style: TextStyle(
                                fontFamily: 'Inter',
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                color: _ink,
                              ),
                            ),
                            SizedBox(height: 2),
                            Text(
                              'Refine sua busca por preferências',
                              style: TextStyle(
                                fontFamily: 'Inter',
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: _muted,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: () => Navigator.of(context).pop(),
                          borderRadius: BorderRadius.circular(12),
                          child: Ink(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(12),
                              color: Colors.white,
                              border: Border.all(
                                color: const Color(0xFFE8DFF8),
                              ),
                            ),
                            child: const Icon(
                              Icons.close_rounded,
                              size: 18,
                              color: _ink,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                    child: Column(
                      children: [
                        _FilterSection(
                          child: TypePanel(
                            text: 'Tipo do espaço',
                            onTypePressed: toggleType,
                            selectedTypes: draft.selectedTypes,
                          ),
                        ),
                        const SizedBox(height: 12),
                        _FilterSection(
                          child: ServicesPanel(
                            text: 'Serviços oferecidos',
                            onServicePressed: toggleService,
                            selectedServices: draft.selectedServices,
                          ),
                        ),
                        const SizedBox(height: 12),
                        _FilterSection(
                          child: WeekDaysPanel(
                            text: 'Dias disponíveis',
                            onDayPressed: toggleDay,
                            availableDays: draft.availableDays,
                          ),
                        ),
                        const SizedBox(height: 12),
                        _FilterSection(
                          child: FeedbacksPanel(
                            selectedNotes: draft.selectedNotes,
                            text: 'Média das avaliações',
                            onNotePressed: selectNotes,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Container(
                  padding: EdgeInsets.fromLTRB(16, 12, 16, 12 + bottom),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    border: const Border(
                      top: BorderSide(color: Color(0xFFE8DFF8)),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: _accent.withOpacity(0.06),
                        blurRadius: 14,
                        offset: const Offset(0, -4),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            onTap: () {
                              draft = SearchFilters().cleared();
                              setModalState(() {});
                            },
                            borderRadius: BorderRadius.circular(14),
                            child: Ink(
                              height: 50,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(14),
                                color: Colors.white,
                                border: Border.all(
                                  color: const Color(0xFFE0D0FF),
                                ),
                              ),
                              child: const Center(
                                child: Text(
                                  'Limpar',
                                  style: TextStyle(
                                    fontFamily: 'Inter',
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: _accent,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        flex: 2,
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            onTap: () {
                              searchViewModel.applyFilters(draft);
                              Navigator.of(context).pop();
                              _pagingController.refresh();
                            },
                            borderRadius: BorderRadius.circular(14),
                            child: Ink(
                              height: 50,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(14),
                                gradient: const LinearGradient(
                                  colors: [
                                    Color(0xFF9747FF),
                                    Color(0xFF6100FF),
                                  ],
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: _accent.withOpacity(0.25),
                                    blurRadius: 12,
                                    offset: const Offset(0, 5),
                                  ),
                                ],
                              ),
                              child: const Center(
                                child: Text(
                                  'Aplicar filtros',
                                  style: TextStyle(
                                    fontFamily: 'Inter',
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        });
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final hasQuery = _controller.text.trim().isNotEmpty;
    final hasFilters = searchViewModel.hasActiveFilters;
    final showResults = hasQuery || hasFilters;

    return WillPopScope(
      onWillPop: () async => false,
      child: Scaffold(
        resizeToAvoidBottomInset: true,
        backgroundColor: _bg,
        body: Stack(
          children: [
            Positioned(
              top: -80,
              right: -60,
              child: IgnorePointer(
                child: Container(
                  width: 220,
                  height: 220,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        const Color(0xFF9747FF).withOpacity(0.14),
                        const Color(0xFF9747FF).withOpacity(0.0),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            SafeArea(
              child: Column(
                children: [
                  _buildHeader(hasFilters),
                  Expanded(
                    child: showResults ? _buildResults() : _buildIdleState(),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _resultsLabel(int count, String query, bool hasFilters) {
    final n = count == 1 ? '1 resultado' : '$count resultados';
    if (query.isNotEmpty) {
      return hasFilters ? '$n para "$query" com filtros' : '$n para "$query"';
    }
    return hasFilters ? '$n com filtros' : n;
  }

  Widget _buildResults() {
    final query = _controller.text.trim();
    final hasFilters = searchViewModel.hasActiveFilters;
    final resultCount = searchViewModel.filterResults(query).length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
          child: Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: const Color(0xFFF7F1FF),
                  borderRadius: BorderRadius.circular(11),
                  border: Border.all(color: const Color(0xFFE0D0FF)),
                ),
                child: Icon(
                  hasFilters ? Icons.tune_rounded : Icons.auto_awesome_rounded,
                  size: 16,
                  color: _accent,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  _resultsLabel(resultCount, query, hasFilters),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: _ink,
                  ),
                ),
              ),
              if (hasFilters)
                TextButton(
                  onPressed: _clearAppliedFilters,
                  style: TextButton.styleFrom(
                    foregroundColor: _accent,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: const Text(
                    'Limpar filtros',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                    ),
                  ),
                ),
            ],
          ),
        ),
        Expanded(
          child: PagedListView<int, SpaceModel>(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(12, 4, 12, 24),
            pagingController: _pagingController,
            builderDelegate: PagedChildBuilderDelegate<SpaceModel>(
              itemBuilder: (context, item, index) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: NewSpaceCard(
                    hasHeart: true,
                    space: item,
                    isReview: false,
                  ),
                );
              },
              firstPageProgressIndicatorBuilder: (_) =>
                  const Center(child: CustomLoadingIndicator()),
              newPageProgressIndicatorBuilder: (_) => const Center(
                child: Padding(
                  padding: EdgeInsets.only(bottom: 20, top: 8),
                  child: CustomLoadingIndicator(),
                ),
              ),
              noItemsFoundIndicatorBuilder: (_) => _buildEmptyResults(),
              firstPageErrorIndicatorBuilder: (_) => _buildEmptyResults(),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildHeader(bool hasFilters) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: _goHome,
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
                      'Buscar',
                      style: TextStyle(
                        fontFamily: 'RedHatDisplay',
                        fontWeight: FontWeight.w900,
                        fontSize: 24,
                        letterSpacing: -0.5,
                        color: _ink,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Encontre o espaço ideal',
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
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(child: _buildSearchBox()),
              const SizedBox(width: 10),
              _buildFilterButton(hasFilters),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFilterButton(bool hasFilters) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: _showFilterModal,
        borderRadius: BorderRadius.circular(16),
        child: Ink(
          width: 54,
          height: 54,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF9747FF), Color(0xFF6100FF)],
            ),
            boxShadow: [
              BoxShadow(
                color: _accent.withOpacity(0.28),
                blurRadius: 12,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Image.asset(
                'lib/assets/images/icon_filtro.png',
                width: 20,
                height: 20,
              ),
              if (hasFilters)
                Positioned(
                  top: 10,
                  right: 10,
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: const Color(0xFF6100FF),
                        width: 1,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSearchBox() {
    final hasText = _controller.text.isNotEmpty;
    final focused = _focusNode.hasFocus;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      height: 54,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: focused ? const Color(0xFFC9A8FF) : const Color(0xFFE8DFF8),
          width: focused ? 1.5 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: _accent.withOpacity(focused ? 0.14 : 0.07),
            blurRadius: focused ? 18 : 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: const Color(0xFFF7F1FF),
              borderRadius: BorderRadius.circular(11),
            ),
            child: const Icon(
              Icons.search_rounded,
              color: _accent,
              size: 18,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              controller: _controller,
              focusNode: _focusNode,
              autofocus: true,
              textInputAction: TextInputAction.search,
              style: const TextStyle(
                fontFamily: 'Inter',
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: _ink,
              ),
              cursorColor: _accent,
              decoration: const InputDecoration(
                hintText: 'Digite o nome do espaço...',
                hintStyle: TextStyle(
                  fontFamily: 'Inter',
                  fontWeight: FontWeight.w500,
                  fontSize: 14,
                  color: _muted,
                ),
                border: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ),
          if (hasText)
            InkWell(
              onTap: _clearSearch,
              borderRadius: BorderRadius.circular(99),
              child: Container(
                width: 30,
                height: 30,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: const Color(0xFFF3EBFF),
                  borderRadius: BorderRadius.circular(99),
                ),
                child: const Icon(
                  Icons.close_rounded,
                  size: 16,
                  color: _accent,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildIdleState() {
    return Center(
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            FadeIn(
              duration: const Duration(milliseconds: 450),
              child: Lottie.asset(
                'lib/assets/animations/searchAnimation.json',
                width: 180,
                height: 180,
                repeat: true,
              ),
            ),
            const SizedBox(height: 4),
            FadeInUp(
              from: 10,
              duration: const Duration(milliseconds: 380),
              child: const Text(
                'Busque pelo nome',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'RedHatDisplay',
                  fontWeight: FontWeight.w800,
                  fontSize: 22,
                  letterSpacing: -0.3,
                  color: _ink,
                ),
              ),
            ),
            const SizedBox(height: 8),
            FadeInUp(
              from: 10,
              delay: const Duration(milliseconds: 60),
              duration: const Duration(milliseconds: 380),
              child: const Text(
                'Digite o nome do espaço ou use o filtro ao lado para refinar por tipo, serviços, dias e avaliações.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontWeight: FontWeight.w500,
                  fontSize: 14,
                  height: 1.45,
                  color: _muted,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyResults() {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 40),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(22, 28, 22, 24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: const Color(0xFFE8DFF8)),
            boxShadow: [
              BoxShadow(
                color: _accent.withOpacity(0.06),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Lottie.asset(
                'lib/assets/animations/not_found.json',
                width: 160,
                height: 160,
                repeat: true,
              ),
              const SizedBox(height: 8),
              const Text(
                'Nenhum espaço encontrado',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'RedHatDisplay',
                  fontWeight: FontWeight.w800,
                  fontSize: 18,
                  color: _ink,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Ajuste o nome ou os filtros para encontrar outros espaços.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontWeight: FontWeight.w500,
                  fontSize: 14,
                  height: 1.45,
                  color: _muted,
                ),
              ),
              const SizedBox(height: 20),
              Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () {
                    searchViewModel.clearFilters();
                    _clearSearch();
                  },
                  borderRadius: BorderRadius.circular(14),
                  child: Ink(
                    height: 48,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      gradient: const LinearGradient(
                        colors: [Color(0xFF9747FF), Color(0xFF6100FF)],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: _accent.withOpacity(0.25),
                          blurRadius: 12,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: const Center(
                      child: Text(
                        'Limpar busca e filtros',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FilterSection extends StatelessWidget {
  final Widget child;

  const _FilterSection({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE8DFF8)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF6100FF).withOpacity(0.05),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }
}
