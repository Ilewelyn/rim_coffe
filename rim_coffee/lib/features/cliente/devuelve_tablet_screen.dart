import 'package:flutter/material.dart';
import 'package:rim_coffee/app/route_names.dart';
import 'package:rim_coffee/app/theme.dart';
import 'package:rim_coffee/core/constants/app_assets.dart';
import 'package:rim_coffee/core/state/sesion_cliente.dart';
import 'package:rim_coffee/core/widgets/widgets.dart';
import 'package:rim_coffee/features/cliente/salida_discreta.dart';

/// Pantalla que ve el cliente al enviar su pedido: "En un momento le
/// entregamos su pedido". Puede volver al menú para agregar algo más (se suma
/// a la misma cuenta). El personal sale del modo Cliente con el botón
/// "Panel de administrador" y su código (o manteniendo presionado el logo).
class DevuelveTabletScreen extends StatelessWidget {
  const DevuelveTabletScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final sesion = SesionCliente.instance;

    return PopScope(
      canPop: false,
      child: Scaffold(
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(28),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SalidaDiscreta(
                      child: AppImage(
                        AppAssets.pedidoExito,
                        width: 190,
                        height: 190,
                        radius: 95,
                      ),
                    ),
                    const SizedBox(height: 24),
                    const Text(
                      'En un momento le entregamos su pedido',
                      textAlign: TextAlign.center,
                      style: AppText.h1,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      sesion.nombre.isEmpty
                          ? 'Tu pedido ya se envió.'
                          : 'Gracias, ${sesion.nombre}. Tu pedido ya se envió.',
                      textAlign: TextAlign.center,
                      style: AppText.body,
                    ),
                    const SizedBox(height: 18),
                    MesaTag('MESA ${sesion.mesa}'),
                    const SizedBox(height: 18),
                    const Text(
                      'Se lo llevamos a su mesa. El cobro se hace al final.',
                      textAlign: TextAlign.center,
                      style: AppText.caption,
                    ),
                    const SizedBox(height: 28),
                    RcButton(
                      label: 'Agregar algo más',
                      icon: Icons.add_shopping_cart_rounded,
                      onPressed: () {
                        sesion.seguirPidiendo();
                        Navigator.of(context)
                            .pushNamedAndRemoveUntil(Routes.home, (ruta) => false);
                      },
                    ),
                    const SizedBox(height: 10),
                    RcButton(
                      label: 'Panel de administrador',
                      icon: Icons.admin_panel_settings_outlined,
                      style: RcButtonStyle.outline,
                      onPressed: () => salirModoCliente(context),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
