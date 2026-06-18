import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:peibo_flutter_technical_test/feature/pokemon/data/providers.dart';
import 'package:peibo_flutter_technical_test/feature/pokemon/presentation/pokemon_detail/pokemon_detail_state.dart';

final pokemonDetailProvider = NotifierProvider.autoDispose
    .family<PokemonDetailNotifier, PokemonDetailState, int>(
      PokemonDetailNotifier.new,
    );

class PokemonDetailNotifier extends Notifier<PokemonDetailState> {
  PokemonDetailNotifier(this._id);

  final int _id;

  @override
  PokemonDetailState build() {
    Future.microtask(() => getPokemonDetail(_id));
    return const PokemonDetailState.initial();
  }

  Future<void> getPokemonDetail(int id) async {
    state = const PokemonDetailState.loading();
    final pokemonRepository = ref.read(repositoryProvider);
    final pokemon = await pokemonRepository.getPokemon(id: id);

    if (pokemon.asFailureOrNull() case final failure?) {
      state = PokemonDetailState.error(failure.message);
      return;
    }

    if (pokemon.asSuccessOrNull() case final result?) {
      state = PokemonDetailState.loaded(result.data);
      return;
    }

    state = const PokemonDetailState.error('Failed to load Pokémon details');
  }
}
