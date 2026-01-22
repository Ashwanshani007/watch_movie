import 'package:get_it/get_it.dart';
import '../network/network_client.dart';
import '../../services/movie_service.dart';
import '../../services/interfaces/i_movie_service.dart';

final GetIt locator = GetIt.instance;

Future<void> setupServiceLocator() async {
  locator.registerLazySingleton<INetworkClient>(
    () => NetworkClient(),
  );

  locator.registerLazySingleton<IMovieService>(
    () => MovieService(locator<INetworkClient>()),
  );
}
