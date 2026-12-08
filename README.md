<div align="center">

<img src="rim_coffee/docs/img/logo.png" alt="Logo de Rim Coffee" width="130">

# Rim Coffee

**El mostrador digital para cafeterías:** menú, mesas, pedidos, cobro y reportes en una tablet o celular.

[![Versión](https://img.shields.io/github/v/release/Ilewelyn/rim-coffee-app?label=versi%C3%B3n&color=237F86&style=for-the-badge)](https://github.com/Ilewelyn/rim-coffee-app/releases/latest)
[![Descargas](https://img.shields.io/github/downloads/Ilewelyn/rim-coffee-app/total?label=descargas&color=E8913F&style=for-the-badge)](https://github.com/Ilewelyn/rim-coffee-app/releases)
[![Android](https://img.shields.io/badge/Android-7.0%2B-173650?style=for-the-badge&logo=android&logoColor=white)](#requisitos)
[![Flutter](https://img.shields.io/badge/Flutter-Material%203-02569B?style=for-the-badge&logo=flutter&logoColor=white)](https://flutter.dev)

<a href="https://github.com/Ilewelyn/rim-coffee-app/releases/latest/download/rim-coffee.apk">
  <img src="rim_coffee/docs/img/boton-descargar.svg" alt="Descargar APK" width="300">
</a>

<sub><a href="MANUAL_DE_USUARIO.md"><b>Manual de usuario</b></a> · <a href="rim_coffee/README.md">Documentación técnica</a> · <a href="rim_coffee/CHANGELOG.md">Cambios</a> · <a href="rim_coffee/docs/privacidad.html">Privacidad</a></sub>

</div>

---

Rim Coffee es una app para cafeterías hecha en **Flutter**. Su primer cliente es **Rimbaud's Coffee**, donde antes las órdenes se tomaban en papel y se perdían. Ahora el cliente pide desde una tablet en su mesa, el personal recibe el pedido al instante, lo prepara y cobra, y el dueño ve sus ventas por día, semana y mes.

Cada persona entra con **su propio rol**:

| Rol | Quién es | Qué hace en la app |
| --- | --- | --- |
| **Cliente** | Quien llega a la cafetería | Ve el menú, arma su pedido y lo envía desde la tablet de su mesa |
| **Administrador** | Personal que atiende | Entrega la tablet, sigue los pedidos, cobra y edita el menú |
| **Beneficiario** | Dueño o encargado | Ve reportes y PDF, da de alta al personal y configura el negocio |

<a id="requisitos"></a>

| | |
| --- | --- |
| **Versión** | 5.3.1 |
| **Requisitos** | Android 7.0 o superior · internet para sincronizar (sin internet también funciona) |
| **Instalación** | Toca **Descargar APK**, abre el archivo y permite *Instalar apps de origen desconocido* si Android lo pide |
| **Código** | Carpeta [`rim_coffee/`](rim_coffee) |

## Interfaces de la app

Capturas tomadas en un celular Android con la app instalada. El paso a paso completo de cada rol está en el [**Manual de usuario**](MANUAL_DE_USUARIO.md).

### Entrar a la app

| Inicio | Iniciar sesión |
| :---: | :---: |
| <img src="rim_coffee/screenshots/general/01-splash.jpg" width="210"> | <img src="rim_coffee/screenshots/general/02-login.jpg" width="210"> |
| Aparece al abrir la app. | Entra con el **correo y contraseña del negocio** o con **Continuar con Google**. Si es tu primera vez, toca **Crear mi negocio**. |

### Administrador (personal que atiende)

| Mesas | Entregar la tablet | Pedido recibido |
| :---: | :---: | :---: |
| <img src="rim_coffee/screenshots/administrador/01-mesas.jpg" width="210"> | <img src="rim_coffee/screenshots/administrador/02-entregar-tablet.jpg" width="210"> | <img src="rim_coffee/screenshots/administrador/03-pedido-recibido.jpg" width="210"> |
| Cada mesa aparece **Libre** u **Ocupada**, con su total. Toca una mesa para atenderla. | En una mesa libre eliges quién atiende y tocas **Entregar la tablet al cliente**. | El pedido llega al instante. Toca **Iniciar preparación**. |

| En preparación | Entregados | Cuenta de la mesa |
| :---: | :---: | :---: |
| <img src="rim_coffee/screenshots/administrador/04-en-preparacion.jpg" width="210"> | <img src="rim_coffee/screenshots/administrador/05-entregados.jpg" width="210"> | <img src="rim_coffee/screenshots/administrador/06-cuenta-mesa.jpg" width="210"> |
| Cuando esté listo, toca **Marcar como listo** y luego **Marcar como entregado**. | Las pestañas separan los pedidos por estado: Activos, Recibidos, En preparación, Listos y Entregados. | Todas las rondas de la mesa y el **total de la cuenta**. Aquí se cobra. |

| Cobrar | Menú y productos | Mi turno |
| :---: | :---: | :---: |
| <img src="rim_coffee/screenshots/administrador/07-cobrar.jpg" width="210"> | <img src="rim_coffee/screenshots/administrador/08-productos.jpg" width="210"> | <img src="rim_coffee/screenshots/administrador/09-mi-turno.jpg" width="210"> |
| **Cobrar (marcar Pagado)** confirma el cobro y libera la mesa. | Edita productos, precios y fotos; el interruptor marca si está **Disponible**. | Tus permisos, el estado de la nube, los recordatorios y el **Panel del beneficiario**. |

### Cliente

| Bienvenida | Menú | Producto | Mi pedido |
| :---: | :---: | :---: | :---: |
| <img src="rim_coffee/screenshots/cliente/01-bienvenida.jpg" width="180"> | <img src="rim_coffee/screenshots/cliente/02-menu.jpg" width="180"> | <img src="rim_coffee/screenshots/cliente/03-producto.jpg" width="180"> | <img src="rim_coffee/screenshots/cliente/04-mi-pedido.jpg" width="180"> |
| Muestra tu mesa. Escribe tu nombre y toca **Ver el menú**. | Busca o filtra por categoría; arriba están **Lo más pedido**. | Elige **tamaño**, **extras** y **cantidad**; el precio cambia al momento. Toca **Agregar**. | Revisa, cambia o quita productos, agrega notas para la cocina y toca **Enviar pedido**. |

Al enviar aparece **"En un momento le entregamos su pedido"**, con **Agregar algo más** (para pedir otra ronda) y **Panel de administrador** (solo el personal, con su código). El cliente no puede salir a otras pantallas.

### Beneficiario (dueño o encargado)

| Código del beneficiario | Inicio | Reportes |
| :---: | :---: | :---: |
| <img src="rim_coffee/screenshots/beneficiario/01-codigo.jpg" width="210"> | <img src="rim_coffee/screenshots/beneficiario/02-inicio.jpg" width="210"> | <img src="rim_coffee/screenshots/beneficiario/03-reportes.jpg" width="210"> |
| El panel siempre pide el **código del beneficiario**. | Ventas de hoy, ticket promedio, mesas ocupadas, ventas de la semana y el producto más popular. | Ventas por **Día, Semana o Mes**; con las flechas y el calendario ves fechas pasadas. |

| Personal y extras | Reporte en PDF | Cerrar sesión |
| :---: | :---: | :---: |
| <img src="rim_coffee/screenshots/beneficiario/04-reportes-personal.jpg" width="210"> | <img src="rim_coffee/screenshots/beneficiario/05-pdf.jpg" width="210"> | <img src="rim_coffee/screenshots/administrador/10-cerrar-sesion.jpg" width="210"> |
| Quién atendió más mesas y quién vendió más. Abajo: **Descargar reporte en PDF** o **Copiar como texto**. | El PDF trae indicadores, gráficas y tablas; se puede guardar, imprimir o compartir. | Cierra la sesión del negocio en ese dispositivo. Los datos se quedan en la nube. |

> Las capturas son de una grabación del 26 de noviembre. En la versión 5.3.1, Reportes además tiene flechas ‹ › y calendario para ver fechas pasadas, y al enviar un pedido el cliente ve "En un momento le entregamos su pedido".

## Cómo está hecho

- **Flutter / Dart** con Material 3.
- **Base de datos local SQLite** en cada dispositivo (funciona sin internet).
- **Nube con Supabase (PostgreSQL)**: el mismo negocio en varios dispositivos, en tiempo real.
- **Seguridad**: códigos cifrados con SHA-256 y sal, y bloqueo de 30 segundos tras 3 intentos.
- **Avisos en el dispositivo**: mesa abierta más de 2 horas y pedido sin iniciar en 15 minutos.
- **GitHub Actions**: revisa el código, corre 20 pruebas, compila la APK en release, la firma y la publica.

Más detalle en la [documentación técnica](rim_coffee/README.md).
