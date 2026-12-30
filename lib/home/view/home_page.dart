import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tvbc_repository/tvbc_repository.dart';

import '../cubit/search_cubit.dart';
import 'home_view.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: BlocProvider(
            create: (_) {
              final cubit = SearchCubit(context.read<TvbcRepository>());
              const channel =
                  MethodChannel('com.example.tvbc_flutter/search_intent');
              channel.invokeMethod<String>('getInitialQuery').then((query) {
                if (query != null && query.isNotEmpty) cubit.search(query);
              });
              return cubit;
            },
            child: const HomeView(),
          ),
        ),
      ),
    );
  }
}
