# captura

[English](README.en.md)

Pulsa un atajo de teclado: se toma una captura de pantalla, se la manda a una IA y la respuesta aparece en una notificación. No se abre ninguna ventana y la app en la que estás no pierde el foco.

Útil para entender un error en la terminal, resumir lo que hay en pantalla o responder una pregunta que tienes delante.

## Cómo funciona

1. Pulsas tu atajo (por ejemplo `Ctrl+Alt+C`).
2. Aparece una notificación "Analizando…".
3. Unos segundos después, esa notificación cambia por la respuesta de la IA (máximo unas 60 palabras por defecto).

La captura queda guardada por si la necesitas, y cada respuesta se anota en un registro.

## Elige una versión

| Versión | Sistema | IA | Necesita |
|---|---|---|---|
| `bin/captura` | Linux | Claude, a través de [Claude Code](https://claude.com/claude-code) | Claude Code instalado y con sesión iniciada; no necesita clave de API |
| `bin/captura-api` | Linux | Gemini, con OpenRouter como respaldo | Una clave de API de Gemini (gratis con límites) |
| `windows/` | Windows 10 y 11 | Gemini, con OpenRouter como respaldo | Una clave de API de Gemini |

Si ya usas Claude Code, la más simple es `captura`. Si no, usa `captura-api` con una clave gratuita de Gemini.

## Linux

### 1. Requisitos

- `bash`, `python3`, `notify-send` (paquete `libnotify-bin` o `libnotify`) y `systemd`.
- Una herramienta de capturas. Se usa la primera que funcione, en este orden:

  | Herramienta | Escritorio |
  |---|---|
  | `cosmic-screenshot` | COSMIC (Pop!_OS) |
  | `gnome-screenshot` | GNOME |
  | `spectacle` | KDE Plasma |
  | `grim` | Sway, Hyprland y otros wlroots |
  | `scrot` | X11 |

### 2. Instalar

```bash
git clone https://github.com/JRP-07/captura.git
cd captura
install -m 755 bin/captura bin/captura-api ~/.local/bin/
```

Comprueba que `~/.local/bin` esté en tu `PATH` (`echo $PATH`). Si no está, añade `export PATH="$HOME/.local/bin:$PATH"` a tu `~/.bashrc` y abre una terminal nueva.

### 3. Configurar la IA

**Con `captura` (Claude):** no hay nada que configurar si `claude` funciona en tu terminal y ya iniciaste sesión. Pruébalo con `claude -p "hola"`.

**Con `captura-api` (Gemini):**

1. Crea una clave en https://aistudio.google.com/apikey.
2. Guárdala:

   ```bash
   mkdir -p ~/.config/captura
   echo "TU_CLAVE_GEMINI" > ~/.config/captura/gemini_key
   chmod 600 ~/.config/captura/gemini_key
   ```

- Puedes poner varias claves en `gemini_key`, una por línea: la primera es la principal y las demás se usan si esa falla.
- Opcional: una clave de [OpenRouter](https://openrouter.ai/keys) en `~/.config/captura/openrouter_key`. Solo se usa si fallan todas las de Gemini.
- En lugar de archivos, también valen las variables de entorno `GEMINI_API_KEY` y `OPENROUTER_API_KEY`.

### 4. Probar desde la terminal

Antes de crear el atajo, ejecuta `captura` (o `captura-api`) en una terminal. Deberías ver las notificaciones y la respuesta también impresa en la terminal.

### 5. Asignar un atajo de teclado

Crea un atajo personalizado con el comando `captura` (o `captura-api`). Si el escritorio no encuentra el comando, usa la ruta completa: `/home/<tu-usuario>/.local/bin/captura`.

- **COSMIC:** Configuración → Teclado → Atajos de teclado → Atajos personalizados.
- **GNOME:** Configuración → Teclado → Ver y personalizar atajos → Atajos personalizados.
- **KDE Plasma:** Preferencias del sistema → Teclado → Atajos → Añadir nuevo → Orden o script.
- **Sway / Hyprland:** añade una línea a tu configuración, por ejemplo `bindsym $mod+Shift+c exec captura` (Sway) o `bind = SUPER SHIFT, C, exec, captura` (Hyprland).

## Windows

### 1. Conseguir una clave de Gemini

Crea una en https://aistudio.google.com/apikey con tu cuenta de Google.

### 2. Descargar

En https://github.com/JRP-07/captura pulsa **Code → Download ZIP** y descomprímelo (o usa `git clone`). Copia `windows\captura.vbs` y `windows\captura-api.ps1` a una carpeta fija, por ejemplo `C:\Users\<tú>\captura\`. Los dos archivos tienen que estar juntos.

### 3. Guardar la clave

Abre **PowerShell** y ejecuta:

```powershell
New-Item -ItemType Directory -Force "$env:USERPROFILE\.config\captura"
Set-Content "$env:USERPROFILE\.config\captura\gemini_key" "TU_CLAVE_GEMINI" -NoNewline
```

Igual que en Linux, puedes poner varias claves (una por línea) y una de OpenRouter en `openrouter_key`.

### 4. Crear el acceso directo con atajo

1. Clic derecho en el Escritorio → **Nuevo → Acceso directo**.
2. Como ubicación pon:

   ```
   wscript.exe "C:\Users\<tú>\captura\captura.vbs"
   ```

3. Ponle un nombre (por ejemplo "Captura") y finaliza.
4. Clic derecho en el acceso directo → **Propiedades** → en **Tecla de método abreviado** pulsa tu combinación (por ejemplo `Ctrl+Alt+C`) → **Aceptar**.

El atajo solo funciona si el acceso directo está en el **Escritorio** o en el **menú Inicio**.

### 5. Probar

Pulsa el atajo. Debe aparecer "Analizando…" y luego la respuesta, sin que se abra ninguna ventana. Si no pasa nada, mira [Problemas frecuentes](#problemas-frecuentes).

## Uso

- Pulsa el atajo con lo que quieras analizar visible en pantalla. Se captura **toda la pantalla** (todos los monitores en Windows).
- La respuesta sale en la notificación. En Linux también queda en el registro, y si lo lanzaste desde la terminal, impresa ahí.
- Para pedirle otra cosa, cambia el prompt. Por ejemplo, para traducir lo que ves:

  ```bash
  PROMPT="Traduce al inglés el texto de la pantalla" captura
  ```

  Puedes crear varios atajos con prompts distintos, por ejemplo uno con el comando `env PROMPT="Traduce al inglés el texto de la pantalla" captura`.

## Configuración

Todo es opcional y se ajusta con variables de entorno:

| Variable | Versión | Por defecto | Qué hace |
|---|---|---|---|
| `PROMPT` | todas | Resume lo que se ve, explica errores y responde preguntas, en español | Lo que se le pide a la IA |
| `MODELO` | `captura` | `opus` | Modelo de Claude (`opus`, `sonnet`, `haiku`) |
| `ESFUERZO` | `captura` | `low` | Esfuerzo de razonamiento de Claude (`low`, `medium`, `high`) |
| `MODELO` | `captura-api` (Linux) | `gemini-2.5-flash` | Modelo de Gemini; si falla, prueba otros más ligeros |
| `MODELO` | Windows | `gemini-flash-latest` | Modelo de Gemini; si falla, prueba `gemini-2.5-flash` y `gemini-2.5-flash-lite` |
| `MODELO_OR` | `captura-api` y Windows | `google/gemma-3-27b-it:free` | Modelo de OpenRouter usado como último respaldo |

**En Windows**, las variables se crean en Configuración → Sistema → Información → Configuración avanzada del sistema → Variables de entorno (variables de usuario). Ojo con `PROMPT`: en Windows esa variable también define cómo se ve la línea de `cmd`, así que si la cambias, tu `cmd` mostrará ese texto. Para cambiar el prompt en Windows es más seguro editar el texto por defecto dentro de `captura-api.ps1`.

## Dónde quedan los archivos

| | Linux | Windows |
|---|---|---|
| Capturas | `~/Imágenes/Capturas` | `Imágenes\Capturas` |
| Registro | `/tmp/captura.log` | `%TEMP%\captura.log` |
| Claves | `~/.config/captura/` | `%USERPROFILE%\.config\captura\` |

Las capturas no se borran solas: limpia esa carpeta de vez en cuando.

## Problemas frecuentes

| Qué ves | Qué hacer |
|---|---|
| No pasa nada al pulsar el atajo | Prueba el comando en una terminal. Si funciona ahí, usa la ruta completa en el atajo. En Windows, revisa que el acceso directo esté en el Escritorio o en el menú Inicio |
| "No se pudo tomar la captura" | Linux: instala una de las herramientas de capturas de la tabla. Revisa `/tmp/captura.log` |
| "Faltan claves" | Crea el archivo `gemini_key` como se explica arriba, o define `GEMINI_API_KEY` |
| "Claude no respondió" | Ejecuta `claude -p "hola"` en una terminal: si pide iniciar sesión, hazlo. Revisa `/tmp/captura.log` |
| "Gemini no respondió" | Abre el registro: un error `400` o `403` suele ser una clave mal copiada; un `429` es que se agotó el límite gratuito (espera o añade otra clave) |
| No aparecen notificaciones | Desactiva el modo "No molestar". En Windows, revisa que las notificaciones estén activadas en Configuración → Sistema → Notificaciones |

## Privacidad

La captura completa de tu pantalla se envía al proveedor de IA que uses (Anthropic, Google u OpenRouter). No la uses con contraseñas, datos bancarios u otra información sensible visible.

## Licencia

[MIT](LICENSE)
