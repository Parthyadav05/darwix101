import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'app.dart';
import 'core/network/network_info.dart';
import 'features/chat/data/datasources/chat_local_datasource.dart';
import 'features/chat/data/datasources/nvidia_remote_datasource.dart';
import 'features/chat/data/repositories/chat_repository_impl.dart';
import 'features/chat/presentation/bloc/chat_bloc.dart';
import 'features/chat/presentation/bloc/chat_event.dart';
import 'features/theme/presentation/bloc/theme_bloc.dart';
import 'features/theme/presentation/bloc/theme_event.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: '.env');
  await Hive.initFlutter();

  final apiKey = dotenv.env['NVIDIA_API_KEY'] ?? '';

  final networkInfo = NetworkInfoImpl(connectivity: Connectivity());
  final remoteDatasource = NvidiaRemoteDatasource(apiKey: apiKey);
  final localDatasource = ChatLocalDatasource();

  final chatRepository = ChatRepositoryImpl(
    remoteDatasource: remoteDatasource,
    localDatasource: localDatasource,
    networkInfo: networkInfo,
  );

  runApp(
    MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => ThemeBloc()..add(const LoadThemeEvent()),
        ),
        BlocProvider(
          create: (_) => ChatBloc(repository: chatRepository)
            ..add(const LoadChatHistory()),
        ),
      ],
      child: const App(),
    ),
  );
}
