"""Ajustes del proyecto Android después de "flutter create" (los usa GitHub Actions).

- Nombre visible "Rim Coffee" y permisos (internet, notificaciones, reinicio).
- Receptores para que los recordatorios programados sobrevivan a reinicios.
- Desugaring de Java (lo pide flutter_local_notifications).
- Sin "lintVital" en release (falla por un error de la herramienta).
- Firma de release con el keystore propio (android/key.properties).
- Versiones de Android fijas: mínima 24 (Android 7.0) y objetivo 36 (Android 16).
- Revisión de servicios de Google (para ocultar "Continuar con Google" en Huawei).
"""
import glob
import os
import re

SDK_MINIMO = 24
SDK_OBJETIVO = 36

MANIFEST = "android/app/src/main/AndroidManifest.xml"
PERMISOS = [
    "android.permission.INTERNET",
    "android.permission.POST_NOTIFICATIONS",
    "android.permission.RECEIVE_BOOT_COMPLETED",
]
RECEPTORES = """
        <receiver android:exported="false" android:name="com.dexterous.flutterlocalnotifications.ScheduledNotificationReceiver" />
        <receiver android:exported="false" android:name="com.dexterous.flutterlocalnotifications.ScheduledNotificationBootReceiver">
            <intent-filter>
                <action android:name="android.intent.action.BOOT_COMPLETED"/>
                <action android:name="android.intent.action.MY_PACKAGE_REPLACED"/>
                <action android:name="android.intent.action.QUICKBOOT_POWERON" />
                <action android:name="com.htc.intent.action.QUICKBOOT_POWERON"/>
            </intent-filter>
        </receiver>
"""

m = open(MANIFEST, encoding="utf-8").read()
m = m.replace('android:label="rim_coffee"', 'android:label="Rim Coffee"')
for permiso in PERMISOS:
    if permiso not in m:
        m = m.replace("<application", f'<uses-permission android:name="{permiso}"/>\n    <application', 1)
if "ScheduledNotificationReceiver" not in m:
    m = m.replace("</application>", RECEPTORES + "    </application>", 1)
# Permite preguntar si el celular tiene los servicios de Google (Android 11+).
if "com.google.android.gms" not in m:
    if "<queries>" in m:
        m = m.replace("<queries>", '<queries>\n        <package android:name="com.google.android.gms"/>', 1)
    else:
        m = m.replace("</manifest>", '    <queries>\n        <package android:name="com.google.android.gms"/>\n    </queries>\n</manifest>', 1)
open(MANIFEST, "w", encoding="utf-8").write(m)

kts = os.path.exists("android/app/build.gradle.kts")
app = "android/app/build.gradle.kts" if kts else "android/app/build.gradle"
g = open(app, encoding="utf-8").read()
if "CoreLibraryDesugaring" not in g:
    activar = "isCoreLibraryDesugaringEnabled = true" if kts else "coreLibraryDesugaringEnabled true"
    g = g.replace("compileOptions {", "compileOptions {\n        " + activar, 1)
    dep = ('coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")' if kts
           else "coreLibraryDesugaring 'com.android.tools:desugar_jdk_libs:2.1.4'")
    g += "\ndependencies {\n    " + dep + "\n}\n"

# Versiones de Android.
g = re.sub(r"minSdk\s*=\s*flutter\.minSdkVersion", f"minSdk = {SDK_MINIMO}", g)
g = re.sub(r"targetSdk\s*=\s*flutter\.targetSdkVersion", f"targetSdk = {SDK_OBJETIVO}", g)
g = re.sub(r"compileSdk\s*=\s*flutter\.compileSdkVersion",
           f"compileSdk = maxOf(flutter.compileSdkVersion, {SDK_OBJETIVO})", g)

# Firma de release: lee android/key.properties (lo escribe GitHub Actions con
# el keystore guardado como secreto). Sin ese archivo se usa la llave debug.
if kts and "firmaRelease" not in g:
    g = "import java.util.Properties\n\n" + g
    g = g.replace("android {", """val firmaRelease = Properties().apply {
    val archivo = rootProject.file("key.properties")
    if (archivo.exists()) archivo.inputStream().use { load(it) }
}

android {
    signingConfigs {
        create("release") {
            keyAlias = firmaRelease.getProperty("keyAlias")
            keyPassword = firmaRelease.getProperty("keyPassword")
            storeFile = firmaRelease.getProperty("storeFile")?.let { file(it) }
            storePassword = firmaRelease.getProperty("storePassword")
        }
    }
""", 1)
    g = g.replace('signingConfig = signingConfigs.getByName("debug")',
                  'signingConfig = if (firmaRelease.isEmpty()) signingConfigs.getByName("debug") '
                  'else signingConfigs.getByName("release")', 1)
    if "firmaRelease.isEmpty()" not in g:
        raise SystemExit("No se encontró la firma debug en " + app)
for clave in (f"minSdk = {SDK_MINIMO}", f"targetSdk = {SDK_OBJETIVO}"):
    if clave not in g:
        raise SystemExit(f"No se pudo fijar '{clave}' en {app}")
open(app, "w", encoding="utf-8").write(g)

# MainActivity con el canal que revisa los servicios de Google.
actividades = glob.glob("android/app/src/main/kotlin/**/MainActivity.kt", recursive=True)
if actividades:
    ruta = actividades[0]
    paquete = re.search(r"^package\s+([\w.]+)", open(ruta, encoding="utf-8").read(), re.M).group(1)
    open(ruta, "w", encoding="utf-8").write(f"""package {paquete}

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {{
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {{
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "rim_coffee/dispositivo")
            .setMethodCallHandler {{ llamada, resultado ->
                if (llamada.method == "tieneServiciosGoogle") {{
                    val hay = try {{
                        packageManager.getPackageInfo("com.google.android.gms", 0)
                        true
                    }} catch (e: Exception) {{
                        false
                    }}
                    resultado.success(hay)
                }} else {{
                    resultado.notImplemented()
                }}
            }}
    }}
}}
""")
else:
    raise SystemExit("No se encontró MainActivity.kt")

raiz = "android/build.gradle.kts" if os.path.exists("android/build.gradle.kts") else "android/build.gradle"
r = open(raiz, encoding="utf-8").read()
if "lintVital" not in r:
    r += open("tool/desactivar_lint.gradle.txt", encoding="utf-8").read()
open(raiz, "w", encoding="utf-8").write(r)
print("Android listo:", app)
