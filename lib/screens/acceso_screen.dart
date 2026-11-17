import 'package:flutter/material.dart';

import '../app_state.dart';
import '../navigation/routes.dart';
import '../theme/tokens.dart';
import '../widgets/cc_widgets.dart';

/// P1 · Acceso a la mesa con código de 4 cifras (RF01). Sin cámara obligatoria.
class AccesoScreen extends StatefulWidget {
  const AccesoScreen({super.key});

  @override
  State<AccesoScreen> createState() => _AccesoScreenState();
}

class _AccesoScreenState extends State<AccesoScreen> {
  final _codigo = TextEditingController();
  final _foco = FocusNode();
  String? _error;
  bool _confirmar = false;

  @override
  void dispose() {
    _codigo.dispose();
    _foco.dispose();
    super.dispose();
  }

  void _continuar() {
    final v = _codigo.text.trim();
    setState(() {
      if (!RegExp(r'^\d{4}$').hasMatch(v)) {
        _error = 'El código debe tener 4 cifras. Lo encontrarás en la tarjeta de la mesa, junto al QR.';
      } else if (v != '4821') {
        _error = 'No hay ninguna mesa con el código $v. Revisa las cifras de la tarjeta o pide ayuda al personal.';
      } else {
        _error = null;
        _confirmar = true;
      }
    });
    // El texto escrito se conserva y el foco vuelve al campo para corregirlo.
    if (_error != null) _foco.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    if (_confirmar) {
      return CcPantalla(
        titulo: '¿Es tu mesa?',
        cuerpo: [
          const MensajeEstado(tipo: TipoMensaje.info, titulo: 'Mesa 12 · Terraza', detalle: 'Restaurante de demostración CartaClara'),
          const Text('Comprueba que el número coincide con el de la tarjeta de tu mesa.'),
          const SizedBox(height: CcSpace.e4),
          FilledButton(
            onPressed: () {
              MesaScope.of(context).abrirMesa('12');
              Navigator.of(context).pushReplacementNamed(Rutas.carta);
            },
            child: const Text('Sí, ver la carta'),
          ),
          const SizedBox(height: CcSpace.e3),
          OutlinedButton(
            onPressed: () => setState(() { _confirmar = false; _codigo.clear(); }),
            child: const Text('No, escribir otro código'),
          ),
        ],
      );
    }
    return CcPantalla(
      titulo: 'Abrir la carta de tu mesa',
      cuerpo: [
        const Text('Escribe el código de 4 cifras que aparece en la tarjeta de tu mesa, junto al QR.'),
        const SizedBox(height: CcSpace.e4),
        TextField(
          controller: _codigo,
          focusNode: _foco,
          keyboardType: TextInputType.number,
          maxLength: 4,
          style: const TextStyle(fontSize: 24, letterSpacing: 6),
          onSubmitted: (_) => _continuar(),
          decoration: InputDecoration(
            labelText: 'Código de mesa',
            helperText: '4 cifras, por ejemplo 4821.',
            // Sin límite de una línea: al 200 % la ayuda salía cortada con «…».
            helperMaxLines: 3,
            errorMaxLines: 5,
            counterText: '',
            errorText: _error == null ? null : 'Error: $_error',
            prefixIcon: _error == null ? null : const Icon(Icons.error, color: CcColors.error),
          ),
        ),
        const SizedBox(height: CcSpace.e4),
        FilledButton(onPressed: _continuar, child: const Text('Continuar')),
        const SizedBox(height: CcSpace.e4),
        Text('También puedes abrir la carta escaneando el QR con la cámara. No es obligatorio.',
            style: Theme.of(context).textTheme.bodySmall),
        const SizedBox(height: CcSpace.e2),
        Text('Sin cuenta ni registro. Los datos se guardan solo en este móvil.',
            style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}
