import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';

import '../app_state.dart';
import '../data/demo_data.dart';
import '../navigation/routes.dart';
import '../theme/tokens.dart';

/// Estructura común de pantalla (memoria v3, 17.2): «Volver» con destino,
/// contexto de mesa, título como encabezado y bloque inferior.
class CcPantalla extends StatelessWidget {
  const CcPantalla({
    super.key,
    required this.titulo,
    required this.cuerpo,
    this.volverA,
    this.inferior,
  });

  final String titulo;

  /// Texto del destino de «Volver» («Carta», «Seguir eligiendo»…). Nulo si no hay.
  final String? volverA;
  final List<Widget> cuerpo;
  final Widget? inferior;

  @override
  Widget build(BuildContext context) {
    final mesa = MesaScope.of(context).mesa;
    final tt = Theme.of(context).textTheme;
    // Con texto muy grande (más de 1,5×) la cabecera fija se comía la pantalla
    // (729 de 780 px al 200 % en P3): pasa a desplazarse con el contenido.
    final grande = MediaQuery.textScalerOf(context).scale(16) > 24;
    final cabecera = Padding(
      padding: grande
          ? const EdgeInsets.only(bottom: CcSpace.e3)
          : const EdgeInsets.fromLTRB(CcSpace.e2, CcSpace.e2, CcSpace.e4, CcSpace.e3),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Wrap y no Row con Spacer: en la fila, el botón solo tenía la mitad
          // del ancho y partía el texto palabra a palabra; ahora, si no caben,
          // «Mesa N» baja a la línea siguiente.
          // Ancho completo: sin él, el Wrap se ajusta a su contenido y «Mesa N»
          // no se va a la derecha.
          SizedBox(
            width: double.infinity,
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                if (volverA != null)
                  TextButton.icon(
                    onPressed: () => Navigator.of(context).maybePop(),
                    icon: const Icon(Icons.chevron_left),
                    // Semántica: «Volver a Carta, botón».
                    label: Text(volverA!, semanticsLabel: 'Volver a $volverA'),
                  )
                else
                  const SizedBox.shrink(),
                // El número de mesa se lee con el título (abajo).
                // Si se deja aquí, TalkBack lo anunciaba antes que el título.
                if (mesa != null)
                  ExcludeSemantics(
                    child: Text('Mesa $mesa', style: tt.labelMedium?.copyWith(color: CcColors.texto2)),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(left: CcSpace.e2),
            // La clave hace que, al cambiar el título (P1 → «¿Es tu mesa?»), el
            // foco vuelva a ponerse en el nuevo título.
            child: _TituloPantalla(
              key: ValueKey(titulo),
              etiqueta: mesa == null ? titulo : '$titulo, Mesa $mesa',
              child: Text(titulo, style: tt.titleLarge),
            ),
          ),
        ],
      ),
    );
    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (!grande) ...[cabecera, const Divider(height: 1)],
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(CcSpace.e4),
                children: [
                  if (grande) ...[cabecera, const Divider(height: 1), const SizedBox(height: CcSpace.e4)],
                  ...cuerpo,
                ],
              ),
            ),
            if (inferior != null)
              DecoratedBox(
                decoration: const BoxDecoration(
                  color: CcColors.superficie,
                  border: Border(top: BorderSide(color: CcColors.borde)),
                ),
                // El bloque inferior se limita para no tapar la carta: 45 % de la
                // pantalla y, con texto grande, 70 %, para que quepa entero y
                // TalkBack llegue a todos sus botones (no tiene nodo de desplazamiento).
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * (grande ? 0.7 : 0.45)),
                  // Al crecer el bloque (p. ej. con «Añadido al pedido»), Android se
                  // quedaba con su posición antigua y TalkBack no encontraba sus
                  // botones al explorar al tocar (prueba de R2).
                  child: _BloqueDesplazable(
                    child: Padding(padding: const EdgeInsets.all(CcSpace.e4), child: inferior),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Título de pantalla: encabezado que recibe el foco de TalkBack al entrar en
/// la pantalla y al volver a ella (A07). Sin esto, TalkBack ponía el foco en el
/// primer elemento («Volver» o el filtro).
///
/// No lleva `namesRoute`: TalkBack anunciaba primero el nombre de la ventana y
/// luego el título enfocado, y el título se oía dos o tres veces.
class _TituloPantalla extends StatefulWidget {
  const _TituloPantalla({super.key, required this.etiqueta, required this.child});
  final String etiqueta;
  final Widget child;

  @override
  State<_TituloPantalla> createState() => _TituloPantallaState();
}

class _TituloPantallaState extends State<_TituloPantalla> with SingleTickerProviderStateMixin {
  bool _pedido = false;
  // Espera de 400 ms tras la transición. Va por frames (y no con un
  // temporizador) para que los tests con pumpAndSettle también la esperen.
  late final AnimationController _espera =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 400));

  @override
  void dispose() {
    _espera.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_pedido) return;
    _pedido = true;
    // Se espera a que acabe la transición de la ruta: si el foco se pide antes,
    // TalkBack lo coloca después en el primer elemento («Volver»).
    final animacion = ModalRoute.of(context)?.animation;
    if (animacion == null || animacion.isCompleted) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _enfocar());
    } else {
      void alTerminar(AnimationStatus estado) {
        if (estado.isCompleted) {
          animacion.removeStatusListener(alTerminar);
          WidgetsBinding.instance.addPostFrameCallback((_) => _enfocar());
        }
      }

      animacion.addStatusListener(alTerminar);
    }
  }

  // Mecanismo estándar de Flutter para mover el foco de accesibilidad. Se
  // envía un poco después de la transición: TalkBack descarta los eventos de
  // foco anteriores al cambio de ventana que procesa al abrirse la pantalla.
  void _enfocar() {
    if (!mounted) return;
    _espera.forward().whenCompleteOrCancel(() {
      if (mounted) context.findRenderObject()?.sendSemanticsEvent(const FocusSemanticEvent());
    });
  }

  @override
  Widget build(BuildContext context) {
    // Focus con autofocus: el título recibe el foco de entrada al entrar en la
    // ruta y TalkBack lo sigue. Solo con el evento de foco, TalkBack lo
    // descartaba («failed all focusability tests») y enfocaba «Volver».
    return Focus(
      autofocus: true,
      child: Semantics(
        header: true,
        // Sin nivel, Android no lo marca como encabezado fuera de una lista.
        headingLevel: 1,
          // La mesa va en la etiqueta, detrás del título: como «value» se leía
        // antes, porque Android compone valor, etiqueta y pista.
        label: widget.etiqueta,
        excludeSemantics: true,
        child: widget.child,
      ),
    );
  }
}

