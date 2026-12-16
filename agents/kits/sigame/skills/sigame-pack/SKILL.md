---
name: sigame-pack
description: Build a SIGame «Своя игра» quiz pack (.siq) for a party — themes, questions, music clips, pictures, final round, validation. Use whenever the user wants a new quiz/квиз/пак/SIGame pack, wants to add or edit themes and questions, cut song clips for «угадай мелодию», find pictures for photo questions, import themes from someone else's .siq, or check a pack before the game — even if they just say «давай сделаем ещё один квиз». Running the server and hosting the game is the sigame-host skill.
---

# SIGame pack

The user makes .siq packs for parties with friends and plays them on a local server. Reference docs (read the one you need, not all):

- `~/quiz_creation/01-siq-format.md` — format, generator `build_siq.py`, tuple layout
- `~/quiz_creation/02-music.md` — Deezer/iTunes previews, ffmpeg cut
- `~/quiz_creation/03-images.md` — Wikimedia Commons, ComfyUI
- `~/quiz_creation/06-content.md` — what works with this group, what is forbidden

## Hard rules

- No personal facts about the players or the birthday person: habits, goals, health, sobriety, notes from the vault. The user was explicit: «НИЧЕГО личного не надо». Themes from other people's packs about guests (e.g. guests' names) stay out too unless the user asks.
- Everything stays local. Never upload a pack to the official SIGame server or any public service.
- Facts are checked against a source. Unverified → say so in TODO.md and in the question comment, don't silently ship it.
- Censor with asterisks equal to the number of hidden letters.

## Workflow

1. **Agree on the frame.** Who hosts: if the user is the showman, any question type works (open answers, «пропойте», «продолжите ряд») because they judge; without a host, answers must be short and unambiguous. Number of rounds (we used 2–3 rounds × 6–7 themes × 5 questions + final of 5 themes), price steps (100/200/300 per round).
2. **Collect themes from the user.** The user dictates themes and often exact questions. Write them down as given; propose fillers only where they left a gap. Theme names are the user's call — offer old/new variants side by side when renaming.
3. **Work folder:** `~/quiz-birthday/<pack>/` with `build_<pack>.py`, `QUESTIONS.md`, `TODO.md`. Media go to the shared `~/quiz-birthday/media/{Images,Audio}/` with a pack prefix (`p5_*`) so files from different packs don't collide. Copy the structure of `~/quiz-birthday/pack4/build_pack4.py` (draft list → layout → repricing by position → `build(out, ROUNDS, name, new_uuid)`). New pack id every time.
4. **Import themes from another pack** when asked:
   `python3 -I ${CLAUDE_PLUGIN_ROOT}/skills/sigame-pack/scripts/import_themes.py <src.siq> <prefix> <out.py>` lists themes; add theme names to copy them with media into `<out.py>` as `THEMES`. Copy the source .siq into `~/quiz-birthday/<name>/` first; its files may have long names that break full unzip, so the script reads it in place.
5. **Media.** Songs: 12-second clips with fade-out (02-music.md). If the question needs a specific part (intro without words, the chorus must stay hidden), the Deezer preview may start in the wrong place — say so in TODO.md for the user to listen. Pictures: Commons with `?width=900`, check `file` output, review several at once through an ffmpeg `xstack` contact sheet (run inside `bash -c`; zsh breaks `$var[...]`). Answer media (a song played after the answer) goes into the optional 6th tuple element.
6. **Show the full list.** Generate `QUESTIONS.md` from `ROUNDS` (round → theme → price | question | answer | media) and show it to the user in chat. Expect several edit rounds; apply them exactly as worded.
7. **Build and check:**
   ```bash
   cd ~/quiz-birthday/<pack> && python3 -I build_<pack>.py <pack>.siq
   python3 -I ${CLAUDE_PLUGIN_ROOT}/skills/sigame-pack/scripts/check_siq.py <pack>.siq
   ```
   The checker validates the XSD, refs, hashes, content types, decodes every file, flags unused files and clips over 30 s. `build_siq.py` silently drops a media file it can't find, so a missing-ref error means a typo in a file name.
   For the user to review everything (pictures, audio, video, answers behind a click) without the server: `python3 -I ${CLAUDE_PLUGIN_ROOT}/skills/sigame-pack/scripts/preview_siq.py <pack>.siq preview && open preview/index.html`.
   To hide a label or caption on a picture: `${CLAUDE_PLUGIN_ROOT}/skills/sigame-pack/scripts/blur_regions.sh in.jpg out.jpg "x1 y1 x2 y2" ...`, the unblurred original goes in as answer media.
8. **TODO.md for the user:** clips to listen to, pictures to look at, facts to verify, decisions still open. Keep it current; tick off what was resolved.

## Final answer to the user

Where the pack is, how many rounds/questions/media, checker result, and what is left in TODO.md. Then offer to start the game (sigame-host).
