---
name: sound-effects
description: Source, audition and integrate free licensed sound effects (SFX, 音效) for apps, games, websites, videos and animations. Use whenever adding or polishing audio cues, even within a larger build where the user never explicitly asks for sound design. Excludes music, speech and audio synthesis lessons.
---

# Sound effects

For anything meant to be handed over, published or played by others, use licensed samples. Reuse suitable cleared project or user assets first, then search free libraries. Never hand-code final cues with oscillators, frequency sweeps, generated noise or synthesized WAVs, even as a fallback. Web Audio is fine for sample playback and mixing. Reserve procedural tones for explicit synthesis requests or disposable internal tests. Replace test tones before delivery.

## Choose a sound

- Match the action, material, mood and frequency of use. Search in concrete terms such as `soft dry tactile switch`, `short fabric swish` or `muted wooden pop`. Keep frequent interactions quiet and short. Save richer tails for rare milestones.
- Start with [Kenney Interface Sounds](https://kenney.nl/assets/interface-sounds) for a coherent UI or game set. Try [Mixkit](https://mixkit.co/free-sound-effects/) for designed transitions and alerts, [Pixabay](https://pixabay.com/sound-effects/) for broad coverage, and [Freesound](https://freesound.org/) for specific materials, field recordings and variations.
- Compare plausible candidates at similar perceived loudness against the actual action. Prefer a consistent family. For example, try two related switch samples for on/off and replay them rapidly to catch fatigue. Ratings and filenames cannot establish fit.

## Clear and integrate

- Check the original asset or pack license for the intended use, edits, commercial release and redistribution, including exposed files in public repos or templates. Prefer CC0. Check Freesound per clip and the applicable site terms for Mixkit and Pixabay. Skip unclear grants. For a standalone sound delivery, require permission to redistribute the audio itself.
- Record the local filename, title, creator, source URL, license link and edits in existing project credits or a small asset manifest. Include required attribution where recipients can see it.
- Download through permitted channels and package only selected clips locally. If access or licensing fails, try another library. If none works, report the missing cue and leave it silent. Never silently substitute generated tones.
- Trim leading silence without clipping the attack, fade abrupt cuts and balance levels by ear. Align the audible impact to the event. Check the packaged result for playback, latency, overlapping triggers, clipping and mute behavior where applicable.
- If listening is unavailable, verify decoding, timing and levels where possible. Explicitly flag the missing listening check and identify the clips for review.
