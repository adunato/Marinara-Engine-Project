# CR079 replay contract

## Canonical changes

- Marinara-Engine: `27f561911a`, based on parked local `main` at `743be3a042`. Branch `change/CR079-otome-real-setting-looks` is published; local `main` contains the fix. Do not move the intentionally parked remote `origin/main` as part of this CR.
- Marinara-Agents: `e2ff2538b98f42b45e10d8281d1dd0da2962a45b`, based on CR078 (`19b421d56`). Branch `change/CR079-otome-real-setting-looks` and fork `main` are published. Otome Hearth 0.49.6 and the fork catalogue are rebuilt.

The Agents change follows CR078 (`19b421d56`) and CR077. The Engine installer fix is independent of the older parked fork CR stack.

## Behavior to retain

- Every Otome character look uses the softly lit room framing, including look calls with `matte: true`. Looks do not add matte-cleanup negatives or exclude scenery.
- Look and expression cut-outs request the Engine's AI background remover. Unknown or pre-revision-2 cleanup hosts fail the cut-out; Home and reader fallback preserve the original image. A failed status request must never select `auto` for a look.
- Figurines, kittens and stickers retain their flat-matte prompts and built-in cleanup, with legacy `auto` on older hosts. The shared cut-out queue must keep this per-image distinction when a run queues looks and stickers together.
- Figurine negative tags retain the old scenery/background exclusions; changes to look negatives must not change this shared art behavior.
- The installer pins `torch<2.6` and `torchvision<0.21` for CPU, macOS and custom index URLs. The skip-Torch override is unchanged. Normal reruns apply the pins to reused environments.

The pin supports backgroundremover's legacy checkpoint and its `torch.load` call without a `weights_only` argument. Lift it only when the model loader or checkpoint format supports newer PyTorch defaults.

## Integration touchpoints

Agents: Otome prompt builders, shared cut-out client and queue, run/sticker/kitten/figurine callers, speaker sprite display, Otome package version/build script and changelog. Rebuild the package and regenerate the fork catalogue after replay; never hand-edit bundles or catalogue hashes.

Engine: `scripts/install-backgroundremover.mjs` and the sprite-cleanup section in `docs/TROUBLESHOOTING.md`. The Python runtime and model are local user data, not source artifacts. Install them separately after integration.

## Proof

See [VALIDATION.md](VALIDATION.md) for commands, versions, result counts, runtime/API evidence and remaining manual checks. Engine installation, primary build and real U²-Net inference passed without a Torch load override. Source review found and resolved matte-art routing and browser fallback defects.
