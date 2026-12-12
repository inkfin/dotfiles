---
name: game-playtest
description: Build and refine a playable Godot or Unreal slice through real controls, visual review, state traces and optional balance simulations. Use for gameplay iteration, difficulty tuning and regression tests.
---

# Build, play, improve

1. Honor the existing engine and project rules. For an unconstrained new prototype prefer Godot 4. State a player goal, a design intent, a failure/retry path and one observable sign of improvement. Build the smallest playable route from start through feedback to retry. Use placeholders until the loop works.
2. Inspect available launch, input, capture and state tools. Prefer existing project tests. For Godot use a running game with input/replay and screenshots via an available bridge such as HybridIndie, or a project test scene driving input actions. For Unreal use a test map, PIE (Play In Editor), runtime input and automation tests. Verify tests matched and ran. Editor views and headless logic checks alone cannot demonstrate visual play.
3. Establish a baseline. Give the scenario a name, reset point, seed where supported, readiness signal and timeout. Pin build, device, resolution and physics tick settings. Log input ticks, transitions, positions and outcomes. Capture the moments before, during and after the issue. Keep diagnostic checkpoints separate from a complete journey using ordinary controls without teleporting or forcing success.
4. Play the intended route, a plausible mistake and recovery. Inspect the actual frames alongside the trace. Look for unclear goals, delayed feedback, camera occlusion, dead time, exploits and accidental difficulty. Choose the most consequential observed issue. Predict how one small change should affect it and what must stay intact.
5. Change one cause, replay identical inputs, then vary timing or try an unseen route. Compare with the baseline. Keep an improvement only if the goal and guardrails hold. Revert only your own failed experiment. Repeat until the goal holds, the agreed budget is reached, or further attempts require missing evidence. Preserve the best verified build.
6. Report how to run it, what was actually played, before/after evidence, remaining regressions and subjective questions for human players. If runtime access is missing, run available checks and explicitly mark unplayed paths.

## When difficulty is the question

Use a fast runner sharing production rules. Check a few outcomes against real gameplay first. Model several policies such as cautious, rushed and late-reacting. Start small, then scale cheap simulations as needed. Compare the same seeds before and after. Reserve fresh seeds for confirmation. For each segment count entrants, failures, timeouts and retries. Compare failure rates among entrants by policy and inspect outlier replays. Preserve intended challenge and check for shortcuts. Simulations measure those policies, not human enjoyment.

## Example experiment

For a jump that feels unresponsive, record press, ledge exit, grounded state, takeoff and landing ticks. Sweep presses around ledge exit. If late presses are dropped, try a short grace interval. Verify an intentional late jump works, a much later press fails and a second midair jump remains impossible. Replay from spawn and inspect camera and landing feedback.

Keep one row per trial in the project's test output, for example:

`build | scenario | seed/policy | input replay | expected | observed | frame/trace paths | change | verdict`
