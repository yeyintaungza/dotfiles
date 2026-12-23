# Ghostty shaders

Collection from [hackrdotsh/ghostty-shaders](https://github.com/hackrdotsh/ghostty-shaders).

Enabled in `config`:

- `cursor_blaze.glsl` — smooth particle trail behind the cursor (animation only;
  does not recolor terminal text or background, uses the terminal's
  default cursor color, and draws no outer glow)

Other animation-only cursor shaders: `cursor_lightning.glsl`,
`smear_cursor_blocks.glsl`. The remaining shaders are visual effects that
modify colors/background.

To try another effect, swap the `custom-shader` line in `../config` to point at
another `.glsl` file in this directory, then reload Ghostty
(`Cmd+Shift+,`).

OmniWM's Quake terminal embeds libghostty and reads the Ghostty config only when
its Ghostty runtime starts. After changing `../config` or a shader, fully quit
and relaunch OmniWM for the change to apply in Quake Terminal (reloading the
standalone Ghostty app is not enough).
