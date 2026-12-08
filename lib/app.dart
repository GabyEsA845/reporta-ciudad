import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'ui/viewmodels/auth_viewmodel.dart';

class ReportaCiudadApp extends StatefulWidget {
  const ReportaCiudadApp({super.key});

  @override
  State<ReportaCiudadApp> createState() => _ReportaCiudadAppState();
}

class _ReportaCiudadAppState extends State<ReportaCiudadApp> {
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    _router = createAppRouter(context.read<AuthViewModel>());
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Reporta Ciudad',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      routerConfig: _router,
    );
  }
}
