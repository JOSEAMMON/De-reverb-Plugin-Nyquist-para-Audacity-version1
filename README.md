# 🎚️ De-reverb — Plugin Nyquist para Audacity

![License](https://img.shields.io/badge/license-MIT-blue.svg)
![Audacity](https://img.shields.io/badge/Audacity-3.x%20%7C%204.0%2B-green.svg)
![Language](https://img.shields.io/badge/language-Nyquist%20%2F%20Lisp-orange.svg)
![Platform](https://img.shields.io/badge/platform-Win%20%7C%20macOS%20%7C%20Linux-lightgrey.svg)
![Version](https://img.shields.io/badge/version-1.0.0-brightgreen.svg)

> Plugin para **reducir o quitar la reverb** de una pista de audio en Audacity.
> Sin compilar, sin dependencias externas: un solo archivo `.ny` que se instala
> copiándolo a la carpeta de plugins.

**English?** This README is in Spanish. The plugin UI labels and parameters are
in English. See [`docs/instalacion.md`](docs/instalacion.md) for the full guide.

---

## ✨ Características

- **Un solo archivo** (`dereverb.ny`) — sin compilación, sin VST, sin DLL.
- **Funciona en Audacity 3.x y 4.0+** (Nyquist es formato soportado en ambas).
- **5 parámetros ajustables** con preview en tiempo real.
- **Procesa mono y estéreo** (cada canal de forma independiente).
- **No toca el directo**: solo atenúa la cola reverberante.
- **Graves preservados**: el análisis filtra sub-bajos pero la ganancia se
  aplica al audio original.
- **Licencia MIT**: úsalo, modifícalo, compártelo.

---

## 🔄 Compatibilidad

| Versión de Audacity | Compatible | Notas |
|---|:---:|---|
| **3.x** | ✅ | Cabecera Nyquist `;version 4`. |
| **4.0+** (salida 3-sep-2026, Qt rebuild) | ✅ | Nyquist sigue siendo formato soportado. LADSPA, VAMP y MIDI tracks ya no existen en 4.0, pero no afecta a este plugin. |
| Windows / macOS / Linux | ✅ | Nyquist es multiplataforma. |

---

## 📦 Instalación rápida

### Método A — Instalador nativo (recomendado)

1. Abre **Audacity**.
2. Ve a **Tools → Nyquist Plug-in Installer…**
3. **Browse** → selecciona `dereverb.ny` → **Apply** → **OK**.
4. Reinicia Audacity si no aparece de inmediato.
5. Aparece en **Effect → De-reverb**.

### Método B — Copia manual

Copia `dereverb.ny` a la carpeta de plugins de usuario:

| SO | Ruta |
|---|---|
| **Windows** | `%APPDATA%\audacity\Plug-Ins\` (Win+R → escribe `%APPDATA%\audacity`) |
| **macOS** | `~/Library/Application Support/audacity/Plug-Ins/` |
| **Linux** | `~/.local/share/audacity/Plug-Ins/` |

Después: **Tools → Plugin Manager → Manage Plug-ins…** y activa **De-reverb**.

> Guía detallada paso a paso con capturas conceptuales y troubleshooting en
> [`docs/instalacion.md`](docs/instalacion.md).

---

## 🎛️ Parámetros

| Parámetro | Rango | Defecto | Qué hace |
|---|---|:---:|---|
| **Dereverb amount** | 0–100 % | 60 | Cuánta reducción. 0 = sin cambio, 100 = máxima (ganancia mínima ≈ 0.05). |
| **Direct release** | 5–200 ms | 50 | Lo rápido que cae la envolvente del directo. Más corto = más agresivo. |
| **Reverb decay** | 50–5000 ms | 500 | **La clave.** Ventana de supresión de la cola. Ponlo parejo o algo más largo que el T60 real de tu reverb. |
| **Attack** | 1–50 ms | 5 | Tiempo de subida. Corto preserva transitorios; largo suaviza. |
| **Floor** | −90 a −20 dB | −60 | Umbral por debajo del cual no procesa (evita amplificar ruido de fondo). |

### Presets recomendados por material

| Material | Amount | Direct release | Reverb decay | Attack |
|---|:---:|:---:|:---:|:---:|
| Voz hablada (podcast) | 70 % | 40 ms | 400 ms | 5 ms |
| Voz cantada | 50 % | 60 ms | 600 ms | 8 ms |
| Batería / percusión | 60 % | 30 ms | 300 ms | 3 ms |
| Instrumento melódico | 45 % | 80 ms | 800 ms | 8 ms |
| Mezcla completa masterizada | 30 % | 100 ms | 1200 ms | 10 ms |
| Sala grande / hall | 70 % | 60 ms | 2000 ms | 8 ms |
| Plate / room corta | 60 % | 40 ms | 300 ms | 5 ms |

---

## 🚀 Uso

1. Importa o graba tu audio en Audacity.
2. Selecciona la región a tratar (`Ctrl+A` para toda la pista).
3. **Effect → De-reverb**.
4. Ajusta parámetros y pulsa **Preview** para escuchar antes de aplicar.
5. **OK** para procesar.

> **Consejo A/B:** duplica la pista antes (`Ctrl+D`), aplica el efecto solo a
> la copia y compara original vs. procesado subiendo/bajando el volumen de cada
> una. Así evalúas la reducción sin perder la referencia.

---

## 🔧 Cómo funciona

El plugin calcula **dos envolventes** del audio rectificado con la función
`follow` de Nyquist:

- **Envolvente rápida** (release corto ≈ *Direct release*) → sigue al sonido directo.
- **Envolvente lenta** (release largo ≈ *Reverb decay*) → sigue al directo **y** a la cola.

Ambas comparten el mismo *attack*, así que durante el sonido directo valen lo
mismo y el cociente `rápida / lenta ≈ 1` → **no se atenúa nada**. Cuando el
directo para, la rápida cae en milisegundos mientras la lenta sigue decayendo
durante la cola → el cociente cae hacia 0 → **se atenúa la cola**.

```
ganancia = 1 − amount · (1 − min(1, rápida / lenta))
```

El análisis se hace sobre una versión filtrada **pasa-alto a 80 Hz** (para que
el subgrave y la DC no falseen las envolventes), pero la ganancia se aplica al
audio **original**, así que no se pierden graves.

---

## ⚠️ Limitaciones (honestas)

1. **No es desconvolución inversa.** No puede reconstruir detalle borrado por
   la reverb; acorta y atenúa la cola, que es lo que hacen la mayoría de
   herramientas "dereverb" comerciales en tiempo real.
2. **Pumping en material muy dinámico.** Si tras una nota fuerte viene una muy
   floja, esta puede quedar atenuada unos instantes. Solución: baja *Amount* o
   acorta *Reverb decay*.
3. **Cola muy larga (> 3 s).** Sube *Reverb decay* a 3000–5000 ms y baja
   *Amount* a 40–50 % para evitar artefactos.
4. **Estéreo por canal.** Cada canal se procesa independiente. En imagen
   estéreo muy asimétrica puede notarse leve desbalance; baja *Amount* si pasa.

¿Necesitas algo más agresivo (desconvolución con IR conocida, STFT con
sustracción espectral)? Abre un issue y lo valoramos como plugin LV2 en C.

---

## 📁 Estructura del repositorio

```
audacity-dereverb/
├── README.md              ← este archivo
├── LICENSE                ← MIT
├── .gitignore
├── CHANGELOG.md
├── dereverb.ny            ← EL PLUGIN (único archivo a instalar)
└── docs/
    └── instalacion.md     ← guía detallada de instalación y troubleshooting
```

Para instalar solo necesitas `dereverb.ny`. El resto es documentación.

---

## 🛠️ Desarrollo

El plugin está escrito en **Nyquist** (un dialecto de Lisp embebido en
Audacity). No hay build step. Para modificarlo:

1. Edita `dereverb.ny` con cualquier editor de texto.
2. La cabecera (`;nyquist plug-in`, `;control ...`) define la UI.
3. El cuerpo Lisp implementa el procesado.
4. Recarga el plugin en Audacity (reinicia o reinstala) para probar cambios.

Referencia de la API usada (manual de Nyquist):

- `follow(sound, floor, risetime, falltime, lookahead)` — seguidor de envolvente.
- `hp(sound, cutoff)` — filtro pasa-alto Butterworth 1.er orden.
- `s-abs`, `s-max`, `s-min`, `recip`, `mult`, `diff`, `db-to-linear` — operaciones
  sobre sounds.

---

## 🤝 Contribuir

Pull requests bienvenidas. Áreas donde se puede mejorar:

- Presets adicionales (instrumentos específicos).
- Tests con audio de referencia y mediciones de reducción.
- Traducción del README a otros idiomas.
- Versión LV2 en C con STFT para mayor calidad.

Abre un issue antes de un PR grande para coordinar dirección.

---

## 📝 Changelog

Ver [`CHANGELOG.md`](CHANGELOG.md).

## 📄 Licencia

MIT — ver [`LICENSE`](LICENSE).

Copyright (c) 2026 — reemplaza esta línea con tu nombre/usuario de GitHub
al hacer fork. Ver `LICENSE` para el texto completo.
