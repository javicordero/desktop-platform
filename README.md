# desktop-platform

Fuente privada de las piezas compartidas para Linux. Cada aplicación se compila por separado. Sin daemon, sesión especial ni acceso de los usuarios a este repositorio.

| Paquete | Contrato | Consumidores |
|---|---|---|
| `desktop-capture` | Ejecutar en un worker. `with_sources` valida fuente, cursor y selección múltiple, solicita una sesión ScreenCast sin persistencia y cierra al salir. `None` es cancelación, `Err` fallo. Mantener `Input` hasta detener el pipeline. `Frames` sirve muestras RGBA prestadas a resolución física. | Grabador, Capturador |
| `desktop-region` | `Crop` y selector Rune sobre la previsualización, coordenadas relativas, arrastre inverso, dimensiones pares para vídeo y exactas al soltar para imágenes. Rune `a32440d`. El consumidor controla idioma, color, acciones y ventana. | Grabador, Capturador |

Solo `Unavailable` identifica fallos previos a la solicitud de la fuente para los que cabe usar una captura fija. Cancelar o rechazar no lanza un segundo selector.

El portal devuelve ventanas o monitores según sus capacidades y el consentimiento. La región se recorta en el cliente. Ninguna aplicación debe suponer soporte solo por el nombre del escritorio. Grabador decide codificación y audio. Capturador decide recorte, solape, límite, salida y selección de formatos. Para portapapeles usamos `ClipboardOffer` de Rune directamente.

## Mantener

Requiere Rust edición 2024, bibliotecas de desarrollo de Rune, pkg-config y GStreamer 1.0. Las pruebas usan `videotestsrc` y `videoconvert`; el escritorio real necesita `pipewiresrc`, PipeWire y un backend ScreenCast.

```sh
cargo fmt --all --check
cargo clippy --locked --workspace --all-targets -- -D warnings
cargo test --locked --workspace
./sync.sh grabador --check
./sync.sh capturador --check
```

Los repositorios se sitúan al mismo nivel. Para importar una revisión, ejecuta `./sync.sh nombre` con los directorios de destino limpios, revisa el diff y ejecuta las pruebas del consumidor. Cada aplicación versiona las dos copias en `vendor/` y fija su propio Cargo.lock y parches de Rune. Publicar una copia en una aplicación pública hace visible ese código; revisa su alcance antes de hacerlo. El resto del repositorio sigue privado.

## Referencias

- [WayScrollShot, captura](https://github.com/jswysnemc/wayscrollshot/blob/ab15b8a44326b1c20252447ab6b656333d116649/src/capture.rs): separa región y proveedor; sus rutas KWin, GNOME y grim dependen del entorno. Aquí se usa el portal ya integrado en Grabador.
- [Shotori, sesión](https://github.com/shotori-screenshot/shotori/blob/aa1fc73a547570cfe7404d2aff9172d70b9a6d60/src/platform/scroll_capture/session.rs): separar adquisición y ensamblado, evitar colas de imágenes y contar inactividad desde el avance verificado. No necesitamos su backend wlroots.
- [Portal ScreenCast](https://flatpak.github.io/xdg-desktop-portal/docs/doc-org.freedesktop.portal.ScreenCast.html).

## Antes de publicar un consumidor

Con la fuente privada actualizada y las copias confirmadas, ejecuta `./check-release.sh capturador` o `./check-release.sh grabador`. Compara archivos y árboles Git de los dos paquetes e imprime las revisiones verificadas. Si falla, revisa las diferencias antes de sincronizar. Es un paso local previo a la etiqueta o publicación manual; no necesita credenciales en la CI del consumidor.
