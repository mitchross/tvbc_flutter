import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tvbc_repository/tvbc_repository.dart';

import '../cubit/showdetails_cubit.dart';
import 'details_view2.dart';

class DetailsPage extends StatelessWidget {
  const DetailsPage({super.key, required this.id, required this.searchType});

  final String id;
  final SearchType searchType;

  static Route<void> route({required String id, required SearchType type}) {
    return MaterialPageRoute(
      builder: (_) => DetailsPage(id: id, searchType: type),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => ShowdetailsCubit(
        context.read<TvbcRepository>(),
        id: id,
        searchType: searchType,
      )..load(),
      child: const DetailsView2(),
    );
  }
}
