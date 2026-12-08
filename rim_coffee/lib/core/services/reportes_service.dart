import 'package:rim_coffee/core/models/cuenta_mesa.dart';
import 'package:rim_coffee/core/models/pedido.dart';
import 'package:rim_coffee/core/utils/formato.dart';

class TopProducto {
  const TopProducto({
    required this.nombre,
    required this.imagen,
    required this.unidades,
  });

  final String nombre;
  final String imagen;
  final int unidades;
}

/// Lo que vendió, atendió o cobró una persona del personal.
class PersonaStat {
  const PersonaStat({
    required this.nombre,
    required this.cuentas,
    required this.ventas,
  });

  final String nombre;
  final int cuentas;
  final double ventas;
}

class ResumenReporte {
  const ResumenReporte({
    required this.titulo,
    required this.periodo,
    required this.total,
    required this.cuentas,
    required this.etiquetas,
    required this.valores,
    required this.top,
    required this.mejorDia,
    required this.mejorDiaTotal,
    required this.diaFuerte,
    required this.horaPico,
    required this.mesasTop,
    required this.atendieron,
    required this.vendieron,
    required this.noCobradas,
    required this.noCobradasTotal,
  });

  final String titulo;
  final String periodo;
  final double total;

  /// Número de cuentas pagadas.
  final int cuentas;
  final List<String> etiquetas;
  final List<double> valores;
  final List<TopProducto> top;

  /// Fecha con más venta del periodo (null si no hubo ventas).
  final DateTime? mejorDia;
  final double mejorDiaTotal;

  /// Día de la semana que más vende ("sábado"), o null.
  final String? diaFuerte;

  /// Hora del día con más cuentas abiertas, o null.
  final int? horaPico;

  /// Mesas más usadas: (mesa, cuentas).
  final List<MapEntry<int, int>> mesasTop;

  /// Quién atendió más mesas (ordenado por mesas).
  final List<PersonaStat> atendieron;

  /// Quién vendió más (ordenado por ventas). También son los cobros,
  /// porque quien cobra es quien atendió la mesa.
  final List<PersonaStat> vendieron;

  final int noCobradas;
  final double noCobradasTotal;

  double get ticketPromedio => cuentas == 0 ? 0 : total / cuentas;

  /// Texto del reporte para enviarlo al dueño (se copia al portapapeles).
  String aTexto(String negocio) {
    final b = StringBuffer();
    b.writeln('$negocio · Reporte de ${periodo}');
    b.writeln('Generado: ${fechaCorta(DateTime.now())} ${horaDe(DateTime.now())}');
    b.writeln('');
    b.writeln('VENTAS');
    b.writeln('Total: ${money(total)}');
    b.writeln('Cuentas pagadas: $cuentas');
    b.writeln('Ticket promedio: ${money(ticketPromedio)}');
    if (mejorDia != null) {
      b.writeln('Mejor día: ${fechaConDia(mejorDia!)} (${money(mejorDiaTotal)})');
    }
    if (diaFuerte != null) {
      b.writeln('Día de la semana que más vende: $diaFuerte');
    }
    if (horaPico != null) {
      b.writeln('Hora pico: $horaPico:00 h');
    }
    b.writeln('');
    b.writeln('PRODUCTOS MÁS VENDIDOS');
    if (top.isEmpty) {
      b.writeln('Sin ventas en este periodo');
    }
    for (var i = 0; i < top.length; i++) {
      b.writeln('${i + 1}. ${top[i].nombre} · ${top[i].unidades} piezas');
    }
    b.writeln('');
    b.writeln('PERSONAL');
    for (final p in atendieron) {
      b.writeln('Atendió ${p.nombre}: ${p.cuentas} mesas');
    }
    for (final p in vendieron) {
      b.writeln('Vendió ${p.nombre}: ${money(p.ventas)} (cobró ${p.cuentas} cuentas)');
    }
    b.writeln('');
    b.writeln('MESAS MÁS USADAS');
    for (final m in mesasTop) {
      b.writeln('Mesa ${m.key}: ${m.value} cuentas');
    }
    b.writeln('');
    b.writeln('CUENTAS NO COBRADAS: $noCobradas (${money(noCobradasTotal)})');
    return b.toString();
  }
}

