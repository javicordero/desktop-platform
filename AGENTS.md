# Mantenimiento de desktop-platform

- Lee `README.md` y `../rune-desktop-guidelines/arquitectura-linux.md`. Comprueba `git status --short --branch` en cada repositorio y sincroniza con `git pull --ff-only` si está limpio. Respeta cambios ajenos.
- Solo Linux. Antes de extraer una pieza confirma dos consumidores con el mismo contrato y comprueba Rune y bibliotecas mantenidas. Mantén en cada aplicación sus decisiones de producto. Actualiza el catálogo y los candidatos de la guía.
- Modifica aquí la fuente. Ejecuta `cargo fmt --all --check`, `cargo test --workspace --locked` y `cargo clippy --workspace --locked --all-targets -- -D warnings`. Registra revisiones, pruebas reales y límites.
- Actualiza la versión de ambos paquetes y el lockfile según `README.md`. Ejecuta `./update.sh --apply` para sincronizar, compilar y probar ambos consumidores. Revisa los cambios, comprueba con `--check` y ejecuta las pruebas de cada aplicación según su propio `AGENTS.md`. Si cambia la lista de archivos o consumidores, adapta los scripts y el catálogo. Las copias deben compilar sin este repositorio.
- Separa los commits de código y documentación. Antes de etiquetar o publicar cada consumidor ejecuta `./check-release.sh capturador` o `./check-release.sh grabador`. Si falla, detén la publicación. Verifica que la integración pública no depende de credenciales ni de otros repositorios para compilar.
