import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'core/constants/app_theme.dart';
import 'core/network/api_client.dart';
import 'core/network/network_info.dart';
import 'core/network/spotify_api_service.dart';
import 'core/router/app_router.dart';
import 'features/auth/data/datasources/spotify_auth_remote_datasource.dart';
import 'features/auth/data/repositories/auth_repository_impl.dart';
import 'features/auth/domain/usecases/check_auth_status.dart';
import 'features/auth/domain/usecases/get_current_user.dart';
import 'features/auth/domain/usecases/login_with_spotify.dart';
import 'features/auth/domain/usecases/logout.dart';
import 'features/auth/presentation/bloc/auth_bloc.dart';
import 'features/home/data/datasources/home_remote_datasource.dart';
import 'features/home/data/repositories/home_repository_impl.dart';
import 'features/home/presentation/bloc/home_bloc.dart';
import 'features/player/presentation/bloc/player_bloc.dart';
import 'features/search/data/datasources/search_remote_datasource.dart';
import 'features/search/data/repositories/search_repository_impl.dart';
import 'features/search/presentation/bloc/search_bloc.dart';
import 'features/library/data/datasources/library_remote_datasource.dart';
import 'features/library/data/repositories/library_repository_impl.dart';
import 'features/library/presentation/bloc/library_bloc.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Load environment variables
  await dotenv.load(fileName: '.env');

  // Set preferred orientations
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Set system UI overlay style
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: Colors.transparent,
    ),
  );

  runApp(const SonnetApp());
}

/// The root widget of the Sonnet app.
class SonnetApp extends StatefulWidget {
  const SonnetApp({super.key});

  @override
  State<SonnetApp> createState() => _SonnetAppState();
}

class _SonnetAppState extends State<SonnetApp> {
  late final Dio _dio;
  late final FlutterSecureStorage _secureStorage;
  late final ApiClient _apiClient;
  late final SpotifyApiService _spotifyApiService;
  late final NetworkInfoImpl _networkInfo;
  late final SpotifyAuthRemoteDataSource _authDataSource;
  late final AuthRepositoryImpl _authRepository;
  late final AuthBloc _authBloc;
  late final HomeRemoteDataSourceImpl _homeDataSource;
  late final HomeRepositoryImpl _homeRepository;
  late final HomeBloc _homeBloc;
  late final PlayerBloc _playerBloc;
  late final SearchRemoteDataSourceImpl _searchDataSource;
  late final SearchRepositoryImpl _searchRepository;
  late final SearchBloc _searchBloc;
  late final LibraryRemoteDataSourceImpl _libraryDataSource;
  late final LibraryRepositoryImpl _libraryRepository;
  late final LibraryBloc _libraryBloc;

  @override
  void initState() {
    super.initState();
    _initializeDependencies();
  }

  void _initializeDependencies() {
    // Initialize Dio
    _dio = Dio(
      BaseOptions(
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
        sendTimeout: const Duration(seconds: 30),
      ),
    );

    // Initialize secure storage
    _secureStorage = const FlutterSecureStorage(
      aOptions: AndroidOptions(),
      iOptions: IOSOptions(accessibility: KeychainAccessibility.first_unlock),
    );

    // Initialize network info
    _networkInfo = NetworkInfoImpl();

    // Initialize API client
    _apiClient = ApiClient(
      dio: _dio,
      secureStorage: _secureStorage,
    );

    // Initialize Spotify API service
    _spotifyApiService = SpotifyApiService(apiClient: _apiClient);

    // Initialize auth data source
    _authDataSource = SpotifyAuthRemoteDataSourceImpl(
      dio: _dio,
      secureStorage: _secureStorage,
    );

    // Initialize auth repository
    _authRepository = AuthRepositoryImpl(
      remoteDataSource: _authDataSource,
      networkInfo: _networkInfo,
    );

    // Initialize auth bloc
    _authBloc = AuthBloc(
      loginWithSpotify: LoginWithSpotify(_authRepository),
      logout: Logout(_authRepository),
      getCurrentUser: GetCurrentUser(_authRepository),
      checkAuthStatus: CheckAuthStatus(_authRepository),
    );

    // Initialize home data source
    _homeDataSource = HomeRemoteDataSourceImpl(
      apiService: _spotifyApiService,
    );

    // Initialize home repository
    _homeRepository = HomeRepositoryImpl(
      remoteDataSource: _homeDataSource,
      networkInfo: _networkInfo,
    );

    // Initialize home bloc
    _homeBloc = HomeBloc(homeRepository: _homeRepository);

    // Initialize player bloc
    _playerBloc = PlayerBloc(apiService: _spotifyApiService);

    // Initialize search data source
    _searchDataSource = SearchRemoteDataSourceImpl(
      apiService: _spotifyApiService,
    );

    // Initialize search repository
    _searchRepository = SearchRepositoryImpl(
      remoteDataSource: _searchDataSource,
      networkInfo: _networkInfo,
    );

    // Initialize search bloc
    _searchBloc = SearchBloc(searchRepository: _searchRepository);

    // Initialize library data source
    _libraryDataSource = LibraryRemoteDataSourceImpl(
      apiService: _spotifyApiService,
    );

    // Initialize library repository
    _libraryRepository = LibraryRepositoryImpl(
      remoteDataSource: _libraryDataSource,
      networkInfo: _networkInfo,
    );

    // Initialize library bloc
    _libraryBloc = LibraryBloc(libraryRepository: _libraryRepository);
  }

  @override
  void dispose() {
    _libraryBloc.close();
    _searchBloc.close();
    _playerBloc.close();
    _homeBloc.close();
    _authBloc.close();
    _dio.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepositoryProvider<SpotifyApiService>.value(
      value: _spotifyApiService,
      child: MultiBlocProvider(
        providers: [
          BlocProvider<AuthBloc>.value(value: _authBloc),
          BlocProvider<HomeBloc>.value(value: _homeBloc),
          BlocProvider<PlayerBloc>.value(value: _playerBloc),
          BlocProvider<SearchBloc>.value(value: _searchBloc),
          BlocProvider<LibraryBloc>.value(value: _libraryBloc),
        ],
        child: MaterialApp.router(
          title: 'Sonnet',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: ThemeMode.dark, // Default to dark theme
          routerConfig: AppRouter.router,
        ),
      ),
    );
  }
}
