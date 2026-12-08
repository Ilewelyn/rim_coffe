import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:rim_coffee/app/theme.dart';
import 'package:rim_coffee/core/constants/app_assets.dart';
import 'package:rim_coffee/core/services/reporte_pdf.dart';
import 'package:rim_coffee/core/services/reportes_service.dart';
import 'package:rim_coffee/core/state/negocio_controller.dart';
import 'package:rim_coffee/core/state/pedidos_controller.dart';
import 'package:rim_coffee/core/utils/formato.dart';
import 'package:rim_coffee/core/widgets/widgets.dart';
import 'package:rim_coffee/features/dueno/salir_panel.dart';

/// Reportes (beneficiario, o administrador con permiso de reportes). Solo cuentan las cuentas pagadas; las
/// "No cobradas" se muestran aparte. Rangos: día, semana y mes, de hoy o de
/// cualquier fecha pasada (flechas o calendario).
class ReportesScreen extends StatefulWidget {
  const ReportesScreen({super.key, this.suelto = false});

  /// Abierta fuera del panel (administrador con permiso de reportes):
  /// muestra la flecha de regreso en lugar del botón "Salir".
  final bool suelto;

  @override
  State<ReportesScreen> createState() => _ReportesScreenState();
}

class _ReportesScreenState extends State<ReportesScreen> {
  int _rango = 1;
  bool _generando = false;

  /// Un día dentro del periodo que se está viendo (hoy por defecto).
  DateTime _fecha = DateTime.now();

  static const _nombresRango = ['Día', 'Semana', 'Mes'];

  bool get _esPeriodoActual =>
      ReportesService.inicioPeriodo(_rango, _fecha) ==
      ReportesService.inicioPeriodo(_rango, DateTime.now());

  void _mover(int pasos) {
    final hoy = DateTime.now();
    var nueva = ReportesService.moverPeriodo(_rango, _fecha, pasos);
    if (nueva.isAfter(hoy)) {
      nueva = hoy;
    }
    setState(() => _fecha = nueva);
  }

  Future<void> _elegirFecha() async {
    final hoy = DateTime.now();
    final elegida = await showDatePicker(
      context: context,
      initialDate: _fecha.isAfter(hoy) ? hoy : _fecha,
      firstDate: DateTime(2020),
      lastDate: hoy,
      helpText: _rango == 0
          ? 'Elige el día'
          : _rango == 1
              ? 'Elige un día de la semana'
              : 'Elige un día del mes',
      cancelText: 'Cancelar',
      confirmText: 'Ver',
    );
    if (elegida != null && mounted) {
      setState(() => _fecha = elegida);
    }
  }

  Future<void> _pdf(ResumenReporte r) async {
    setState(() => _generando = true);
    final messenger = ScaffoldMessenger.of(context);
    try {
      final negocio = NegocioController.instance.nombre;
      final bytes = await ReportePdf.generar(r, negocio: negocio);
      final inicio = ReportesService.inicioPeriodo(_rango, _fecha);
      final periodo = const ['dia', 'semana', 'mes'][_rango];
      final dia = _rango == 2 ? '' : '-${inicio.day.toString().padLeft(2, '0')}';
      final archivo = 'Reporte-$periodo-${inicio.year}-'
          '${inicio.month.toString().padLeft(2, '0')}$dia.pdf';
      await ReportePdf.compartir(bytes, archivo);
    } catch (_) {
      messenger.showSnackBar(
        const SnackBar(content: Text('No se pudo crear el PDF. Inténtalo de nuevo.')),
      );
    } finally {
      if (mounted) {
        setState(() => _generando = false);
      }
    }
  }