/// Calcula los reportes a partir de las cuentas de mesa.
/// Solo cuentan las cuentas pagadas; las no cobradas se muestran aparte.
class ReportesService {
  ReportesService._();

  static const List<String> _letras = ['L', 'M', 'M', 'J', 'V', 'S', 'D'];

  /// Primer día del periodo [rango] que contiene a [fecha]:
  /// 0 = ese día, 1 = el lunes de esa semana, 2 = el día 1 de ese mes.
  static DateTime inicioPeriodo(int rango, DateTime fecha) {
    final dia = DateTime(fecha.year, fecha.month, fecha.day);
    if (rango == 0) {
      return dia;
    }
    if (rango == 1) {
      return DateTime(dia.year, dia.month, dia.day - (dia.weekday - 1));
    }
    return DateTime(dia.year, dia.month);
  }

  /// Primer día del periodo siguiente (el periodo es [inicio, fin)).
  static DateTime finPeriodo(int rango, DateTime fecha) {
    final i = inicioPeriodo(rango, fecha);
    if (rango == 0) {
      return DateTime(i.year, i.month, i.day + 1);
    }
    if (rango == 1) {
      return DateTime(i.year, i.month, i.day + 7);
    }
    return DateTime(i.year, i.month + 1);
  }

  /// Mueve [fecha] [pasos] periodos (negativo = hacia atrás).
  static DateTime moverPeriodo(int rango, DateTime fecha, int pasos) {
    final i = inicioPeriodo(rango, fecha);
    if (rango == 0) {
      return DateTime(i.year, i.month, i.day + pasos);
    }
    if (rango == 1) {
      return DateTime(i.year, i.month, i.day + 7 * pasos);
    }
    return DateTime(i.year, i.month + pasos);
  }

  /// Nombre corto del periodo para mostrarlo en pantalla ("Hoy", "Ayer",
  /// "Esta semana", "24 nov – 30 nov", "Noviembre 2026"...).
  static String nombrePeriodo(int rango, DateTime fecha, {DateTime? ahora}) {
    final ref = ahora ?? DateTime.now();
    final i = inicioPeriodo(rango, fecha);
    final actual = inicioPeriodo(rango, ref);
    final anterior = moverPeriodo(rango, ref, -1);
    if (rango == 0) {
      if (i == actual) {
        return 'Hoy';
      }
      if (i == anterior) {
        return 'Ayer';
      }
      final anio = i.year == ref.year ? '' : ' ${i.year}';
      return '${_cap(fechaLarga(i))}$anio';
    }
    if (rango == 1) {
      if (i == actual) {
        return 'Esta semana';
      }
      if (i == anterior) {
        return 'Semana pasada';
      }
      final f = DateTime(i.year, i.month, i.day + 6);
      final anio = f.year == ref.year ? '' : ' ${f.year}';
      return '${_diaMes(i)} – ${_diaMes(f)}$anio';
    }
    if (i == actual) {
      return 'Este mes';
    }
    if (i == anterior) {
      return 'Mes pasado';
    }
    return '${_cap(_mesesNombre[i.month - 1])} ${i.year}';
  }

  static const List<String> _mesesNombre = [
    'enero', 'febrero', 'marzo', 'abril', 'mayo', 'junio', 'julio', 'agosto',
    'septiembre', 'octubre', 'noviembre', 'diciembre',
  ];

  static String _cap(String t) => t.isEmpty ? t : t[0].toUpperCase() + t.substring(1);

  static String _diaMes(DateTime f) => '${f.day} ${_mesesNombre[f.month - 1].substring(0, 3)}';

