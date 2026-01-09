import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'core/constants/app_theme.dart';
import 'core/network/network_info.dart';
import 'core/router/app_router.dart';
import 'features/auth/data/datasources/spotify_auth_remote_datasource.dart';
import 'features/auth/data/repositories/auth_repository_impl.dart';
import 'features/auth/domain/usecases/check_auth_status.dart';
import 'features/auth/domain/usecases/get_current_user.dart';
import 'features/auth/domain/usecases/login_with_spotify.dart';
import 'features/auth/domain/usecases/logout.dart';
import 'features/auth/presentation/bloc/auth_bloc.dart';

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
  late final SpotifyAuthRemoteDataSource _authDataSource;
  late final AuthRepositoryImpl _authRepository;
  late final AuthBloc _authBloc;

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
    final networkInfo = NetworkInfoImpl();

    // Initialize auth data source
    _authDataSource = SpotifyAuthRemoteDataSourceImpl(
      dio: _dio,
      secureStorage: _secureStorage,
    );

    // Initialize auth repository
    _authRepository = AuthRepositoryImpl(
      remoteDataSource: _authDataSource,
      networkInfo: networkInfo,
    );

    // Initialize auth bloc
    _authBloc = AuthBloc(
      loginWithSpotify: LoginWithSpotify(_authRepository),
      logout: Logout(_authRepository),
      getCurrentUser: GetCurrentUser(_authRepository),
      checkAuthStatus: CheckAuthStatus(_authRepository),
    );
  }

  @override
  void dispose() {
    _authBloc.close();
    _dio.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthBloc>.value(value: _authBloc),
      ],
      child: MaterialApp.router(
        title: 'Sonnet',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: ThemeMode.dark, // Default to dark theme
        routerConfig: AppRouter.router,
      ),
    );
  }
}
