# Mantenimiento de desktop-platform

Para las tareas comunes consulta `../mypc/AGENTS.md` · `../mypc/projects/desktop-platform/`. La compilación debe funcionar sin este repositorio privado.

- Lee `README.md` y `../mypc/standards/arquitectura-linux.md`. Comprueba `git status --short --branch` en cada repositorio y sincroniza solo con autorización. Respeta cambios ajenos.
- Solo Linux. Antes de extraer una pieza confirma dos consumidores con el mismo contrato y comprueba Rune y bibliotecas mantenidas. Mantén en cada aplicación sus decisiones de producto. Actualiza el catálogo y los candidatos de la guía.
- Modifica aquí la fuente. Ejecuta `cargo fmt --all --check`, `cargo test --workspace --locked` y `cargo clippy --workspace --locked --all-targets -- -D warnings`. Registra revisiones, pruebas reales y límites.
- Para `rune-updater`, sigue `rune-updater/README.md`: formato, Clippy, pruebas y smoke desde su directorio, y `sync.py --check` con los consumidores explícitos. Su versión y lockfile son independientes.
- Cuando cambien los paquetes de captura, actualiza la versión de ambos paquetes y el lockfile según `README.md`. Ejecuta `./update.sh --apply` para sincronizar, compilar y probar ambos consumidores. Revisa los cambios y completa las pruebas adicionales de cada aplicación según su `AGENTS.md`. Si cambia la lista de archivos o consumidores, adapta los scripts y el catálogo. Las copias deben compilar sin este repositorio.
- Separa los commits de código y documentación. Solo antes de etiquetar o publicar manualmente una versión de un consumidor (no por cada push), ejecuta `./check-release.sh capturador` o `./check-release.sh grabador`. Si falla, detén la publicación. Verifica que la integración pública no depende de credenciales ni de otros repositorios para compilar.
