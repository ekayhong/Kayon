import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/pagination/pagination_models.dart';

/// Widget de liste avec pagination infinie automatique
/// Charge automatiquement les pages suivantes quand l'utilisateur approche la fin
class InfiniteScrollList<T> extends ConsumerStatefulWidget {
  /// Provider de l'état de pagination
  final NotifierProvider<PaginationNotifierInterface<T>, PaginatedState<T>>
  paginationProvider;

  /// Builder pour construire chaque item
  final Widget Function(BuildContext, T, int index) itemBuilder;

  /// Hauteur estimée de chaque item (pour estimation lors de scroll)
  final double? itemHeight;

  /// Espaceur horizontal (par défaut 0)
  final double padding;

  /// Widget affichage quand la liste est vide
  final Widget? emptyWidget;

  /// Widget pour le loading initial
  final Widget? loadingWidget;

  /// Widget pour l'erreur
  final Widget? Function(String error)? errorWidgetBuilder;

  /// Widget pour l'indicateur de chargement au bas de la liste
  final Widget? loadingIndicator;

  /// Déclenche le chargement à X% de la fin (0.8 = 80%)
  final double loadTriggerPercentage;

  /// Callback quand la page est chargée
  final VoidCallback? onPageLoaded;

  /// Callback quand une erreur survient
  final Function(String error)? onError;

  const InfiniteScrollList({
    super.key,
    required this.paginationProvider,
    required this.itemBuilder,
    this.itemHeight,
    this.padding = 0,
    this.emptyWidget,
    this.loadingWidget,
    this.errorWidgetBuilder,
    this.loadingIndicator,
    this.loadTriggerPercentage = 0.8,
    this.onPageLoaded,
    this.onError,
  });

  @override
  ConsumerState<InfiniteScrollList<T>> createState() =>
      _InfiniteScrollListState<T>();
}

class _InfiniteScrollListState<T> extends ConsumerState<InfiniteScrollList<T>> {
  late ScrollController _scrollController;
  bool _isLoadingTriggered = false;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  /// Détecte si l'utilisateur a scrollé jusqu'au point de déclenchement
  void _onScroll() {
    if (!_scrollController.hasClients) return;

    final scrollPos = _scrollController.position;
    final triggerPos = scrollPos.maxScrollExtent * widget.loadTriggerPercentage;

    // Charger la page suivante si on a atteint le point de déclenchement
    if (scrollPos.pixels >= triggerPos && !_isLoadingTriggered) {
      _isLoadingTriggered = true;
      _loadNextPage();
    }

    // Réinitialiser le drapeau si on remonte
    if (scrollPos.pixels < triggerPos) {
      _isLoadingTriggered = false;
    }
  }

  /// Charge la page suivante via le provider
  Future<void> _loadNextPage() async {
    final notifier = ref.read(widget.paginationProvider.notifier);
    try {
      await notifier.loadNextPage();
      widget.onPageLoaded?.call();
    } catch (e) {
      widget.onError?.call(e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(widget.paginationProvider);

    // Afficher le widget de chargement initial
    if (state.isLoading && state.items.isEmpty) {
      return widget.loadingWidget ??
          const Center(child: CircularProgressIndicator());
    }

    // Afficher le widget d'erreur
    if (state.error != null && state.items.isEmpty) {
      return widget.errorWidgetBuilder?.call(state.error!) ??
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, size: 48),
                const SizedBox(height: 16),
                Text('Erreur: ${state.error}'),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () =>
                      ref.read(widget.paginationProvider.notifier).reset(),
                  child: const Text('Réessayer'),
                ),
              ],
            ),
          );
    }

    // Afficher le widget vide
    if (state.items.isEmpty) {
      return widget.emptyWidget ?? const Center(child: Text('Aucune donnée'));
    }

    // Construire la liste
    return ListView.builder(
      controller: _scrollController,
      padding: EdgeInsets.symmetric(horizontal: widget.padding),
      itemExtent: widget.itemHeight,
      itemCount: state.items.length + (state.isLoading ? 1 : 0),
      itemBuilder: (context, index) {
        // Afficher l'indicateur de chargement au bas
        if (index == state.items.length) {
          return Padding(
            padding: const EdgeInsets.all(16),
            child:
                widget.loadingIndicator ??
                const Center(child: CircularProgressIndicator()),
          );
        }

        return widget.itemBuilder(context, state.items[index], index);
      },
    );
  }
}