/// Texto con importes o cantidades: se ve igual y TalkBack lo lee con
/// «euros» y «por» (ver [voz]).
class TextoVoz extends StatelessWidget {
  const TextoVoz(this.texto, {super.key, this.style});
  final String texto;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) => Text(texto, style: style, semanticsLabel: voz(texto));
}

/// Bloque inferior desplazable que se ajusta a su contenido (hasta el tope que
/// le dé el padre) sin crear un nodo semántico propio. Con SingleChildScrollView,
/// Android se quedaba con el tamaño y la posición del primer dibujo del bloque;
/// al crecer (por ejemplo con «Añadido al pedido»), TalkBack no encontraba sus
/// botones al explorar al tocar (prueba de R2, visto con uiautomator).
class _BloqueDesplazable extends StatelessWidget {
  const _BloqueDesplazable({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Scrollable(
      excludeFromSemantics: true,
      viewportBuilder: (context, offset) => ShrinkWrappingViewport(
        offset: offset,
        slivers: [SliverToBoxAdapter(child: child)],
      ),
    );
  }
}

enum TipoMensaje { exito, error, info, aviso }

/// Mensaje de estado: icono + texto + borde lateral. Nunca depende solo del
/// color; los errores empiezan por «Error:» y se anuncian como región viva.
class MensajeEstado extends StatelessWidget {
  const MensajeEstado({
    super.key,
    required this.tipo,
    required this.titulo,
    this.detalle,
    this.accion,
    this.anunciar,
  });