  /// [rango]: 0 = día, 1 = semana (lunes a domingo), 2 = mes.
  /// [fecha]: cualquier día dentro del periodo que se quiere ver
  /// (por defecto, hoy). Así se pueden consultar días, semanas y meses pasados.
  static ResumenReporte calcular(
    int rango,
    List<CuentaMesa> cuentas,
    List<Pedido> pedidos, {
    DateTime? ahora,
    DateTime? fecha,
  }) {
    final ref = ahora ?? DateTime.now();
    final dia = fecha ?? ref;
    final inicio = inicioPeriodo(rango, dia);
    final manana = finPeriodo(rango, dia);
    final nombre = nombrePeriodo(rango, dia, ahora: ref);

    late List<String> etiquetas;
    late List<double> valores;
    late String titulo;
    late String periodo;
    int Function(DateTime) cubeta = (_) => 0;

    if (rango == 0) {
      titulo = nombre == 'Hoy'
          ? 'Ventas de hoy'
          : nombre == 'Ayer'
              ? 'Ventas de ayer'
              : 'Ventas del ${fechaLarga(inicio).toLowerCase()}';
      periodo = nombre == 'Hoy'
          ? 'hoy (${fechaCorta(inicio)})'
          : nombre == 'Ayer'
              ? 'ayer (${fechaCorta(inicio)})'
              : 'el ${fechaCorta(inicio)}';
      etiquetas = ['8h', '10h', '12h', '14h', '16h', '18h', '20h'];
      valores = List<double>.filled(7, 0);
      cubeta = (f) => ((f.hour - 8) ~/ 2).clamp(0, 6).toInt();
    } else if (rango == 1) {
      final ultimo = DateTime(inicio.year, inicio.month, inicio.day + 6);
      titulo = nombre == 'Esta semana'
          ? 'Ventas de esta semana'
          : nombre == 'Semana pasada'
              ? 'Ventas de la semana pasada'
              : 'Ventas de la semana del ${_diaMes(inicio)} al ${_diaMes(ultimo)}';
      periodo = 'la semana del ${fechaCorta(inicio)} al ${fechaCorta(ultimo)}';
      etiquetas = List<String>.of(_letras);
      valores = List<double>.filled(7, 0);
      cubeta = (f) {
        final d = DateTime(f.year, f.month, f.day);
        return d.difference(inicio).inDays.clamp(0, 6).toInt();
      };
    } else {
      final mes = '${_mesesNombre[inicio.month - 1]} ${inicio.year}';
      titulo = 'Ventas de $mes';
      periodo = mes;
      // Barras por semanas del mes: 1–7, 8–14, 15–21, 22–28 y 29–fin.
      final diasMes = DateTime(inicio.year, inicio.month + 1, 0).day;
      final grupos = (diasMes + 6) ~/ 7;
      etiquetas = [
        for (var g = 0; g < grupos; g++)
          '${g * 7 + 1}-${(g * 7 + 7).clamp(1, diasMes)}',
      ];
      valores = List<double>.filled(grupos, 0);
      cubeta = (f) => ((f.day - 1) ~/ 7).clamp(0, grupos - 1).toInt();
    }

    bool enRango(DateTime f) => !f.isBefore(inicio) && f.isBefore(manana);

    var total = 0.0;
    final pagadas = <CuentaMesa>[];
    var noCobradas = 0;
    var noCobradasTotal = 0.0;

    final ventaPorDia = <DateTime, double>{};
    final ventaPorDiaSemana = List<double>.filled(7, 0);
    final cuentasPorHora = <int, int>{};
    final cuentasPorMesa = <int, int>{};
    final atendidas = <String, int>{};
    final ventas = <String, double>{};
    final nombres = <String, String>{};

    for (final c in cuentas) {
      if (c.estado == EstadoCuenta.noCobrada) {
        if (enRango(c.fechaCierre)) {
          noCobradas++;
          noCobradasTotal += c.total;
        }
        continue;
      }
      if (c.estado != EstadoCuenta.pagada) {
        continue;
      }
      final f = c.fechaCierre;
      if (!enRango(f)) {
        continue;
      }
      pagadas.add(c);
      total += c.total;
      valores[cubeta(f)] += c.total;

      final dia = DateTime(f.year, f.month, f.day);
      ventaPorDia[dia] = (ventaPorDia[dia] ?? 0) + c.total;
      ventaPorDiaSemana[f.weekday - 1] += c.total;
      cuentasPorHora[c.abiertaEn.hour] = (cuentasPorHora[c.abiertaEn.hour] ?? 0) + 1;
      cuentasPorMesa[c.mesa] = (cuentasPorMesa[c.mesa] ?? 0) + 1;

      // "Luis" y "luís " cuentan como la misma persona.
      final clave = normalizarNombre(c.atendio);
      nombres.putIfAbsent(clave, () => capitalizarNombre(c.atendio));
      atendidas[clave] = (atendidas[clave] ?? 0) + 1;
      ventas[clave] = (ventas[clave] ?? 0) + c.total;
    }

    DateTime? mejorDia;
    var mejorDiaTotal = 0.0;
    ventaPorDia.forEach((dia, suma) {
      if (suma > mejorDiaTotal) {
        mejorDiaTotal = suma;
        mejorDia = dia;
      }
    });

    String? diaFuerte;
    var maxSemana = 0.0;
    for (var i = 0; i < 7; i++) {
      if (ventaPorDiaSemana[i] > maxSemana) {
        maxSemana = ventaPorDiaSemana[i];
        diaFuerte = nombresDias[i];
      }
    }

    int? horaPico;
    var maxHora = 0;
    cuentasPorHora.forEach((hora, n) {
      if (n > maxHora) {
        maxHora = n;
        horaPico = hora;
      }
    });

    final mesas = cuentasPorMesa.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    final ids = pagadas.map((c) => c.id).toSet();
    final delPeriodo = pedidos.where((p) => ids.contains(p.cuentaId)).toList();

    final atendieron = [
      for (final e in atendidas.entries)
        PersonaStat(
          nombre: nombres[e.key] ?? e.key,
          cuentas: e.value,
          ventas: ventas[e.key] ?? 0,
        ),
    ]..sort((a, b) => b.cuentas.compareTo(a.cuentas));

    final vendieron = List<PersonaStat>.of(atendieron)
      ..sort((a, b) => b.ventas.compareTo(a.ventas));

    return ResumenReporte(
      titulo: titulo,
      periodo: periodo,
      total: total,
      cuentas: pagadas.length,
      etiquetas: etiquetas,
      valores: valores,
      top: _top(delPeriodo, 5),
      mejorDia: mejorDia,
      mejorDiaTotal: mejorDiaTotal,
      diaFuerte: diaFuerte,
      horaPico: horaPico,
      mesasTop: mesas.take(3).toList(),
      atendieron: atendieron,
      vendieron: vendieron,
      noCobradas: noCobradas,
      noCobradasTotal: noCobradasTotal,
    );
  }

