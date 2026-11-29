# Fase 01 — baseline y contrato de calidad

Base de recuperación: f1482100130997a2e2ae59cb6e4dda87701c03e8 (Fase 10.2).
Rama de respaldo: backup/fase-10-2-base. No reescribir ni borrar esa referencia.

## Contratos protegidos
- Siete pisos y guardianes; cinco sellos originales y tres rutas.
- Multitouch independiente, mapa ampliable, controles editables, corazones azules.
- Tiendas, cofres, botín, pedestales, pactos, eventos y secretos; objetos y sinergias.
- Sistema de progreso histórico, desbloqueos, música de exploración y de guardianes. Los datos de la instalación antigua permanecen en esa aplicación.
- Identidad Android nueva: com.loloscarprr.bindingofismael.next, arm64-v8a, versión creciente y certificado permanente fijado. La instalación anterior mantiene su identidad original.

## Puertas de calidad
1. Importación headless sin errores.
2. Suite existente tests/ci_smoke.gd sin regresiones.
3. Suite tests/ci_baseline.gd: 280 mapas generados, conectividad pública, jefe alcanzable, sellos, economía y estado de cofres/botín. La semilla se registra al fallar, pero aún no permite reproducir exactamente la generación; se corregirá en una fase posterior.
4. Exportación Android con el certificado fijado y verificación del APK.
5. Prueba manual en Redmi 12 5G: instalar junto a la versión anterior; comprobar que la anterior conserva su historial, verificar controles y futuras actualizaciones de Next; iniciar partida, mantener ambos sticks y abrir mapa; entrar y regresar de una sala; abrir cofre y regresar; derrotar guardián, verificar música y avanzar piso; suspender/reanudar. Registrar FPS, tiempos de transición y errores. No declarar superada sin evidencia.

Comandos locales (Godot 4.3):
```sh
godot --headless --editor --quit
godot --headless --path . --script res://tests/ci_smoke.gd
godot --headless --path . --script res://tests/ci_baseline.gd
```

## Firma y distribución

La clave anterior no se encontró en el caché ni en secretos del repositorio. Se autorizó una identidad Android independiente para conservar instalada la versión previa. No se migran automáticamente los datos de una aplicación a otra. No desinstalar la original.

La clave permanente nueva se genera fuera de GitHub; se conserva un respaldo privado de su JKS y contraseña. Configurar el secreto de repositorio `ISMAEL_SIGNING_BUNDLE` con el contenido íntegro del archivo privado (una línea: contraseña:keystore codificado en Base64). No compartir ese archivo, no añadirlo a Git y no publicar su valor. Base64 no es cifrado. Guardar una copia en almacenamiento cifrado bajo control del propietario.

El workflow utiliza el secreto solo durante la firma y no utiliza caché para la clave. Verifica la huella SHA-256 antes de exportar y sobre el APK final:

`82:55:EF:06:5D:75:7D:33:79:3F:ED:B0:21:5D:1F:B3:EC:F5:B3:8A:4F:8A:CC:30:15:A1:F0:88:09:88:55:D8`

Sin secreto válido o si la huella no coincide, la exportación se detiene. El APK de prueba caduca; un respaldo de Git no incluye los datos del teléfono ni el secreto. Esta firma de desarrollo es permanente para las actualizaciones de la nueva aplicación; una futura distribución por Play Store requerirá configurar su estrategia de firma.

## Criterios de cierre
- CI verde para el commit candidato; ninguna prueba omitida.
- Prueba manual registrada: ambas aplicaciones coexisten; las actualizaciones posteriores de Next deberán conservar sus propios datos.
- No fusionar cambios de gameplay junto a esta fase.
- Mantener main como referencia hasta revisar resultados. Las mejoras de rendimiento y arquitectura se realizan después.