/// Variante pour GridView avec pagination infinie
class InfiniteScrollGrid<T> extends ConsumerStatefulWidget {
  final NotifierProvider<PaginationNotifierInterface<T>, PaginatedState<T>>
  paginationProvider;

  final Widget Function(BuildContext, T, int index) itemBuilder;

  final int crossAxisCount;

  final double childAspectRatio;

  final double mainAxisSpacing;

  final double crossAxisSpacing;

  final double padding;

  final Widget? emptyWidget;

  final Widget? loadingWidget;

  final Widget? Function(String error)? errorWidgetBuilder;

  final Widget? loadingIndicator;

  final double loadTriggerPercentage;

  final VoidCallback? onPageLoaded;

  final Function(String error)? onError;

  const InfiniteScrollGrid({
    super.key,
    required this.paginationProvider,
    required this.itemBuilder,
    this.crossAxisCount = 2,
    this.childAspectRatio = 1,
    this.mainAxisSpacing = 8,
    this.crossAxisSpacing = 8,
    this.padding = 8,
    this.emptyWidget,
    this.loadingWidget,
    this.errorWidgetBuilder,
    this.loadingIndicator,
    this.loadTriggerPercentage = 0.8,
    this.onPageLoaded,
    this.onError,
  });

  @override
  ConsumerState<InfiniteScrollGrid<T>> createState() =>
      _InfiniteScrollGridState<T>();
}

class _InfiniteScrollGridState<T> extends ConsumerState<InfiniteScrollGrid<T>> {
  late ScrollController _scrollController;
  bool _isLoadingTriggered = false;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;

    final scrollPos = _scrollController.position;
    final triggerPos = scrollPos.maxScrollExtent * widget.loadTriggerPercentage;

    if (scrollPos.pixels >= triggerPos && !_isLoadingTriggered) {
      _isLoadingTriggered = true;
      _loadNextPage();
    }

    if (scrollPos.pixels < triggerPos) {
      _isLoadingTriggered = false;
    }
  }

  Future<void> _loadNextPage() async {
    final notifier = ref.read(widget.paginationProvider.notifier);
    try {
      await notifier.loadNextPage();
      widget.onPageLoaded?.call();
    } catch (e) {
      widget.onError?.call(e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(widget.paginationProvider);

    if (state.isLoading && state.items.isEmpty) {
      return widget.loadingWidget ??
          const Center(child: CircularProgressIndicator());
    }

    if (state.error != null && state.items.isEmpty) {
      return widget.errorWidgetBuilder?.call(state.error!) ??
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, size: 48),
                const SizedBox(height: 16),
                Text('Erreur: ${state.error}'),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () =>
                      ref.read(widget.paginationProvider.notifier).reset(),
                  child: const Text('Réessayer'),
                ),
              ],
            ),
          );
    }

    if (state.items.isEmpty) {
      return widget.emptyWidget ?? const Center(child: Text('Aucune donnée'));
    }

    return GridView.builder(
      controller: _scrollController,
      padding: EdgeInsets.all(widget.padding),
      gridDelegate: SliverGridDelegate(
        crossAxisCount: widget.crossAxisCount,
        childAspectRatio: widget.childAspectRatio,
        mainAxisSpacing: widget.mainAxisSpacing,
        crossAxisSpacing: widget.crossAxisSpacing,
      ),
      itemCount: state.items.length + (state.isLoading ? 1 : 0),
      itemBuilder: (context, index) {
        if (index == state.items.length) {
          return Center(
            child: widget.loadingIndicator ?? const CircularProgressIndicator(),
          );
        }

        return widget.itemBuilder(context, state.items[index], index);
      },
    );
  }
}

/// Classe pour configuration du GridDelegate
class SliverGridDelegate extends SliverGridDelegateWithFixedCrossAxisCount {
  SliverGridDelegate({
    required super.crossAxisCount,
    required super.childAspectRatio,
    required super.mainAxisSpacing,
    required super.crossAxisSpacing,
  });
}
