import 'dart:async';

import 'package:festou/src/core/ui/helpers/messages.dart';
import 'package:festou/src/features/bottomNavBar/search/search_page.dart';
import 'package:festou/src/features/register/space/widgets/services_panel.dart';
import 'package:festou/src/features/register/space/widgets/type_panel.dart';
import 'package:festou/src/features/register/space/widgets/weekdays_panel.dart';
import 'package:festou/src/features/show%20spaces/filter/widgets/feedbacks_panel.dart';
import 'package:flutter/material.dart';
import 'package:festou/src/features/bottomNavBar/my%20favorite%20spaces%20mvvm/my_favorite_spaces_vm.dart';
import 'package:festou/src/features/loading_indicator.dart';
import 'package:festou/src/features/space%20card/widgets/new_space_card.dart';
import 'package:festou/src/features/space%20card/widgets/notificacoes_page.dart';
import 'package:festou/src/models/space_model.dart';
import 'package:lottie/lottie.dart';

class MyFavoriteSpacePage extends StatefulWidget {
  const MyFavoriteSpacePage({super.key});

  @override
  State<MyFavoriteSpacePage> createState() => _MyFavoriteSpacePageState();
}

class _MyFavoriteSpacePageState extends State<MyFavoriteSpacePage> {
  static const _bg = Color(0xFFFAF7FC);
  static const _ink = Color(0xFF1C1426);
  static const _muted = Color(0xFF8A8096);
  static const _accent = Color(0xFF7C3AED);

