# desktop-platform

Componentes públicos de escritorio para Linux. Cada aplicación se compila de forma independiente con sus copias locales.

| Paquete | Contrato | Consumidores |
|---|---|---|
| `desktop-capture` | Ejecutar en un worker. `with_sources` valida fuente, cursor y selección múltiple, solicita una sesión ScreenCast sin persistencia y cierra al salir. `None` es cancelación, `Err` fallo. Mantener `Input` hasta detener el pipeline. `Frames` sirve muestras RGBA prestadas a resolución física. Desde 0.3.0, `poll_for` acepta la espera del consumidor; `poll` conserva 50 ms. | Grabador, Capturador |
| `desktop-region` | `Crop` y selector Rune sobre la previsualización, coordenadas relativas, arrastre inverso, dimensiones pares para vídeo y exactas al soltar para imágenes. Rune `a32440d`. El consumidor controla idioma, color, acciones y ventana. | Grabador, Capturador |

Solo `Unavailable` identifica fallos previos a la solicitud de la fuente para los que cabe usar una captura fija. Cancelar o rechazar no lanza un segundo selector.

El portal devuelve ventanas o monitores según sus capacidades y el consentimiento. La región se recorta en el cliente. Ninguna aplicación debe suponer soporte solo por el nombre del escritorio. Grabador decide codificación y audio. Capturador decide recorte, solape, límite, salida y selección de formatos. Para portapapeles usamos `ClipboardOffer` de Rune directamente.

## Actualizador independiente

[`rune-updater`](rune-updater/README.md) verifica e instala actualizaciones firmadas. Tiene su propio lockfile y ciclo de versiones fuera del workspace de captura. Para comparar una copia usa `python3 rune-updater/sync.py --check capturador`. Los controles de captura no sincronizan el actualizador.

## Licencia

[MIT](LICENSE). Cada paquete de captura conserva su aviso en `LICENSE`, también al copiarlo a `vendor/`.

## Mantener

Requiere Rust edición 2024, bibliotecas de desarrollo de Rune, pkg-config y GStreamer 1.0. Las pruebas usan `videotestsrc` y `videoconvert`; el escritorio real necesita `pipewiresrc`, PipeWire y un backend ScreenCast.

```sh
cargo fmt --all --check
cargo clippy --locked --workspace --all-targets -- -D warnings
cargo test --locked --workspace
```

## Versiones y actualizaciones

Los dos paquetes de captura avanzan juntos. `v0.2.1` incorpora la licencia MIT y sincroniza los avisos. `v0.2.0` añade diagnóstico sin abrir el diálogo de permisos, comprobación compartida de complementos y un contorno de selección que contrasta con el acento. Antes de 1.0, sube el segundo número para cambios de contrato y el tercero para correcciones compatibles. Versiona ambos manifiestos y `Cargo.lock`, prueba las copias y etiqueta el commit validado. La etiqueta de la plataforma no publica una versión de las aplicaciones.

Ejecuta `capturador --desktop-capabilities` o `grabador --desktop-capabilities` en Linux. El diagnóstico consulta las propiedades de ScreenCast con un límite de cinco segundos, sin solicitar una sesión, y comprueba los complementos que requiere cada consumidor para vídeo. `supports` filtra fuentes y cursores; no garantiza permisos, dos pantallas disponibles ni entrega de datos. El audio opcional se valida al solicitarlo. Como en [OBS](https://github.com/obsproject/obs-studio/blob/master/plugins/linux-pipewire/screencast-portal.c), se usa la información del portal en lugar del nombre del escritorio.

### Validación cruzada

Coloca los repositorios al mismo nivel. Para validar solo [Capturador](https://github.com/javicordero/capturador), añade `capturador` al comando. Sin argumento se incluyen Capturador y Grabador; para las pruebas de este último se necesitan también `videorate`, `matroskamux` y `x264enc`.

```sh
./update.sh --check  # Detectar diferencias. Si coincide, compilar y probar.
./update.sh --apply  # Preparar las copias desactualizadas, compilar y probar.
```

El script comprueba la plataforma y revisa los destinos antes de escribir. Solo sincroniza manifiestos, `LICENSE`, `src/lib.rs` y las versiones de las dependencias locales del lockfile. Una modificación de dependencias transitivas requiere revisión manual si Cargo rechaza `--locked`. Cada aplicación mantiene sus parches de Rune. Si una prueba falla, quedan los cambios para inspeccionar; el script no confirma ni publica. Para una sola copia sin pruebas, usa `./sync.sh capturador` o `./sync.sh grabador`.

En pushes a `main` y solicitudes de cambios, GitHub Actions aplica el candidato a un checkout temporal de Capturador y ejecuta la validación. Las pruebas cruzadas completas se ejecutan localmente con ambos repositorios.

## Referencias

- [WayScrollShot, captura](https://github.com/jswysnemc/wayscrollshot/blob/ab15b8a44326b1c20252447ab6b656333d116649/src/capture.rs): separa región y proveedor; sus rutas KWin, GNOME y grim dependen del entorno. Aquí se usa el portal ya integrado en Grabador.
- [Shotori, sesión](https://github.com/shotori-screenshot/shotori/blob/aa1fc73a547570cfe7404d2aff9172d70b9a6d60/src/platform/scroll_capture/session.rs): separar adquisición y ensamblado, evitar colas de imágenes y contar inactividad desde el avance verificado. No necesitamos su backend wlroots.
- [Portal ScreenCast](https://flatpak.github.io/xdg-desktop-portal/docs/doc-org.freedesktop.portal.ScreenCast.html).

## Antes de publicar un consumidor

`check-release.sh` comprueba las copias de los paquetes. Después, cada aplicación valida sus flujos esenciales con el candidato real en los dos equipos de referencia antes de una estable. En captura, comprueba que el usuario puede seleccionar una fuente y que el consumidor recibe fotogramas útiles; detectar el portal no demuestra ese recorrido.

Para los consumidores de captura, con la fuente pública actualizada y las copias confirmadas, ejecuta `./check-release.sh capturador` o `./check-release.sh grabador`. Compara archivos y árboles Git de los dos paquetes e imprime las revisiones verificadas. Si coincide, no ejecutes `update.sh`. Si la copia está desactualizada y limpia, ejecuta `./update.sh --apply capturador` o `./update.sh --apply grabador` solo para el consumidor afectado. Revisa, confirma y repite la comprobación antes de publicar. Ante otros fallos, detén la publicación y revisa la causa. El flujo de publicación de cada aplicación repite esta comprobación contra `main` antes de compilar y firmar. Si la fuente no se puede consultar o hay diferencias, el flujo se detiene. Los pushes ordinarios de las aplicaciones no ejecutan este control.
