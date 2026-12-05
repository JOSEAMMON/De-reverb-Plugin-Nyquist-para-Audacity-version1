# Changelog

Formato basado en [Keep a Changelog](https://keepachangelog.com/es/1.1.0/),
versionado [SemVer](https://semver.org/lang/es/).

## [1.0.0] — 2026-12-05

### Añadido
- Plugin Nyquist `dereverb.ny` con 5 parámetros:
  - Dereverb amount (0–100 %)
  - Direct release (5–200 ms)
  - Reverb decay (50–5000 ms)
  - Attack (1–50 ms)
  - Floor (−90 a −20 dB)
- Algoritmo de doble envolvente (rápida/lenta) con cociente como ganancia.
- Análisis con pasa-alto a 80 Hz; ganancia aplicada al audio original.
- Soporte mono y estéreo (procesado por canal).
- Cabecera Nyquist `;version 4` compatible con Audacity 3.x y 4.0+.
- Guía de instalación detallada en `docs/instalacion.md`.
- README principal con presets por tipo de material.
- Licencia MIT.

### Limitaciones conocidas
- No es desconvolución inversa; acorta/atenúa la cola.
- Pumping posible en material muy dinámico (mitigar bajando Amount o Reverb decay).
- Procesado por canal (no respeta imagen estéreo correlacionada).
