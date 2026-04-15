# claude-remotion-skill

A [Claude Code](https://claude.com/claude-code) skill that turns a folder of materials (screenshots, recordings, narration audio, music, SFX) into a rendered MP4 video using [Remotion](https://www.remotion.dev/).

This is a **thin-layer skill + opinionated template**: SKILL.md teaches Claude the Remotion workflow; `template/` ships a reusable motion-design component library and a manifest-driven scene system. No wrapper CLI — Claude invokes `npx remotion` directly.

Pairs with [claude-polly-skill](https://github.com/cmak34/claude-polly-skill) (TTS narration) and [claude-mflux-skill](https://github.com/cmak34/claude-mflux-skill) (image generation for title cards, backgrounds, etc.).

## Requirements

- [Node.js](https://nodejs.org/) ≥ 18
- [ffmpeg](https://ffmpeg.org/) (`brew install ffmpeg` on macOS) — Remotion needs it to encode MP4; `ffprobe` ships with it and is used by `measure-audio.sh`
- macOS or Linux (bash scripts; Windows users can run through WSL)

## Install the skill

Symlink (or clone) this repo into `~/.claude/skills/`:

```bash
git clone https://github.com/cmak34/claude-remotion-skill ~/.claude/skills/claude-remotion-skill
# or, if you already have it locally:
ln -s /path/to/claude-remotion-skill ~/.claude/skills/claude-remotion-skill
```

Reload Claude Code. The skill auto-discovers via `SKILL.md`.

## Try it

In Claude Code:

```
scaffold a remotion video project at ~/my-video
```

```
build me a 30-second product walkthrough video from the screenshots and narration MP3s in ~/materials
```

```
create a manifest.json for a 4-scene video: title card, feature overview, comparison, and CTA
```

```
add a new scene to this remotion project that shows a stat counter going from 0 to 10,000
```

```
render my remotion video at 4K
```

Claude will pick up the skill, scaffold a project if needed, wire assets into a `manifest.json`, write React scene components using the shipped component library, and render via `npx remotion`.

## What's in the template

The scaffold command copies an opinionated TypeScript + Remotion project into your target directory, including:

**Visual components** (aesthetic-neutral, driven by `src/theme.ts`):

| Component | Use case |
|---|---|
| `UIFrame` | Browser chrome wrapper around a screenshot |
| `StatReveal` | Animated counter (0 → 66,554) |
| `TerminalAnimation` | Typewriter error / code reveal |
| `ComparisonSlide` | Left-vs-right layout (before / after) |
| `ProgressBar` | Animated fill bar |
| `CategoryPill` | Animated chip with stagger delay |
| `TitleCard` | Logo + title + subtitle |
| `FadeTransition` | Crossfade wrapper |
| `KenBurns` | Pan / zoom over a still image |

**Audio primitives:**

- `NarrationTrack` — plays narration MP3 inside its Sequence
- `MusicBed` — continuous music track with automatic ducking under narration (8-frame linear ramp)
- `SFXCue` — one-shot sound effect anchored at a specific second within its scene
- `useDucking` — pure volume-curve hook, testable separately from Remotion

**Example scenes:**

- `ExampleScene.tsx` — minimal title card + stat reveal
- `KitchenSink.tsx` — 20-second reel exercising every shipped component in sequence (terminal → screenshot → stats → pills → comparison)

**Helper scripts** (at the skill root):

- `scripts/scaffold.sh <target>` — copy template into a new project
- `scripts/measure-audio.sh <dir> [--json]` — ffprobe duration + frame counts
- `scripts/cleanup.sh [--dry-run] [--older-than-days N]` — delete old `video_*.mp4` renders

## Manual workflow (without Claude)

```bash
# 1. Scaffold
bash ~/.claude/skills/claude-remotion-skill/scripts/scaffold.sh ~/my-video

# 2. Drop assets
cd ~/my-video
cp ~/my-screenshots/*.png assets/screenshots/
cp ~/my-narration/*.mp3 assets/audio/narration/
cp ~/my-music.mp3 assets/audio/music/

# 3. Measure narration durations
bash ~/.claude/skills/claude-remotion-skill/scripts/measure-audio.sh assets/audio/narration

# 4. Edit manifest.json — set scene durations to match measured audio

# 5. Install + preview
npm install
npx remotion preview

# 6. Render
npx remotion render src/index.ts Main "output/video_$(date +%Y%m%d_%H%M%S).mp4"
```

See [SKILL.md](./SKILL.md) for the full manifest schema and conventions.

## Pairing with sibling skills

**Need narration?** Use [`claude-polly-skill`](https://github.com/cmak34/claude-polly-skill):

```
polly generate "Your narration text here" --voice Matthew --language en-US
cp output/polly_*.mp3 ~/my-video/assets/audio/narration/
```

**Need title-card art or backgrounds?** Use [`claude-mflux-skill`](https://github.com/cmak34/claude-mflux-skill):

```
generate an image of a dark cinematic gradient background, 1920x1080
cp output/mflux_*.png ~/my-video/assets/branding/
```

## Output + cleanup

Renders land in `<project>/output/` as `video_YYYYMMDD_HHMMSS.mp4`. Nothing is ever overwritten or auto-deleted.

Clean up old renders with the cleanup script:

```bash
bash ~/.claude/skills/claude-remotion-skill/scripts/cleanup.sh --dry-run
bash ~/.claude/skills/claude-remotion-skill/scripts/cleanup.sh
bash ~/.claude/skills/claude-remotion-skill/scripts/cleanup.sh --older-than-days 7
```

Only files matching `video_*.mp4` are touched.

## What this skill is NOT

- **Not a brief parser.** It doesn't read a client brief and plan scenes for you. Write the `manifest.json` yourself, or use a future `claude-video-director-skill`.
- **Not an asset generator.** Narration → use `claude-polly-skill`. Generative imagery → use `claude-mflux-skill`. This skill only composes what you provide.
- **Not aesthetic-opinionated.** Template ships grayscale theme tokens. Override colors/fonts in `src/theme.ts` — changes apply to all scenes.
- **Not for subtitle burn-in (v1).** Remotion + `@remotion/captions` + Polly speech-marks is the documented path; wiring is left to the user for now.

## Author

**Hugo Mak** — [cmak34@my.centennialcollege.ca](mailto:cmak34@my.centennialcollege.ca)

## Credits

- [Remotion](https://www.remotion.dev/) by Jonny Burger et al. — the programmatic video framework this skill is built on.
- Companion skills: [claude-polly-skill](https://github.com/cmak34/claude-polly-skill), [claude-mflux-skill](https://github.com/cmak34/claude-mflux-skill).
- [Anthropic Claude Code](https://claude.com/claude-code) for the skill integration framework.

## License

MIT — see [LICENSE](./LICENSE).
