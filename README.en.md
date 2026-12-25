# captura

[Español](README.md)

Press a keyboard shortcut: a screenshot is taken, sent to an AI, and the answer shows up in a notification. No window opens and the app you are using keeps the focus.

Handy for understanding an error in the terminal, summarizing what is on screen or answering a question you have in front of you.

## How it works

1. You press your shortcut (for example `Ctrl+Alt+C`).
2. A notification says "Analizando…" (analyzing).
3. A few seconds later, that notification is replaced by the AI's answer (about 60 words at most by default).

The screenshot is kept in case you need it, and every answer is written to a log.

## Pick a version

| Version | System | AI | Needs |
|---|---|---|---|
| `bin/captura` | Linux | Claude, through [Claude Code](https://claude.com/claude-code) | Claude Code installed and signed in; no API key |
| `bin/captura-api` | Linux | Gemini, with OpenRouter as fallback | A Gemini API key (free, with limits) |
| `windows/` | Windows 10 and 11 | Gemini, with OpenRouter as fallback | A Gemini API key |

If you already use Claude Code, `captura` is the simplest. Otherwise, use `captura-api` with a free Gemini key.

## Linux

### 1. Requirements

- `bash`, `python3`, `notify-send` (package `libnotify-bin` or `libnotify`) and `systemd`.
- A screenshot tool. The first one that works is used, in this order:

  | Tool | Desktop |
  |---|---|
  | `cosmic-screenshot` | COSMIC (Pop!_OS) |
  | `gnome-screenshot` | GNOME |
  | `spectacle` | KDE Plasma |
  | `grim` | Sway, Hyprland and other wlroots compositors |
  | `scrot` | X11 |

### 2. Install

```bash
git clone https://github.com/JRP-07/captura.git
cd captura
install -m 755 bin/captura bin/captura-api ~/.local/bin/
```

Make sure `~/.local/bin` is in your `PATH` (`echo $PATH`). If it is not, add `export PATH="$HOME/.local/bin:$PATH"` to your `~/.bashrc` and open a new terminal.

### 3. Set up the AI

**With `captura` (Claude):** nothing to set up if `claude` works in your terminal and you are signed in. Try it with `claude -p "hello"`.

**With `captura-api` (Gemini):**

1. Create a key at https://aistudio.google.com/apikey.
2. Save it:

   ```bash
   mkdir -p ~/.config/captura
   echo "YOUR_GEMINI_KEY" > ~/.config/captura/gemini_key
   chmod 600 ~/.config/captura/gemini_key
   ```

- You can put several keys in `gemini_key`, one per line: the first is the main one and the rest are used if it fails.
- Optional: an [OpenRouter](https://openrouter.ai/keys) key in `~/.config/captura/openrouter_key`. It is only used if every Gemini key fails.
- Instead of files, the `GEMINI_API_KEY` and `OPENROUTER_API_KEY` environment variables also work.

### 4. Test it from the terminal

Before creating the shortcut, run `captura` (or `captura-api`) in a terminal. You should see the notifications, and the answer is also printed in the terminal.

### 5. Add a keyboard shortcut

Create a custom shortcut that runs `captura` (or `captura-api`). If your desktop cannot find the command, use the full path: `/home/<your-user>/.local/bin/captura`.

- **COSMIC:** Settings → Keyboard → Keyboard Shortcuts → Custom Shortcuts.
- **GNOME:** Settings → Keyboard → View and Customize Shortcuts → Custom Shortcuts.
- **KDE Plasma:** System Settings → Keyboard → Shortcuts → Add New → Command or Script.
- **Sway / Hyprland:** add a line to your config, for example `bindsym $mod+Shift+c exec captura` (Sway) or `bind = SUPER SHIFT, C, exec, captura` (Hyprland).

## Windows

### 1. Get a Gemini key

Create one at https://aistudio.google.com/apikey with your Google account.

### 2. Download

On https://github.com/JRP-07/captura click **Code → Download ZIP** and unzip it (or use `git clone`). Copy `windows\captura.vbs` and `windows\captura-api.ps1` to a fixed folder, for example `C:\Users\<you>\captura\`. Both files must be in the same folder.

### 3. Save the key

Open **PowerShell** and run:

```powershell
New-Item -ItemType Directory -Force "$env:USERPROFILE\.config\captura"
Set-Content "$env:USERPROFILE\.config\captura\gemini_key" "YOUR_GEMINI_KEY" -NoNewline
```

As on Linux, you can add several keys (one per line) and an OpenRouter key in `openrouter_key`.

### 4. Create the shortcut and its hotkey

1. Right-click the Desktop → **New → Shortcut**.
2. As the location, enter:

   ```
   wscript.exe "C:\Users\<you>\captura\captura.vbs"
   ```

3. Give it a name (for example "Captura") and finish.
4. Right-click the shortcut → **Properties** → in **Shortcut key** press your combination (for example `Ctrl+Alt+C`) → **OK**.

The hotkey only works if the shortcut is on the **Desktop** or in the **Start menu**.

### 5. Test it

Press the hotkey. You should see "Analizando…" and then the answer, with no window opening. If nothing happens, see [Troubleshooting](#troubleshooting).

## Usage

- Press the shortcut with whatever you want analyzed visible on screen. The **whole screen** is captured (every monitor on Windows).
- The answer appears in the notification. On Linux it is also written to the log and, if you ran it from a terminal, printed there.
- The default prompt answers in Spanish. To ask for something else, or for answers in English, change the prompt:

  ```bash
  PROMPT="Briefly explain what is on this screenshot. If there is an error, explain the cause and how to fix it. Answer in English." captura
  ```

  You can create several shortcuts with different prompts, for example one running `env PROMPT="Translate the text on screen into Spanish" captura`.

## Configuration

Everything is optional and set with environment variables (their names are in Spanish):

| Variable | Version | Default | What it does |
|---|---|---|---|
| `PROMPT` | all | Summarize what is on screen, explain errors and answer questions, in Spanish | What the AI is asked |
| `MODELO` (model) | `captura` | `opus` | Claude model (`opus`, `sonnet`, `haiku`) |
| `ESFUERZO` (effort) | `captura` | `low` | Claude's reasoning effort (`low`, `medium`, `high`) |
| `MODELO` (model) | `captura-api` (Linux) | `gemini-2.5-flash` | Gemini model; if it fails, lighter ones are tried |
| `MODELO` (model) | Windows | `gemini-flash-latest` | Gemini model; if it fails, `gemini-2.5-flash` and `gemini-2.5-flash-lite` are tried |
| `MODELO_OR` (OpenRouter model) | `captura-api` and Windows | `google/gemma-3-27b-it:free` | OpenRouter model used as the last fallback |

**On Windows**, variables are created in Settings → System → About → Advanced system settings → Environment Variables (user variables). Careful with `PROMPT`: on Windows that variable also sets how the `cmd` prompt looks, so if you change it, your `cmd` will show that text. To change the prompt on Windows it is safer to edit the default text inside `captura-api.ps1`.

## Where files go

| | Linux | Windows |
|---|---|---|
| Screenshots | `~/Imágenes/Capturas` (that exact name, on any system language) | `Capturas` inside your Pictures folder |
| Log | `/tmp/captura.log` | `%TEMP%\captura.log` |
| Keys | `~/.config/captura/` | `%USERPROFILE%\.config\captura\` |

Screenshots are not deleted automatically: clean that folder from time to time.

## Troubleshooting

Messages are shown in Spanish; the English meaning is in parentheses.

| What you see | What to do |
|---|---|
| Nothing happens when you press the shortcut | Run the command in a terminal. If it works there, use the full path in the shortcut. On Windows, check that the shortcut is on the Desktop or in the Start menu |
| "No se pudo tomar la captura" (could not take the screenshot) | Linux: install one of the screenshot tools from the table. Check `/tmp/captura.log` |
| "Faltan claves" (missing keys) | Create the `gemini_key` file as explained above, or set `GEMINI_API_KEY` |
| "Claude no respondió" (Claude did not answer) | Run `claude -p "hello"` in a terminal: if it asks you to sign in, do it. Check `/tmp/captura.log` |
| "Gemini no respondió" (Gemini did not answer) | Open the log: a `400` or `403` error usually means a mistyped key; `429` means the free quota ran out (wait or add another key) |
| No notifications appear | Turn off "Do not disturb". On Windows, check that notifications are on in Settings → System → Notifications |

## Privacy

Your whole screen is sent to the AI provider you use (Anthropic, Google or OpenRouter). Do not use it with passwords, bank details or other sensitive information on screen.

## License

[MIT](LICENSE)
