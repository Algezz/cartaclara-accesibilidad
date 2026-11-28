import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'app_state.dart';
import 'navigation/routes.dart';
import 'theme/theme.dart';

class CartaClaraApp extends StatelessWidget {
  CartaClaraApp({super.key, MesaState? estado, this.rutaInicial = Rutas.acceso})
      : estado = estado ?? MesaState();

  final MesaState estado;
  final String rutaInicial;

  @override
  Widget build(BuildContext context) {
    return MesaScope(
      state: estado,
      child: MaterialApp(
        title: 'CartaClara',
        debugShowCheckedModeBanner: false,
        theme: buildCartaClaraTheme(),
        locale: const Locale('es', 'ES'),
        supportedLocales: const [Locale('es', 'ES')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        initialRoute: rutaInicial,
        onGenerateRoute: generarRuta,
        // Los iconos crecen con el texto del sistema (con un máximo).
        builder: (context, child) => Theme(
          data: buildCartaClaraTheme(escalaIconos: escalaIconos(MediaQuery.textScalerOf(context))),
          child: child!,
        ),
        // No se fija textScaler: se respeta el tamaño de texto del sistema.
      ),
    );
  }
}
