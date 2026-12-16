#!/usr/bin/env python3
"""
Stop Hook: the text after the trigger emoji in Claude's response, to where it is wanted.

- TELEGRAM: to the phone via `tgch-msg --ring --speak` (the session's own topic,
  ringing, with a voice note) — when tgch-msg is installed.
- LOCAL_VOICE: spoken on this Mac via the VoiceMode CLI.

Off by default. A session turns it on with the environment variable SPEAK_SUMMARY=1
(set it for the agents that should report; everything else stays silent).
"""

import json
import os
import shutil
import subprocess
import sys
import re
from pathlib import Path

# ============================================
# VOICE SETTINGS
# ============================================
# OpenAI voices: nova, alloy, echo, fable, onyx, shimmer
# Kokoro voices: af_sky, af_bella, am_adam, am_michael
VOICE = "shimmer"  # Female, expressive voice
SPEED = 1.0        # Speed: 0.25 (slow) - 4.0 (fast), 1.0 = normal
TRIGGER_EMOJI = "🫦"  # Text after this emoji will be spoken
TELEGRAM = True      # tgch-msg: ring the phone with the line (+ a voice note)
TELEGRAM_VOICE = True  # --speak: also as a voice note (needs TGCH_GOOGLE_API_KEY)
LOCAL_VOICE = False  # VoiceMode on this Mac
# ============================================


def extract_trigger_text(text: str) -> str | None:
    """Extract the text after the LAST trigger emoji (earlier ones may be quoted)."""
    pattern = rf'{re.escape(TRIGGER_EMOJI)}\s*(.+?)(?:\n\n|\n---|$)'
    matches = re.findall(pattern, text, re.DOTALL)
    return matches[-1].strip() if matches else None


def get_last_assistant_message(transcript_path: str) -> str | None:
    """Read transcript JSONL and get last assistant message text."""
    path = Path(transcript_path)
    if not path.exists():
        return None

    last_message = None
    with open(path, 'r') as f:
        for line in f:
            line = line.strip()
            if not line:
                continue
            try:
                entry = json.loads(line)
                msg = entry.get('message', {})
                if msg.get('role') == 'assistant':
                    content = msg.get('content', [])
                    if content and isinstance(content, list):
                        for item in content:
                            if item.get('type') == 'text':
                                last_message = item.get('text', '')
                    elif isinstance(content, str):
                        last_message = content
            except json.JSONDecodeError:
                continue

    return last_message


def to_telegram(text: str):
    """Fire and forget: the session must not wait on Telegram."""
    if not shutil.which("tgch-msg"):
        return
    cmd = ["tgch-msg", "--ring", *(["--speak"] if TELEGRAM_VOICE else []), f"{TRIGGER_EMOJI} {text}"]
    try:
        subprocess.Popen(cmd, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL,
                         start_new_session=True)
    except OSError as e:
        print(f"tgch-msg error: {e}", file=sys.stderr)


def speak(text: str):
    """Send text to VoiceMode TTS."""
    try:
        cmd = [
            'voicemode', 'converse',
            '-m', text,
            '--voice', VOICE,
            '--speed', str(SPEED),
            '--no-wait'
        ]
        subprocess.run(cmd, capture_output=True, timeout=30)
    except Exception as e:
        print(f"TTS error: {e}", file=sys.stderr)


def main():
    if os.environ.get("SPEAK_SUMMARY") != "1":
        sys.exit(0)

    # Read hook input from stdin
    try:
        hook_input = json.load(sys.stdin)
    except json.JSONDecodeError:
        sys.exit(0)

    # Don't run if this is a stop hook continuation
    if hook_input.get('stop_hook_active'):
        sys.exit(0)

    # Claude Code passes the last message; older versions only the transcript.
    message = hook_input.get('last_assistant_message')
    if not message and hook_input.get('transcript_path'):
        message = get_last_assistant_message(hook_input['transcript_path'])
    if not message:
        sys.exit(0)

    # Extract text after trigger emoji
    summary = extract_trigger_text(message)
    if not summary:
        sys.exit(0)
    summary = summary.strip().strip("[]").strip()
    if TELEGRAM:
        to_telegram(summary)
    if LOCAL_VOICE:
        speak(summary)


if __name__ == '__main__':
    main()
