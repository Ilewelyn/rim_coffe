"""Arma la ficha técnica de la APK compilada (la usa GitHub Actions).

Lee lo que dicen las herramientas de Android sobre la APK ya firmada:
  badging.txt  -> aapt2 dump badging   (nombre, versión, SDK mínimo y objetivo, permisos)
  firma.txt    -> apksigner verify      (esquemas de firma y huellas del certificado)
  sha256.txt   -> sha256sum de la APK
Así la ficha siempre coincide con el archivo que se entrega.
"""
import datetime
import os
import re

ANDROID = {
    21: "5.0", 22: "5.1", 23: "6.0", 24: "7.0", 25: "7.1", 26: "8.0", 27: "8.1",
    28: "9", 29: "10", 30: "11", 31: "12", 32: "12L", 33: "13", 34: "14",
    35: "15", 36: "16", 37: "17",
}

# Por qué la app necesita cada permiso.
JUSTIFICACION = {
    "android.permission.INTERNET":
        "Sincronizar menú, mesas, pedidos y usuarios con la nube (Supabase) entre los "
        "dispositivos del negocio, e iniciar sesión.",
    "android.permission.POST_NOTIFICATIONS":
        "Mostrar los recordatorios del personal: mesa abierta por más de 2 horas y pedido "
        "que no se ha empezado a preparar.",
    "android.permission.RECEIVE_BOOT_COMPLETED":
        "Volver a programar esos recordatorios después de que se reinicia el dispositivo "
        "(si no, se perderían).",
    "android.permission.VIBRATE":
        "Vibrar al mostrar un recordatorio (lo declara la librería de notificaciones).",
    "android.permission.ACCESS_NETWORK_STATE":
        "Saber si hay conexión antes de sincronizar con la nube (lo declara una librería).",
    "android.permission.WAKE_LOCK":
        "Entregar a tiempo un recordatorio programado (lo declara la librería de notificaciones).",
}


def leer(nombre):
    return open(nombre, encoding="utf-8").read() if os.path.exists(nombre) else ""


def android(api):
    if not api or not str(api).isdigit():
        return "?"
    return f"API {api} (Android {ANDROID.get(int(api), '?')})"


badging = leer("badging.txt")
firma = leer("firma.txt")
sha256 = leer("sha256.txt").strip()


def campo(patron, texto=badging):
    m = re.search(patron, texto)
    return m.group(1) if m else "?"


paquete = campo(r"package: name='([^']+)'")
version = campo(r"versionName='([^']+)'")
codigo = campo(r"versionCode='([^']+)'")
nombre = campo(r"application-label:'([^']+)'")
minimo = campo(r"(?:^|\n)(?:minSdkVersion|sdkVersion):'(\d+)'")
objetivo = campo(r"targetSdkVersion:'(\d+)'")
if minimo == "?":
    # Algunas versiones de aapt2 solo lo ponen en la línea "package:".
    minimo = campo(r"minSdkVersion='(\d+)'")
permisos = sorted(set(re.findall(r"uses-permission: name='([^']+)'", badging)))

dn = campo(r"certificate DN: (.+)", firma)
cert_sha256 = campo(r"certificate SHA-256 digest: ([0-9a-fA-F]+)", firma)
cert_sha1 = campo(r"certificate SHA-1 digest: ([0-9a-fA-F]+)", firma)
esquemas = [f"v{n}" for n in ("1", "2", "3", "3.1", "4")
            if re.search(rf"Verified using v{re.escape(n)} scheme[^:]*: true", firma)]
de_release = os.environ.get("FIRMA") == "release"

zona = datetime.timezone(datetime.timedelta(hours=-6))
fecha = datetime.datetime.now(zona).strftime("%Y-%m-%d %H:%M (hora del centro de México)")


def pares(hexa):
    return ":".join(hexa[i:i + 2] for i in range(0, len(hexa), 2)).upper() if hexa != "?" else "?"


print(f"""# Ficha técnica: {nombre}

| Dato | Valor |
|---|---|
| Nombre de la app | {nombre} |
| Paquete (applicationId) | `{paquete}` |
| Versión | {version} (código de versión {codigo}) |
| Fecha de compilación | {fecha} |
| Tipo de compilación | Release (`flutter build apk --release`) |
| Android mínimo (minSdk) | {android(minimo)} |
| Android objetivo (targetSdk) | {android(objetivo)} |
| SHA-256 del archivo APK | `{sha256}` |

## Firma

| Dato | Valor |
|---|---|
| Keystore | {"Keystore de release propio `rim-coffee-release.jks` (alias `rimcoffee`), guardado como secreto del repositorio" if de_release else "**Llave de PRUEBA** (falta el secreto KEYSTORE_BASE64): no entregar esta APK"} |
| Certificado | {dn} |
| Esquemas de firma verificados | {", ".join(esquemas) or "?"} |
| SHA-256 del certificado | `{pares(cert_sha256)}` |
| SHA-1 del certificado | `{pares(cert_sha1)}` |

Para comprobar la firma de este archivo:

```
apksigner verify --print-certs rim-coffee.apk
```

El SHA-256 del certificado debe ser igual al de esta tabla.

## Permisos declarados

| Permiso | Para qué se usa |
|---|---|""")
for p in permisos:
    if p.endswith(".DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION"):
        texto = ("Permiso interno que agrega Android automáticamente para proteger los "
                 "receptores de la propia app; ninguna otra app lo puede usar.")
    else:
        texto = JUSTIFICACION.get(p, "Lo agrega una librería; revisar.")
    print(f"| `{p}` | {texto} |")
print("""
La app **no** pide ubicación, cámara, micrófono, contactos, SMS, llamadas, almacenamiento
ni accesibilidad.""")
