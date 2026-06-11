// Senda — Intención de búsqueda enviada desde el Home hacia la pestaña Buscar.
import 'package:flutter_riverpod/flutter_riverpod.dart';

class SearchRequest {
  final String? category; // categoría a preseleccionar
  final bool focus; // pedir foco en el campo
  final int nonce; // cambia en cada pedido para disparar el listener
  const SearchRequest({this.category, this.focus = false, this.nonce = 0});
}

class SearchRequestController extends Notifier<SearchRequest> {
  @override
  SearchRequest build() => const SearchRequest();

  void open({String? category, bool focus = false}) {
    state = SearchRequest(
      category: category,
      focus: focus,
      nonce: state.nonce + 1,
    );
  }
}

final searchRequestProvider =
    NotifierProvider<SearchRequestController, SearchRequest>(
        SearchRequestController.new);