  final TipoMensaje tipo;
  final String titulo;
  final String? detalle;
  final Widget? accion;

  /// Si TalkBack debe leerlo al aparecer. Por defecto, errores y éxitos.
  final bool? anunciar;

  @override
  Widget build(BuildContext context) {
    final (fondo, texto, borde, icono) = switch (tipo) {
      TipoMensaje.exito => (CcColors.exitoContenedor, CcColors.sobreExitoContenedor, CcColors.exito, Icons.check_circle),
      TipoMensaje.error => (CcColors.errorContenedor, CcColors.sobreErrorContenedor, CcColors.error, Icons.error),
      TipoMensaje.info => (CcColors.primarioContenedor, CcColors.sobrePrimarioContenedor, CcColors.primario, Icons.info),
      TipoMensaje.aviso => (CcColors.avisoContenedor, CcColors.aviso, CcColors.aviso, Icons.info),
    };
    final tt = Theme.of(context).textTheme;
    final tituloVisible = tipo == TipoMensaje.error ? 'Error: $titulo' : titulo;
    return Semantics(
      liveRegion: anunciar ?? (tipo == TipoMensaje.error || tipo == TipoMensaje.exito),
      container: true,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: CcSpace.e3),
        padding: const EdgeInsets.all(CcSpace.e3),
        decoration: BoxDecoration(
          color: fondo,
          borderRadius: BorderRadius.circular(CcRadius.s),
          border: Border(left: BorderSide(color: borde, width: 6)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ExcludeSemantics(child: Icon(icono, color: borde)),
            const SizedBox(width: CcSpace.e3),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(tituloVisible, semanticsLabel: voz(tituloVisible), style: tt.titleSmall?.copyWith(color: texto)),
                  if (detalle != null) Text(detalle!, semanticsLabel: voz(detalle!), style: tt.bodyMedium?.copyWith(color: texto)),
                  if (accion != null) accion!,
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Bloque fijo de mesa (A07): mismas dos acciones, mismo orden y lugar.
class BloqueMesa extends StatefulWidget {
  const BloqueMesa({super.key, this.mostrarPedido = false, this.encima});

  final bool mostrarPedido;
  final Widget? encima;

  @override
  State<BloqueMesa> createState() => _BloqueMesaState();
}

class _BloqueMesaState extends State<BloqueMesa> {
  // Al cancelar el aviso, el foco vuelve a «Llamar al camarero»: el botón
  // «Cancelar aviso» desaparece y TalkBack se iba al título.
  final _focoLlamar = FocusNode();

  @override
  void dispose() {
    _focoLlamar.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final encima = widget.encima;
    final mostrarPedido = widget.mostrarPedido;
    final s = MesaScope.of(context);
    final avisado = s.camareroAvisado;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (encima != null) ...[encima, const SizedBox(height: CcSpace.e3)],
        if (avisado != null)
          MensajeEstado(
            tipo: TipoMensaje.exito,
            titulo: s.camareroYaAvisado
                ? 'El camarero ya está avisado desde las ${hora(avisado)} (demostración)'
                : 'Camarero avisado a las ${hora(avisado)} (demostración)',
            detalle: s.camareroYaAvisado ? 'Viene a tu mesa. Si ya no lo necesitas, cancela el aviso.' : 'Viene a tu mesa.',
            accion: TextButton(
              onPressed: () {
                s.cancelarCamarero();
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (mounted) _focoLlamar.requestFocus();
                });
              },
              child: const Text('Cancelar aviso'),
            ),
          ),
        if (s.camareroCancelado)
          const MensajeEstado(tipo: TipoMensaje.info, anunciar: true, titulo: 'Aviso al camarero cancelado.'),
        if (mostrarPedido && s.platosSinEnviar > 0) ...[
          FilledButton(
            onPressed: () => Navigator.of(context).pushNamed(Rutas.pedido),
            child: Row(
              children: [
                const Icon(Icons.shopping_cart),
                const SizedBox(width: CcSpace.e2),
                Expanded(child: Text('Revisar y enviar mi pedido · ${s.platosSinEnviar} sin enviar')),
                TextoVoz(euros(s.totalSinEnviar)),
              ],
            ),
          ),
          const SizedBox(height: CcSpace.e3),
        ],
        // Sin etiqueta de grupo: con TalkBack era una parada sin acción (fase 4).
        Semantics(
          container: true,
          explicitChildNodes: true,
          child: Wrap(
            spacing: CcSpace.e3,
            runSpacing: CcSpace.e3,
            children: [
              _AccionMesa(
                focusNode: _focoLlamar,
                icono: avisado == null ? Icons.notifications : Icons.check,
                texto: avisado == null ? 'Llamar al camarero' : 'Camarero avisado (${hora(avisado)})',
                onPressed: () {
                  // Vibración como tercer canal (texto, anuncio y tacto): en un
                  // local ruidoso el sonido no basta (PN-04). Solo el primer aviso.
                  if (avisado == null) HapticFeedback.mediumImpact();
                  s.avisarCamarero();
                },
              ),
              _AccionMesa(
                icono: s.cuentaPedida == null ? Icons.receipt_long : Icons.check,
                texto: s.cuentaPedida == null ? 'Pedir la cuenta' : 'Cuenta pedida',
                onPressed: () {
                  s.pedirCuenta();
                  final actual = ModalRoute.of(context)?.settings.name;
                  if (actual == Rutas.cuenta) return; // ya estamos en la cuenta
                  // «Volver» de la cuenta nombra la pantalla de la que se viene.
                  Navigator.of(context).pushNamed(Rutas.cuenta, arguments: nombreDeRuta(actual));
                },
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _AccionMesa extends StatelessWidget {
  const _AccionMesa({required this.icono, required this.texto, required this.onPressed, this.focusNode});
  final FocusNode? focusNode;
  final IconData icono;
  final String texto;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, c) {
      // Dos columnas en pantallas normales; una por fila si el texto crece.
      final ancho = MediaQuery.textScalerOf(context).scale(16) > 24 ? c.maxWidth : (c.maxWidth - CcSpace.e3) / 2;
      return SizedBox(
        width: ancho,
        child: OutlinedButton.icon(
          focusNode: focusNode,
          style: OutlinedButton.styleFrom(minimumSize: const Size(CcTarget.minimo, CcTarget.principal)),
          onPressed: onPressed,
          icon: Icon(icono),
          label: Text(texto, textAlign: TextAlign.center),
        ),
      );
    });
  }
}

/// Indicador de fase del pedido (A09): texto, no solo color.
class FasesPedido extends StatelessWidget {
  const FasesPedido({super.key, required this.actual});
  final int actual;

  @override
  Widget build(BuildContext context) {
    const fases = ['Preparar pedido', 'Revisar y confirmar', 'Resultado'];
    // Con texto grande, tres columnas partían las palabras («Prep / arar»): se apilan.
    final grande = MediaQuery.textScalerOf(context).scale(16) > 24;
    final cajas = [
      for (var i = 1; i <= 3; i++)
        Container(
          margin: grande ? const EdgeInsets.only(bottom: CcSpace.e1) : const EdgeInsets.only(right: CcSpace.e1),
          padding: const EdgeInsets.all(CcSpace.e2),
          decoration: BoxDecoration(
            color: i == actual ? CcColors.primario : CcColors.superficie,
            border: Border.all(color: i == actual ? CcColors.primario : CcColors.borde),
            borderRadius: BorderRadius.circular(CcRadius.s),
          ),
          child: Text(
            '${i < actual ? 'Hecho · ' : ''}$i ${fases[i - 1]}',
            textAlign: grande ? TextAlign.start : TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              fontWeight: i == actual ? FontWeight.w700 : FontWeight.w400,
              color: i == actual ? CcColors.sobrePrimario : CcColors.texto2,
            ),
          ),
        ),
    ];
    return Semantics(
      label: 'Fase $actual de 3: ${fases[actual - 1]}',
      excludeSemantics: true,
      child: grande
          ? Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: cajas)
          : Row(children: [for (final c in cajas) Expanded(child: c)]),
    );
  }
}
