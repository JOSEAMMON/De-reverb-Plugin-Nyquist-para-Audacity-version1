# De-reverb — Plugin Nyquist para Audacity

Plugin para **quitar (reducir) la reverb** de una pista de audio en Audacity.
Formato: Nyquist (`.ny`) — no hay que compilar nada, solo instalar.

## Versiones compatibles

| Versión de Audacity | Compatible | Notas |
|---|---|---|
| **Audacity 3.x** | ✅ Sí | Probado contra la API Nyquist 3.x; cabecera `;version 4`. |
| **Audacity 4.0+** (salida 3-sep-2026, reescritura Qt) | ✅ Sí | Nyquist sigue siendo formato soportado (junto con VST3, LV2 en Linux, AU en macOS). LADSPA, VAMP y MIDI tracks ya NO existen en Audacity 4, pero eso no afecta a este plugin. |

La instalación y los parámetros son **idénticos** en ambas versiones.

---

## 1. Instalación rápida (recomendada)

1. Abre **Audacity**.
2. Ve al menú **Tools → Nyquist Plug-in Installer…**
   *(en español: Herramientas → Instalador de plugins Nyquist).*
3. Pulsa **Browse** (Examinar) y selecciona el archivo `dereverb.ny`.
4. Pulsa **Apply** (Aplicar).
5. Reinicia Audacity si no aparece de inmediato.

El plugin aparecerá en **Effect → De-reverb**
*(Efecto → De-reverb)*.

## 2. Instalación manual (si el instalador no te funciona)

1. Copia `dereverb.ny` a la carpeta de plugins de usuario de Audacity:
   ```
   C:\Users\<tu_usuario>\AppData\Roaming\audacity\Plug-Ins\
   ```
   *(Si la carpeta `Plug-Ins` no existe, créala. `<tu_usuario>` es tu nombre de
   usuario en Windows. Para abrir la ruta rápido: pulsa `Win+R`, escribe
   `%APPDATA%\audacity` y pulsa Enter.)*
2. Abre Audacity.
3. Ve a **Tools → Plug-in Manager → Manage Plug-ins…** y asegúrate de que
   **De-reverb** está marcado como *Enabled* (Activado).
4. El efecto aparece en **Effect → De-reverb**.

---

## 3. Cómo se usa

1. Importa o graba tu audio en Audacity.
2. Selecciona la región a tratar (o la pista entera con `Ctrl+A`).
3. **Effect → De-reverb**.
4. Ajusta los parámetros (ver abajo) y pulsa **Preview** para escuchar antes
   de aplicar.
5. **OK** para procesar.

> Consejo: duplica la pista antes (`Ctrl+D`) y aplica el efecto solo a la
> copia. Así puedes comparar original vs. procesado y hacer A/B.

---

## 4. Parámetros

| Parámetro | Rango | Por defecto | Qué hace |
|---|---|---|---|
| **Dereverb amount** | 0–100 % | 60 | Cuánta reducción aplicas. 0 = sin cambio, 100 = máxima reducción (la ganancia mínima queda en ~0.05 para no cortar en seco). |
| **Direct release** | 5–200 ms | 50 | Lo rápido que cae la envolvente que sigue al sonido *directo*. Más corto = más agresivo, pero puede volverse nervioso. |
| **Reverb decay** | 50–5000 ms | 500 | **La clave.** Ventana de tiempo durante la cual se suprime la cola. Ponlo parejo o un poco más largo que la reverb real del material (ver tabla abajo). |
| **Attack** | 1–50 ms | 5 | Tiempo de subida. Corto preserva transitorios (percusión, ataques de voz); más largo suaviza pero puede comerse el ataque. |
| **Floor** | −90 a −20 dB | −60 | Nivel por debajo del cual el plugin deja de procesar (no amplifica silencio ni ruido de fondo). Sube el Floor si oyes que se realza el "shhh" de fondo; bájalo si el audio es muy limpio y quieres actuar a niveles bajos. |

### Valores iniciales recomendados según material

| Material | Amount | Direct release | Reverb decay | Attack |
|---|---|---|---|---|
| Voz hablada (podcast, voz en off) | 70 % | 40 ms | 400 ms | 5 ms |
| Voz cantada | 50 % | 60 ms | 600 ms | 8 ms |
| Batería / percusión (caja, bombo) | 60 % | 30 ms | 300 ms | 3 ms |
| Instrumento melódico (guitarra, piano, teclados) | 45 % | 80 ms | 800 ms | 8 ms |
| Mezcla completa (música ya masterizada) | 30 % | 100 ms | 1200 ms | 10 ms |
| Sala grande / hall reverb | 70 % | 60 ms | 2000 ms | 8 ms |
| Plate / room corta | 60 % | 40 ms | 300 ms | 5 ms |

Empieza siempre con la fila que mejor encaje, escucha con Preview y afina.

---

## 5. Cómo funciona (resumen técnico)

El plugin calcula dos envolventes del audio rectificado:

- **Envolvente rápida** (release corto ≈ Direct release) → sigue al sonido directo.
- **Envolvente lenta** (release largo ≈ Reverb decay) → sigue al sonido directo **y** a la cola reverberante.

Ambas comparten el mismo *attack*, así que mientras hay sonido directo ambas
valen lo mismo y el cociente `rápida/lenta ≈ 1` → **no se atenúa nada**.
Cuando el directo para, la envolvente rápida cae en milisegundos mientras la
lenta sigue decayendo durante la cola → el cociente cae hacia 0 → **se atenúa
la cola**. La ganancia aplicada es:

```
gain = 1 − amount · (1 − min(1, rápida/lenta))
```

El análisis se hace sobre una versión filtrada pasa-alto a 80 Hz (para que
el subgraves y la DC no falseen las envolventes), pero la ganancia se aplica
al audio original, así que **no se pierde graves**.

---

## 6. Limitaciones (honestas)

1. **No es desconvolución inversa.** No puede reconstruir detalle que la
   reverb haya borrado; lo que hace es **acortar y atenuar la cola**. Eso es
   lo que hacen la mayoría de herramientas comerciales de "dereverb" en tiempo
   real.
2. **Pumping en material muy dinámico.** Si después de una nota fuerte viene
   una nota muy quieta, esta última puede quedar atenuada unos instantes
   (porque la envolvente lenta aún está alta). Solución: baja *Amount* o
   acorta *Reverb decay*.
3. **Cola muy larga (> 3 s).** Aumenta *Reverb decay* hasta 3000–5000 ms y
   baja *Amount* a 40–50 % para evitar artefactos.
4. **Estéreo linkeado por canal.** Cada canal se procesa de forma
   independiente. Si el material tiene imagen estéreo muy asimétrica puedes
   notar leve desbalance; baja *Amount* si pasa.

Si necesitas algo más agresivo que esto (por ejemplo dereverb por
desconvolución con respuesta al impulso conocida, o por STFT con sustracción
espectral), dímelo y te preparo un plugin **LV2 en C** que se compila con
MSYS2 en Windows — más calidad pero requiere compilar.

---

## 7. Archivos

- `dereverb.ny` — el plugin (este es el único archivo que tienes que
  instalar en Audacity).
- `README_instalacion.md` — esta guía.

Licencia: MIT. Úsalo, modifícalo y compártelo libremente.
