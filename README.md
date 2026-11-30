# chatgpt-dictate

Push-to-talk dictation for Wayland (niri) that transcribes through your ChatGPT subscription.

Press the hotkey to start recording, press it again to stop. The audio is sent to ChatGPT's transcription endpoint and the transcript is pasted into the window that had focus when you started.

## How it works

1. `pw-record` records 16 kHz mono WAV to `$XDG_RUNTIME_DIR/chatgpt-dictate/rec.wav`. Recording stops on its own after 5 minutes.
2. The script reads the Codex CLI login from `~/.codex/auth.json` (or `$CODEX_HOME/auth.json`) and refreshes the access token if it is about to expire.
3. The WAV is posted to `https://chatgpt.com/backend-api/transcribe`.
4. The transcript goes to the clipboard via `wl-copy`, the original window is refocused with `niri msg`, and `wtype` pastes it: Ctrl+V in most apps, Shift+Insert in terminals.

`chatgpt-dictate-eq` writes the live input level to a meter file while recording. The optional DankMaterialShell widget reads that file and shows an equalizer in the bar, then a progress bar while transcribing and a check or error icon when done.

> **Note:** `backend-api/transcribe` is an internal ChatGPT endpoint, not a public API. It can change or break without notice, and using it may fall outside OpenAI's terms. Use it at your own risk.

## Requirements

- Python 3.10+ (standard library only)
- PipeWire (`pw-record`)
- `wl-clipboard` and `wtype`
- niri (used to remember and restore the focused window)
- A Codex CLI login with ChatGPT (`codex login`)
- Optional: [DankMaterialShell](https://github.com/AvengeMedia/DankMaterialShell) for the bar widget

## Install

```sh
./install.sh
```

This copies the scripts to `~/.local/bin` and the widget to `~/.config/dms/plugins/chatgptDictation`. Then add the binding from [`niri/binds.kdl`](niri/binds.kdl) to the `binds { }` block of your niri config:

```kdl
Mod+Alt+O hotkey-overlay-title="Dictate (ChatGPT)" { spawn "chatgpt-dictate"; }
```

Enable the "ChatGPT Dictation" widget in DMS settings to get the bar indicator.

## Usage

| Command | Effect |
| --- | --- |
| `chatgpt-dictate` | Start recording, or stop and transcribe if already recording |
| `chatgpt-dictate --cancel` | Discard the current recording |
| `chatgpt-dictate --transcribe FILE.wav` | Print the transcript of a WAV file |
| `chatgpt-dictate --paste TEXT` | Paste text into the focused window (for testing) |

Logs from the recorder and meter are in `$XDG_RUNTIME_DIR/chatgpt-dictate/`.

## License

MIT
