import 'dart:convert';

import 'package:rim_coffee/core/state/carrito_controller.dart';
import 'package:rim_coffee/core/storage/app_storage.dart';

/// Estado del modo Cliente: mientras [activo] sea verdadero la tablet está
/// "bloqueada" en el menú de una mesa. Recuerda la mesa, quién atiende y el
/// nombre del cliente (solo sirve para llamarlo). Se guarda para que el modo
/// siga igual si la app se cierra y se vuelve a abrir.
class SesionCliente {
  SesionCliente._();

  static final SesionCliente instance = SesionCliente._();

  static const String _clave = 'rc.v2.modo';

  bool activo = false;
  int mesa = 1;
  String atiende = '';
  String nombre = '';

  /// El cliente acaba de enviar su pedido: se muestra "En un momento le
  /// entregamos su pedido".
  bool pedidoEnviado = false;

  /// El cliente ya envió al menos un pedido en esta visita (aunque después
  /// haya vuelto al menú para agregar más).
  bool yaPidio = false;

  void cargar() {
    final raw = AppStorage.leer(_clave);
    if (raw == null) {
      activo = false;
      return;
    }
    final j = jsonDecode(raw) as Map<String, dynamic>;
    activo = j['activo'] as bool? ?? false;
    mesa = j['mesa'] as int? ?? 1;
    atiende = j['atiende'] as String? ?? '';
    nombre = j['nombre'] as String? ?? '';
    pedidoEnviado = j['pedidoEnviado'] as bool? ?? false;
    yaPidio = j['yaPidio'] as bool? ?? pedidoEnviado;
  }

  void _guardar() {
    AppStorage.escribir(
      _clave,
      jsonEncode({
        'activo': activo,
        'mesa': mesa,
        'atiende': atiende,
        'nombre': nombre,
        'pedidoEnviado': pedidoEnviado,
        'yaPidio': yaPidio,
      }),
    );
  }

  /// El personal entrega la tablet al cliente: empieza el modo Cliente
  /// con el carrito vacío.
  void iniciar({required int numeroMesa, required String quienAtiende}) {
    activo = true;
    mesa = numeroMesa;
    atiende = quienAtiende;
    nombre = '';
    pedidoEnviado = false;
    yaPidio = false;
    CarritoController.instance.vaciar();
    _guardar();
  }

  void fijarNombre(String nombreCliente) {
    nombre = nombreCliente.trim();
    _guardar();
  }

  void marcarPedidoEnviado() {
    pedidoEnviado = true;
    yaPidio = true;
    _guardar();
  }

  /// Después de enviar, el cliente vuelve al menú para pedir algo más.
  /// Lo nuevo se suma a la misma cuenta de la mesa como otra ronda.
  void seguirPidiendo() {
    pedidoEnviado = false;
    _guardar();
  }

  /// El personal sale del modo Cliente (con su PIN).
  void salir() {
    activo = false;
    pedidoEnviado = false;
    yaPidio = false;
    nombre = '';
    CarritoController.instance.vaciar();
    _guardar();
  }
}