  final MyFavoriteSpacesVm viewModel = MyFavoriteSpacesVm();
  final _searchController = TextEditingController();
  final _searchFocus = FocusNode();
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    viewModel.addListener(_onViewModelChanged);
    viewModel.init();
    _searchController.addListener(_onSearchChanged);
    _searchFocus.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    _searchFocus.dispose();
    viewModel.removeListener(_onViewModelChanged);
    viewModel.dispose();
    super.dispose();
  }

  void _onViewModelChanged() {
    if (mounted) setState(() {});
  }

  void _onSearchChanged() {
    setState(() {});
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      viewModel.setSearchQuery(_searchController.text);
    });
  }

  void _clearSearch() {
    _debounce?.cancel();
    _searchController.clear();
    viewModel.setSearchQuery('');
    setState(() {});
  }

  Future<void> _showFilterModal() async {
    var draft = viewModel.filters.copyWith(
      selectedTypes: [...viewModel.filters.selectedTypes],
      selectedServices: [...viewModel.filters.selectedServices],
      availableDays: [...viewModel.filters.availableDays],
      selectedNotes: [...viewModel.filters.selectedNotes],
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
                              'Filtrar favoritos',
                              style: TextStyle(
                                fontFamily: 'Inter',
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                color: _ink,
                              ),
                            ),
                            SizedBox(height: 2),
                            Text(
                              'Refine seus espaços salvos',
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
                              draft = const FavoriteFilters().cleared();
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
                              viewModel.applyFilters(draft);
                              Navigator.of(context).pop();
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

  void _onFavoriteChanged(String spaceId, bool isFavorited) {
    if (!isFavorited) {
      viewModel.removeLocalFavorite(spaceId);
      Messages.showSuccess('Removido dos favoritos', context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final visible = viewModel.visibleSpaces;
    final hasFilters = viewModel.filters.hasActiveFilters;
    final hasQuery = _searchController.text.trim().isNotEmpty;

    return WillPopScope(
      onWillPop: () async => false,
      child: Scaffold(
        backgroundColor: _bg,
        body: Container(
          decoration: const BoxDecoration(
            color: _bg,
            image: DecorationImage(
              image: AssetImage('lib/assets/images/background_favoritos.png'),
              fit: BoxFit.cover,
              opacity: 0.22,
            ),
          ),
          child: SafeArea(
            child: Column(
              children: [
                _buildHeader(),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                  child: Row(
                    children: [
                      Expanded(child: _buildSearchBox()),
                      const SizedBox(width: 10),
                      _buildFilterButton(hasFilters),
                    ],
                  ),
                ),
                if (!viewModel.isLoading && viewModel.count > 0) ...[
                  _buildSortRow(),
                  if (hasFilters || hasQuery)
                    _buildResultsInfoBar(hasFilters, visible.length),
                ],
                Expanded(
                  child: viewModel.isLoading
                      ? const Center(child: CustomLoadingIndicator())
                      : viewModel.count == 0
                          ? _buildEmptyState()
                          : visible.isEmpty
                              ? _buildNoMatchState()
                              : _buildFavoritesList(visible),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    final count = viewModel.count;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Favoritos',
                  style: TextStyle(
                    fontFamily: 'RedHatDisplay',
                    fontWeight: FontWeight.w900,
                    fontSize: 26,
                    letterSpacing: -0.5,
                    color: _ink,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  count == 0
                      ? 'Seus espaços salvos aparecem aqui'
                      : count == 1
                          ? '1 espaço salvo'
                          : '$count espaços salvos',
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontWeight: FontWeight.w500,
                    fontSize: 13,
                    color: _muted,
                  ),
                ),
              ],
            ),
          ),
          Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const NotificacoesPage(locador: false),
                  ),
                );
              },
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
                  Icons.notifications_rounded,
                  color: _accent,
                  size: 22,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBox() {
    final hasText = _searchController.text.isNotEmpty;
    final focused = _searchFocus.hasFocus;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      height: 52,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: focused ? const Color(0xFFC9A8FF) : const Color(0xFFE8DFF8),
          width: focused ? 1.5 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: _accent.withOpacity(focused ? 0.12 : 0.06),
            blurRadius: focused ? 16 : 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        children: [
          const Icon(Icons.search_rounded, color: _accent, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              controller: _searchController,
              focusNode: _searchFocus,
              style: const TextStyle(
                fontFamily: 'Inter',
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: _ink,
              ),
              cursorColor: _accent,
              decoration: const InputDecoration(
                hintText: 'Buscar nos favoritos...',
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
                width: 28,
                height: 28,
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

  Widget _buildFilterButton(bool hasFilters) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: _showFilterModal,
        borderRadius: BorderRadius.circular(16),
        child: Ink(
          width: 52,
          height: 52,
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

  Widget _buildSortRow() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 6),
      child: Row(
        children: [
          const Text(
            'Ordenar',
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: _muted,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _sortChip('Nome', FavoriteSort.nameAsc),
                  const SizedBox(width: 8),
                  _sortChip('Avaliação', FavoriteSort.ratingDesc),
                  const SizedBox(width: 8),
                  _sortChip('Preço', FavoriteSort.priceAsc),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sortChip(String label, FavoriteSort value) {
    final selected = viewModel.sort == value;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => viewModel.setSort(value),
        borderRadius: BorderRadius.circular(99),
        child: Ink(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(
            color: selected ? const Color(0xFFF7F1FF) : Colors.white,
            borderRadius: BorderRadius.circular(99),
            border: Border.all(
              color: selected
                  ? const Color(0xFFE0D0FF)
                  : const Color(0xFFE8DFF8),
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: selected ? _accent : _muted,
            ),
          ),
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

  Widget _buildResultsInfoBar(bool hasFilters, int resultCount) {
    final query = _searchController.text.trim();

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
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
              onPressed: () {
                viewModel.clearFilters();
                setState(() {});
              },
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
    );
  }

  Widget _buildFavoritesList(List<SpaceModel> visible) {
    return RefreshIndicator(
      color: _accent,
      onRefresh: () async {
        await viewModel.init();
      },
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        padding: const EdgeInsets.fromLTRB(12, 4, 12, 100),
        itemCount: visible.length,
        itemBuilder: (context, index) {
          final space = visible[index];
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: NewSpaceCard(
              hasHeart: true,
              space: space,
              isReview: false,
              onFavoriteChanged: (isFavorited) {
                _onFavoriteChanged(space.spaceId, isFavorited);
              },
            ),
          );
        },
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 100),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(22, 28, 22, 24),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.94),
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
                'lib/assets/animations/heart_break.json',
                width: 140,
                height: 140,
                repeat: false,
              ),
              const SizedBox(height: 8),
              const Text(
                'Nenhum favorito ainda',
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
                'Explore espaços e toque no coração para salvá-los aqui.',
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
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const SearchPage(),
                      ),
                    );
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
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.search_rounded, size: 18, color: Colors.white),
                        SizedBox(width: 8),
                        Text(
                          'Explorar espaços',
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                            color: Colors.white,
                          ),
                        ),
                      ],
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

  Widget _buildNoMatchState() {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 100),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(22, 28, 22, 24),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.94),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: const Color(0xFFE8DFF8)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.search_off_rounded, size: 48, color: _muted),
              const SizedBox(height: 14),
              const Text(
                'Nenhum favorito encontrado',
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
                'Ajuste a busca ou os filtros para ver outros espaços salvos.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontWeight: FontWeight.w500,
                  fontSize: 14,
                  height: 1.45,
                  color: _muted,
                ),
              ),
              const SizedBox(height: 18),
              Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () {
                    viewModel.clearFilters();
                    _clearSearch();
                  },
                  borderRadius: BorderRadius.circular(14),
                  child: Ink(
                    height: 46,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      gradient: const LinearGradient(
                        colors: [Color(0xFF9747FF), Color(0xFF6100FF)],
                      ),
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