  Future<void> _exportar(ResumenReporte r) async {
    final texto = r.aTexto(NegocioController.instance.nombre);
    await Clipboard.setData(ClipboardData(text: texto));
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Reporte copiado. Pégalo en un mensaje o correo para enviarlo.'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controlador = PedidosController.instance;

    return Scaffold(
      appBar: rcAppBar(
        title: 'Reportes',
        showBack: widget.suelto,
        actions: widget.suelto ? null : [botonSalirPanel(context)],
      ),
      body: ListenableBuilder(
        listenable: controlador,
        builder: (context, _) {
          final r = ReportesService.calcular(
            _rango,
            controlador.cuentas,
            controlador.todos,
            fecha: _fecha,
          );

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            children: [
              SegmentedTabs(
                labels: _nombresRango,
                selected: _rango,
                onChanged: (i) => setState(() => _rango = i),
              ),
              const SizedBox(height: 10),
              _SelectorPeriodo(
                texto: ReportesService.nombrePeriodo(_rango, _fecha),
                anterior: () => _mover(-1),
                siguiente: _esPeriodoActual ? null : () => _mover(1),
                elegir: _elegirFecha,
                volverHoy: _esPeriodoActual ? null : () => setState(() => _fecha = DateTime.now()),
              ),
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(22),
                child: SizedBox(
                  height: 150,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      const AppImage(AppAssets.reportes, fit: BoxFit.cover),
                      const DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [Color(0x802B1810), Color(0xE62B1810)],
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Text(
                              r.titulo,
                              style: const TextStyle(fontSize: 13, color: AppColors.latte),
                            ),
                            Text(
                              money(r.total),
                              style: const TextStyle(
                                fontSize: 36,
                                fontWeight: FontWeight.w900,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _Kpi(
                      icono: Icons.receipt_long_outlined,
                      valor: '${r.cuentas}',
                      etiqueta: 'Cuentas pagadas',
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _Kpi(
                      icono: Icons.confirmation_number_outlined,
                      valor: money(r.ticketPromedio),
                      etiqueta: 'Ticket promedio',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              SoftCard(
                padding: const EdgeInsets.fromLTRB(18, 18, 18, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Ventas por periodo', style: AppText.h3),
                    const SizedBox(height: 16),
                    BarChartSimple(etiquetas: r.etiquetas, valores: r.valores),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              _Tarjeta(
                titulo: 'Mejor día',
                hijos: [
                  _Linea(
                    icono: Icons.emoji_events_outlined,
                    texto: r.mejorDia == null
                        ? 'Sin ventas en este periodo'
                        : '${fechaConDia(r.mejorDia!)} · ${money(r.mejorDiaTotal)}',
                  ),
                  _Linea(
                    icono: Icons.calendar_month_outlined,
                    texto: r.diaFuerte == null
                        ? 'Día que más vende: sin datos'
                        : 'Día de la semana que más vende: ${r.diaFuerte}',
                  ),
                  _Linea(
                    icono: Icons.access_time,
                    texto: r.horaPico == null
                        ? 'Hora pico: sin datos'
                        : 'Hora pico: ${r.horaPico}:00 h',
                  ),
                ],
              ),
              const SizedBox(height: 12),
              SoftCard(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Productos más vendidos', style: AppText.h3),
                    const SizedBox(height: 12),
                    if (r.top.isEmpty)
                      const Text(
                        'Aún no hay ventas en este periodo.',
                        style: AppText.caption,
                      )
                    else
                      for (var i = 0; i < r.top.length; i++)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Row(
                            children: [
                              Container(
                                width: 26,
                                height: 26,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: i == 0 ? AppColors.caramel : AppColors.crema,
                                  shape: BoxShape.circle,
                                ),
                                child: Text(
                                  '${i + 1}',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w900,
                                    color: i == 0 ? Colors.white : AppColors.cafe,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              AppImage(r.top[i].imagen, width: 46, height: 46, radius: 12),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(r.top[i].nombre, style: AppText.title),
                                    Text(
                                      '${r.top[i].unidades} vendidos',
                                      style: AppText.caption,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              _Tarjeta(
                titulo: 'Personal',
                hijos: [
                  if (r.atendieron.isEmpty)
                    const _Linea(
                      icono: Icons.groups_outlined,
                      texto: 'Sin cuentas pagadas en este periodo',
                    )
                  else ...[
                    const Padding(
                      padding: EdgeInsets.only(bottom: 6),
                      child: Text('Quién atendió más mesas', style: AppText.label),
                    ),
                    for (final p in r.atendieron)
                      _Linea(
                        icono: Icons.badge_outlined,
                        texto: '${p.nombre} · ${p.cuentas} mesas',
                      ),
                    const Padding(
                      padding: EdgeInsets.only(top: 8, bottom: 6),
                      child: Text('Quién vendió más (y cobró)', style: AppText.label),
                    ),
                    for (final p in r.vendieron)
                      _Linea(
                        icono: Icons.payments_outlined,
                        texto: '${p.nombre} · ${money(p.ventas)} · cobró ${p.cuentas} cuentas',
                      ),
                  ],
                ],
              ),
              const SizedBox(height: 12),
              _Tarjeta(
                titulo: 'Extras útiles',
                hijos: [
                  if (r.mesasTop.isEmpty)
                    const _Linea(
                      icono: Icons.table_restaurant_outlined,
                      texto: 'Mesas más usadas: sin datos',
                    )
                  else
                    for (final m in r.mesasTop)
                      _Linea(
                        icono: Icons.table_restaurant_outlined,
                        texto: 'Mesa ${m.key} · ${m.value} cuentas',
                      ),
                  _Linea(
                    icono: Icons.money_off_outlined,
                    texto: 'Cuentas no cobradas: ${r.noCobradas} '
                        '(${money(r.noCobradasTotal)}) · no cuentan como venta',
                  ),
                ],
              ),
              const SizedBox(height: 16),
              RcButton(
                label: 'Descargar reporte en PDF',
                icon: Icons.picture_as_pdf_outlined,
                cargando: _generando,
                onPressed: () => _pdf(r),
              ),
              const SizedBox(height: 8),
              RcButton(
                label: 'Copiar como texto',
                icon: Icons.copy_rounded,
                style: RcButtonStyle.outline,
                onPressed: () => _exportar(r),
              ),
              const Padding(
                padding: EdgeInsets.only(top: 8),
                child: Center(
                  child: Text(
                    'El PDF incluye las gráficas del periodo elegido (día, semana o mes). '
                    'Puedes guardarlo, imprimirlo o mandarlo por WhatsApp o correo.',
                    textAlign: TextAlign.center,
                    style: AppText.caption,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Flechas para ir al periodo anterior o siguiente y botón con el nombre del
/// periodo que abre el calendario.
class _SelectorPeriodo extends StatelessWidget {
  const _SelectorPeriodo({
    required this.texto,
    required this.anterior,
    required this.siguiente,
    required this.elegir,
    required this.volverHoy,
  });

  final String texto;
  final VoidCallback anterior;
  final VoidCallback? siguiente;
  final VoidCallback elegir;
  final VoidCallback? volverHoy;

  @override
  Widget build(BuildContext context) {
    return SoftCard(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
      child: Row(
        children: [
          IconButton(
            tooltip: 'Anterior',
            onPressed: anterior,
            icon: const Icon(Icons.chevron_left_rounded),
            color: AppColors.cafe,
          ),
          Expanded(
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: elegir,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.calendar_month_outlined, size: 18, color: AppColors.cafe),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        texto,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.title,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (volverHoy != null)
            TextButton(onPressed: volverHoy, child: const Text('Hoy')),
          IconButton(
            tooltip: 'Siguiente',
            onPressed: siguiente,
            icon: const Icon(Icons.chevron_right_rounded),
            color: AppColors.cafe,
          ),
        ],
      ),
    );
  }
}

class _Tarjeta extends StatelessWidget {
  const _Tarjeta({required this.titulo, required this.hijos});

  final String titulo;
  final List<Widget> hijos;

  @override
  Widget build(BuildContext context) {
    return SoftCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(titulo, style: AppText.h3),
          const SizedBox(height: 10),
          ...hijos,
        ],
      ),
    );
  }
}

class _Linea extends StatelessWidget {
  const _Linea({required this.icono, required this.texto});

  final IconData icono;
  final String texto;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icono, size: 18, color: AppColors.cafe),
          const SizedBox(width: 10),
          Expanded(child: Text(texto, style: AppText.body)),
        ],
      ),
    );
  }
}

class _Kpi extends StatelessWidget {
  const _Kpi({required this.icono, required this.valor, required this.etiqueta});

  final IconData icono;
  final String valor;
  final String etiqueta;

  @override
  Widget build(BuildContext context) {
    return SoftCard(
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: const BoxDecoration(color: AppColors.crema, shape: BoxShape.circle),
            child: Icon(icono, color: AppColors.cafe, size: 20),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    valor,
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
                  ),
                ),
                Text(etiqueta, style: AppText.caption),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
