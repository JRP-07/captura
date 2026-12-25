# captura

[Español](README.md)

Press a keyboard shortcut to take a screenshot, send it to an AI and get the answer in a notification. No windows open and your current app keeps the focus.

Handy for understanding an error in the terminal, summarizing what is on screen or answering a question you have in front of you.

## Scripts

| Script | Backend | Needs an API key |
|---|---|---|
| `bin/captura` | [Claude Code](https://claude.com/claude-code) (`claude -p`) | No, it uses your Claude Code session |
| `bin/captura-api` | Gemini, with OpenRouter as fallback | Yes |

## Requirements

- A screenshot tool. The first one that works is used, in this order:

  | Tool | Desktop |
  |---|---|
  | `cosmic-screenshot` | COSMIC (Pop!_OS) |
  | `gnome-screenshot` | GNOME |
  | `spectacle` | KDE Plasma |
  | `grim` | Sway, Hyprland and other wlroots compositors |
  | `scrot` | X11 |

- `bash`, `python3`, `notify-send` (libnotify), `systemd`
- For `captura`: Claude Code installed and signed in
- For `captura-api`: a [Gemini](https://aistudio.google.com/apikey) API key and, optionally, an [OpenRouter](https://openrouter.ai/keys) one

## Install

```bash
git clone https://github.com/JRP-07/captura.git
cd captura
install -m 755 bin/captura bin/captura-api ~/.local/bin/
```

Make sure `~/.local/bin` is in your `PATH`.

### Keys (`captura-api` only)

```bash
mkdir -p ~/.config/captura
echo "YOUR_GEMINI_KEY" > ~/.config/captura/gemini_key
chmod 600 ~/.config/captura/gemini_key
```

- `gemini_key` accepts several keys, one per line: the first is the main one and the rest are fallbacks.
- `openrouter_key` (optional) is used if every Gemini key fails.
- You can also use the `GEMINI_API_KEY` and `OPENROUTER_API_KEY` environment variables.

### Keyboard shortcut

Bind the `captura` (or `captura-api`) command to a custom shortcut in your desktop's keyboard settings. On COSMIC: **Settings → Keyboard → Keyboard Shortcuts → Custom Shortcuts**.

## Windows

The `windows/` folder has the Gemini version (with OpenRouter as fallback). It opens no windows and does not take the focus away from the app you are using.

1. Copy `windows/captura.vbs` and `windows/captura-api.ps1` to the same folder, for example `C:\Users\<you>\captura\`.
2. Save your Gemini key in `%USERPROFILE%\.config\captura\gemini_key` (and optionally the OpenRouter one in `openrouter_key`).
3. Create a shortcut on the Desktop or in the Start menu with this target:

   ```
   wscript.exe "C:\Users\<you>\captura\captura.vbs"
   ```

4. In the shortcut's properties, set a **Shortcut key** (for example `Ctrl+Alt+C`).

Screenshots are saved in a `Capturas` folder inside your Pictures folder, and the log in `%TEMP%\captura.log`. The `PROMPT`, `MODELO` and `MODELO_OR` variables work the same as on Linux.

## Configuration

Everything is set with environment variables (their names are in Spanish):

| Variable | Script | Default |
|---|---|---|
| `PROMPT` | both | Summarize what is on screen, explain errors and answer questions (in Spanish) |
| `MODELO` (model) | `captura` | `opus` |
| `ESFUERZO` (effort) | `captura` | `low` |
| `MODELO` (model) | `captura-api` | `gemini-2.5-flash` |
| `MODELO_OR` (OpenRouter model) | `captura-api` | `google/gemma-3-27b-it:free` |

The default prompt answers in Spanish. For English answers, set your own prompt:

```bash
PROMPT="Briefly explain what is on this screenshot. If there is an error, explain the cause and how to fix it. Answer in English." captura
```

Screenshots are saved in `~/Imágenes/Capturas` (that exact folder name, on any system language) and the log in `/tmp/captura.log`.

## Privacy

Your whole screen is sent to the AI provider you choose. Do not use it with sensitive information on screen.

## License

[MIT](LICENSE)
