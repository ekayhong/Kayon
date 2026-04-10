import 'package:flutter_riverpod/flutter_riverpod.dart';

class PaginationState {
  final int currentPage;
  final int totalPages;
  final int pageSize;

  PaginationState({
    this.currentPage = 1,
    this.totalPages = 1,
    this.pageSize = 12,
  });

  PaginationState copyWith({
    int? currentPage,
    int? totalPages,
    int? pageSize,
  }) {
    return PaginationState(
      currentPage: currentPage ?? this.currentPage,
      totalPages: totalPages ?? this.totalPages,
      pageSize: pageSize ?? this.pageSize,
    );
  }
}

final salePaginationProvider = NotifierProvider<SalePaginationNotifier, PaginationState>(
  SalePaginationNotifier.new,
);

final rentalPaginationProvider = NotifierProvider<RentalPaginationNotifier, PaginationState>(
  RentalPaginationNotifier.new,
);

final allPaginationProvider = NotifierProvider<AllPaginationNotifier, PaginationState>(
  AllPaginationNotifier.new,
);

class SalePaginationNotifier extends Notifier<PaginationState> {
  @override
  PaginationState build() => PaginationState();

  void setPage(int page) {
    state = state.copyWith(currentPage: page);
  }

  void setTotalPages(int total) {
    state = state.copyWith(totalPages: total);
  }

  void firstPage() {
    state = state.copyWith(currentPage: 1);
  }

  void lastPage() {
    state = state.copyWith(currentPage: state.totalPages);
  }

  void nextPage() {
    if (state.currentPage < state.totalPages) {
      state = state.copyWith(currentPage: state.currentPage + 1);
    }
  }

  void previousPage() {
    if (state.currentPage > 1) {
      state = state.copyWith(currentPage: state.currentPage - 1);
    }
  }
}

class RentalPaginationNotifier extends Notifier<PaginationState> {
  @override
  PaginationState build() => PaginationState();

  void setPage(int page) {
    state = state.copyWith(currentPage: page);
  }

  void setTotalPages(int total) {
    state = state.copyWith(totalPages: total);
  }

  void firstPage() {
    state = state.copyWith(currentPage: 1);
  }

  void lastPage() {
    state = state.copyWith(currentPage: state.totalPages);
  }

  void nextPage() {
    if (state.currentPage < state.totalPages) {
      state = state.copyWith(currentPage: state.currentPage + 1);
    }
  }

  void previousPage() {
    if (state.currentPage > 1) {
      state = state.copyWith(currentPage: state.currentPage - 1);
    }
  }
}

class AllPaginationNotifier extends Notifier<PaginationState> {
  @override
  PaginationState build() => PaginationState();

  void setPage(int page) {
    state = state.copyWith(currentPage: page);
  }

  void setTotalPages(int total) {
    state = state.copyWith(totalPages: total);
  }

  void setPageSize(int size) {
    state = state.copyWith(pageSize: size, currentPage: 1);
  }

  void firstPage() {
    state = state.copyWith(currentPage: 1);
  }

  void lastPage() {
    state = state.copyWith(currentPage: state.totalPages);
  }

  void nextPage() {
    if (state.currentPage < state.totalPages) {
      state = state.copyWith(currentPage: state.currentPage + 1);
    }
  }

  void previousPage() {
    if (state.currentPage > 1) {
      state = state.copyWith(currentPage: state.currentPage - 1);
    }
  }
}
