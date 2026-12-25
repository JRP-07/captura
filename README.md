# captura

[English](README.en.md)

Toma una captura de pantalla con un atajo de teclado, se la manda a una IA y muestra la respuesta en una notificación. Sin abrir ventanas ni robar el foco.

Útil para entender un error en la terminal, resumir lo que hay en pantalla o responder una pregunta que tienes delante.

## Scripts

| Script | Backend | Necesita clave de API |
|---|---|---|
| `bin/captura` | [Claude Code](https://claude.com/claude-code) (`claude -p`) | No, usa tu sesión de Claude Code |
| `bin/captura-api` | Gemini, con respaldo en OpenRouter | Sí |

## Requisitos

- Una herramienta de capturas. Se usa la primera que funcione, en este orden:

  | Herramienta | Escritorio |
  |---|---|
  | `cosmic-screenshot` | COSMIC (Pop!_OS) |
  | `gnome-screenshot` | GNOME |
  | `spectacle` | KDE Plasma |
  | `grim` | Sway, Hyprland y otros wlroots |
  | `scrot` | X11 |

- `bash`, `python3`, `notify-send` (libnotify), `systemd`
- Para `captura`: Claude Code instalado y con sesión iniciada
- Para `captura-api`: una clave de [Gemini](https://aistudio.google.com/apikey) y, opcionalmente, una de [OpenRouter](https://openrouter.ai/keys)

## Instalación

```bash
git clone https://github.com/JRP-07/captura.git
cd captura
install -m 755 bin/captura bin/captura-api ~/.local/bin/
```

Comprueba que `~/.local/bin` esté en tu `PATH`.

### Claves (solo `captura-api`)

```bash
mkdir -p ~/.config/captura
echo "TU_CLAVE_GEMINI" > ~/.config/captura/gemini_key
chmod 600 ~/.config/captura/gemini_key
```

- `gemini_key` acepta varias claves, una por línea: la primera es la principal y las demás son respaldo.
- `openrouter_key` (opcional) se usa si fallan todas las claves de Gemini.
- También puedes usar las variables de entorno `GEMINI_API_KEY` y `OPENROUTER_API_KEY`.

### Atajo de teclado

Asigna el comando `captura` (o `captura-api`) a un atajo personalizado en la configuración de teclado de tu escritorio. En COSMIC: **Configuración → Teclado → Atajos de teclado → Atajos personalizados**.

## Windows

La carpeta `windows/` tiene la versión con Gemini (respaldo en OpenRouter). No abre ventanas ni quita el foco a la app en la que estás.

1. Copia `windows/captura.vbs` y `windows/captura-api.ps1` a una misma carpeta, por ejemplo `C:\Users\<tú>\captura\`.
2. Guarda tu clave de Gemini en `%USERPROFILE%\.config\captura\gemini_key` (y opcionalmente la de OpenRouter en `openrouter_key`).
3. Crea un acceso directo en el Escritorio o en el menú Inicio con este destino:

   ```
   wscript.exe "C:\Users\<tú>\captura\captura.vbs"
   ```

4. En las propiedades del acceso directo, asígnale una **Tecla de método abreviado** (por ejemplo `Ctrl+Alt+C`).

Las capturas se guardan en `Imágenes\Capturas` y el registro en `%TEMP%\captura.log`. Las variables `PROMPT`, `MODELO` y `MODELO_OR` funcionan igual que en Linux.

## Configuración

Todo se ajusta con variables de entorno:

| Variable | Script | Por defecto |
|---|---|---|
| `PROMPT` | ambos | Resume lo que se ve, explica errores y responde preguntas (en español) |
| `MODELO` | `captura` | `opus` |
| `ESFUERZO` | `captura` | `low` |
| `MODELO` | `captura-api` | `gemini-2.5-flash` |
| `MODELO_OR` | `captura-api` | `google/gemma-3-27b-it:free` |

Ejemplo:

```bash
PROMPT="Traduce al inglés el texto de la pantalla" captura
```

Las capturas se guardan en `~/Imágenes/Capturas` y el registro en `/tmp/captura.log`.

## Privacidad

La captura completa de tu pantalla se envía al proveedor de IA que elijas. No lo uses con información sensible visible.

## Licencia

[MIT](LICENSE)
