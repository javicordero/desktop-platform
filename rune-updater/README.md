# Rune Updater

Motor de actualización de ejecutables Linux. Cada aplicación incorpora su copia
de `vendor/rune-updater` y expande las macros con su propia revisión de Rune.
El paquete conserva versión, pruebas y Cargo.lock independientes de los paquetes
de captura. No requiere GStreamer ni el workspace padre.

## Desarrollo

Desde `desktop-platform/rune-updater`, con los consumidores junto a
`desktop-platform`. Indica uno o varios nombres de directorio explícitos:

```sh
cargo fmt --check
cargo clippy --locked --all-targets -- -D warnings
cargo test --locked
bash smoke.sh
python3 sync.py --check capturador
```

`smoke.sh` usa Linux, Python 3.11+, OpenSSL 3, una clave efímera y un HOME
temporal. Arranca procesos reales de prueba, fuerza un fallo antes de confirmar
la ventana y compara el ejecutable restaurado y el que se instala con éxito.
No usa el servidor de producción. Para trasladar cambios usa `python3 sync.py capturador`, revisa las diferencias y prueba las
aplicaciones. No edites las copias a mano. Si cambia Cargo.toml, actualiza cada
Cargo.lock con Cargo y comprueba que no se muevan los pines de Rune.

## Contrato de la aplicación

1. Añadir la dependencia de ruta del binario o su crate de presentación.
2. Antes de interpretar argumentos, salir si `rune_updater::entry("nombre",
   env!("CARGO_PKG_VERSION"))` devuelve `true`. El nombre es el ejecutable
   sin extensión. El helper usa el mismo código y no abre la interfaz.
3. Envolver `App` con `rune_updater::attach!(app)`. Si hay hooks previos,
   integrar `start` dentro de `on_ready` y `on_quit` en la salida existente;
   no sobrescribirlos. `rune_updater::watch_boot!(app)` confirma el primer frame dibujado en un reinicio supervisado. `start` recibe un cierre
   que usa `AppHandle::update` para redibujar al cambiar de estado.
4. Insertar `rune_updater::pill!` en la cabecera (primer argumento `on_press_tx` con Rune `a32440d`, `on_press` con `037b027`, `3c6fb2a`, `45c195d` y `e13b774`); comprobar el estado de trabajo
   también al pulsar y solicitar el cierre normal solo si `restart()` tiene
   éxito. En una terminal programar la instalación al salir, sin matar la PTY.
   En ventanas con documentos, lotes u operaciones pendientes impedir reinicios.
5. Conservar en el desinstalador la limpieza de los nombres propios del
   directorio `.<nombre>-updates` junto al ejecutable. No seguir enlaces.
6. Los ajustes pueden usar `status` y `request(Action::...)`. También se admite
   `nombre --rune-update check|auto|manual|on-quit|no-on-quit`. `check` prepara
   el archivo para la siguiente apertura; `manual` desactiva búsquedas automáticas.

## Distribución

Si también usas los paquetes de captura, sigue la [comprobación de lanzamiento](../README.md#antes-de-publicar-un-consumidor) correspondiente.

Cada producto necesita su propia clave Ed25519 y una URL HTTPS pública de
distribución. No incluir tokens de repositorios privados. No habilitar un
canal privado sin un plan de distribución autorizado. No versionar claves
privadas. En una compilación de distribución se fijan **al compilar**:

- `RUNE_UPDATE_KEY`: 32 bytes de clave pública Ed25519 como 64 caracteres hex.
- `RUNE_UPDATE_FEED`: URL base sin el nombre de archivo. Ejemplo para un repo
  público: `https://github.com/ORG/REPO/releases/latest/download`.

La versión estable del paquete y la del binario deben coincidir. Publicar
juntos los dos archivos que genera este comando, sustituyendo las variables:

```sh
python3 sign.py "$app-linux-x86_64" "$version" "$binario" dist --key "$clave_privada"
```

El destino usa los valores `OS` y `ARCH` de Rust. El sobre `.update` contiene
64 bytes de firma Ed25519 y cuatro líneas UTF-8 con LF final: destino,
versión SemVer estable, bytes y SHA-256 del `.bin`. La firma cubre las cuatro
líneas. Tamaño máximo del binario: 512 MiB. No se instala una versión inferior
o igual. Los cambios de recursos externos, plugins, dependencias de sistema o
instalador exigen una instalación completa. No firmar parches incompatibles.

Solo se gestionan ejecutables sueltos del usuario en `~/.local/bin`,
`~/.local/lib/<nombre>` o `%LOCALAPPDATA%\Programs\<nombre>`. Las compilaciones
sin clave/canal y las rutas de gestores de paquetes no se autoactualizan.
El flujo no modifica el gestor de paquetes, no requiere servicio y no recolecta
telemetría. Cada arranque gestionado espera 10 s tras `on_ready`; después vuelve
a comprobar cada seis horas si falta una descarga lista. Se puede usar sin red.

Se verifica antes de anunciar y antes de sustituir. El supervisor es una copia
del host instalado. Espera al cierre de las instancias, conserva el anterior,
sustituye por renombrado y, si se pidió reiniciar, espera hasta 20 s la señal de
la nueva ventana. Ante fallo de arranque restaura y abre el anterior. Instalar
al salir **no abre la aplicación** y no comprueba el primer frame. No migra
datos de usuario ni implementa deltas, AppImage o firma Authenticode.

Referencia técnica: `anomalyco/opencode-rune` en `359bfb671b6a`,
`features/updater`. El protocolo y la implementación son propios.