  /// Productos más vendidos de todas las cuentas pagadas (para "Lo más pedido").
  static List<TopProducto> masVendidos(
    List<CuentaMesa> cuentas,
    List<Pedido> pedidos, {
    int limite = 6,
  }) {
    final ids = cuentas
        .where((c) => c.estado == EstadoCuenta.pagada)
        .map((c) => c.id)
        .toSet();
    return _top(pedidos.where((p) => ids.contains(p.cuentaId)).toList(), limite);
  }

  /// Total vendido hoy (cuentas pagadas hoy).
  static double ventasHoy(List<CuentaMesa> cuentas, {DateTime? ahora}) {
    final ref = ahora ?? DateTime.now();
    final hoy = DateTime(ref.year, ref.month, ref.day);
    final manana = DateTime(ref.year, ref.month, ref.day + 1);
    var total = 0.0;
    for (final c in cuentas) {
      if (c.estado != EstadoCuenta.pagada) {
        continue;
      }
      final f = c.fechaCierre;
      if (!f.isBefore(hoy) && f.isBefore(manana)) {
        total += c.total;
      }
    }
    return total;
  }

  static List<TopProducto> _top(List<Pedido> pedidos, int limite) {
    final unidades = <String, int>{};
    final imagenes = <String, String>{};
    for (final p in pedidos) {
      if (p.estado == EstadoPedido.cancelado) {
        continue;
      }
      for (final item in p.items) {
        unidades[item.nombre] = (unidades[item.nombre] ?? 0) + item.cantidad;
        imagenes[item.nombre] = item.imagen;
      }
    }
    final ordenados = unidades.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return [
      for (final e in ordenados.take(limite))
        TopProducto(
          nombre: e.key,
          imagen: imagenes[e.key] ?? '',
          unidades: e.value,
        ),
    ];
  }
}
