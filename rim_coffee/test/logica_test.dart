import 'package:flutter_test/flutter_test.dart';
import 'package:rim_coffee/core/models/cuenta_mesa.dart';
import 'package:rim_coffee/core/models/pedido.dart';
import 'package:rim_coffee/core/services/reportes_service.dart';
import 'package:rim_coffee/core/utils/formato.dart';
import 'package:rim_coffee/core/utils/validadores.dart';

void main() {
  test('money agrega separador de miles', () {
    expect(money(4180), r'$4,180');
    expect(money(0), r'$0');
    expect(money(17650), r'$17,650');
  });

  test('slug genera nombres de archivo', () {
    expect(slug('Café Moka 2'), 'cafe_moka_2');
  });

  test('validadores de formularios', () {
    expect(Validadores.correo('mal'), isNotNull);
    expect(Validadores.correo('ana@correo.com'), isNull);
    expect(Validadores.contrasena('abcdef'), isNotNull);
    expect(Validadores.contrasena('rimcoffe_67'), isNull);
    expect(Validadores.precio('0'), isNotNull);
    expect(Validadores.precio('65'), isNull);
    expect(Validadores.pin('12'), isNotNull);
    expect(Validadores.pin('1357'), isNull);
  });

  test('los reportes solo suman cuentas pagadas', () {
    final ahora = DateTime(2026, 10, 22, 15);

    CuentaMesa cuenta(String id, EstadoCuenta estado) {
      return CuentaMesa(
        id: id,
        mesa: 1,
        titular: 'Ana',
        atendio: 'Luis',
        abiertaEn: ahora,
        estado: estado,
        cobro: estado == EstadoCuenta.pagada ? 'Luis' : '',
        pagadoEn: estado == EstadoCuenta.pagada ? ahora : null,
        total: 65,
      );
    }

    Pedido pedido(String id, String cuentaId) {
      return Pedido(
        id: id,
        numero: 1,
        cuentaId: cuentaId,
        ronda: 1,
        mesa: 1,
        cliente: 'Ana',
        creadoEn: ahora,
        items: const [PedidoItem(nombre: 'Pay de queso', cantidad: 1, subtotal: 65)],
        estado: EstadoPedido.entregado,
        nuevo: false,
        entregadoEn: ahora,
      );
    }

    final r = ReportesService.calcular(
      0,
      [cuenta('a', EstadoCuenta.pagada), cuenta('b', EstadoCuenta.noCobrada)],
      [pedido('p1', 'a'), pedido('p2', 'b')],
      ahora: ahora,
    );
    expect(r.total, 65);
    expect(r.cuentas, 1);
    expect(r.noCobradas, 1);
    expect(r.top.first.nombre, 'Pay de queso');
  });

  test('los reportes permiten ver días, semanas y meses pasados', () {
    final ahora = DateTime(2026, 12, 4, 10); // viernes

    CuentaMesa pagada(String id, DateTime cuando, double total) => CuentaMesa(
          id: id,
          mesa: 2,
          titular: 'Ana',
          atendio: 'Luis',
          abiertaEn: cuando,
          estado: EstadoCuenta.pagada,
          cobro: 'Luis',
          pagadoEn: cuando,
          total: total,
        );

    final cuentas = [
      pagada('hoy', DateTime(2026, 12, 4, 9), 100),
      pagada('lunes', DateTime(2026, 12, 1, 13), 50),
      pagada('domingo', DateTime(2026, 11, 29, 18), 70), // semana pasada
      pagada('noviembre', DateTime(2026, 11, 3, 12), 200),
      pagada('octubre', DateTime(2026, 10, 31, 20), 999),
    ];

    double total(int rango, DateTime fecha) =>
        ReportesService.calcular(rango, cuentas, const [], ahora: ahora, fecha: fecha).total;

    // Día
    expect(total(0, ahora), 100);
    expect(total(0, DateTime(2026, 11, 29)), 70);
    // Semana de lunes a domingo
    expect(total(1, ahora), 150);
    expect(total(1, DateTime(2026, 11, 23)), 70);
    // Mes de calendario
    expect(total(2, ahora), 150);
    expect(total(2, DateTime(2026, 11, 15)), 270);
    expect(total(2, DateTime(2026, 10, 1)), 999);

    // Navegación y nombres
    expect(ReportesService.inicioPeriodo(1, ahora), DateTime(2026, 11, 30));
    expect(ReportesService.moverPeriodo(2, ahora, -1), DateTime(2026, 11));
    expect(ReportesService.nombrePeriodo(0, DateTime(2026, 12, 3), ahora: ahora), 'Ayer');
    expect(ReportesService.nombrePeriodo(1, DateTime(2026, 11, 25), ahora: ahora), 'Semana pasada');
    expect(ReportesService.nombrePeriodo(2, DateTime(2026, 10, 9), ahora: ahora), 'Octubre 2026');

    // Noviembre tiene 30 días: 5 barras (1-7 ... 29-30)
    final nov = ReportesService.calcular(2, cuentas, const [], ahora: ahora, fecha: DateTime(2026, 11, 1));
    expect(nov.etiquetas, ['1-7', '8-14', '15-21', '22-28', '29-30']);
    expect(nov.valores.first, 200);
  });
}
