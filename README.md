# sdl3-at

An alpha binding for SDL3 windowing, 2D rendering, events, gamepads, and optional SDL3_ttf text. Window setup, event handling, BMP loading, and rendering expose checked exceptions. Use `sdl.Window`, `sdl.Event`, `sdl.EventKeyDown`, and `sdl.destroyWindow` directly. Releasing a handle and quitting SDL return `Void`. `sdl.getEnv` returns a borrowed pointer or null. The native `SDL_*` names are also available. At checks their declarations against the installed SDL header. [Checked calls](src/checked.at) · [Native declarations](src/raw.at)

## Use it

Use [At with explicit returns](https://github.com/phiblade/at/pull/60) or later and [ap](https://github.com/phiblade/ap).

Install the native SDL 3.2 or later development library and pkg-config. On macOS, `brew install sdl3 pkg-config` supplies both. From your At project, check that the SDK is visible and add the binding.

```sh
pkg-config --modversion sdl3
ap add phiblade/sdl3-at --as sdl
```

This `src/main.at` propagates a video initialization failure with `?` and prints SDL’s diagnostic at the entry point.

```text
import * as stdio from "stdio"
import * as sdl from "sdl"

start := (): Int throws sdl.Error =>
    sdl.init(sdl.InitVideo)?
    sdl.quit()
    return 0

start() ?:
    sdl.Error: (error: sdl.Error): Int =>
        stdio.fputs(error.operation, stdio.stderr)
        stdio.fputs(": ", stdio.stderr)
        stdio.fputs(error.message, stdio.stderr)
        stdio.fputc(b"\n", stdio.stderr)
        return 1
```

Build with `ap build` and run `./bin/main`. The binding’s manifest supplies the native SDL compiler and linker flags through pkg-config. [Manifest](ap.yml)

## Error handling

Each checked call uses SDL’s return value to detect failure. On failure, `sdl.Error` records the native operation name and copies up to 255 bytes of the UTF-8 message from `SDL_GetError()`. That copy survives other SDL calls during `*:` cleanup.

`sdl.pushEvent(event)?` returns `true` when SDL queues the event. It returns `false` when SDL declines it without a diagnostic, such as when a filter rejects it. A queue error with a diagnostic throws `sdl.Error`. An unset environment variable is also ordinary absence and `sdl.getEnv(name)` returns a null pointer.

Read the two sticks independently with `gamepadAxis` using `PadLeftX`, `PadLeftY`, `PadRightX` and `PadRightY`. Compare keyboard event keys with `KeyUp`, `KeyDown`, `KeyLeft` and `KeyRight` for the arrow keys and `KeySpace` for the space bar.

`gamepadJoystick(pad)?` borrows the underlying joystick while its gamepad is open. `setVirtualAxis` and `setVirtualButton` raise checked errors on failure. Call `updateGamepads()` to publish the new virtual state before sampling it.

`getGamepads()?` returns an owned list of IDs, including an empty list when no gamepads are connected. Release it with `freeGamepads`. Each successful `openGamepad(id)?` also needs a matching `closeGamepad`. `findOpenGamepad(id)` borrows a handle and returns zero when none is open.

## Render with owned resources

```text
import * as sdl from "sdl"

paint := (renderer: ~sdl.Renderer@, texture: ~sdl.Texture@): Void throws sdl.Error =>
    sdl.drawColor(renderer, {r = 24, g = 67, b = 71, a = 255})?
    sdl.renderClear(renderer)?
    sdl.renderTexture(renderer, texture, 0, 0)?
    sdl.renderPresent(renderer)?

frame := (renderer: ~sdl.Renderer@, path: CChar@): Void throws sdl.Error =>
    texture := sdl.loadTextureBMP(renderer, path)?
    paint(renderer, texture) ?*: sdl.destroyTexture(texture)
```

`loadTextureBMP` releases its intermediate surface on every exit. The caller owns the texture. `drawColor` accepts an SDL color by value, so a caller can choose a color before making the draw call.

## Uploading pixels

Use `sdl.createTexture(renderer, sdl.PixelFormatRGBA32, sdl.TextureAccessStreaming, w, h)?` for an RGBA byte buffer. Pass a pointer to the first pixel and the number of bytes between rows to `sdl.updateTexture(texture, 0, pixels, pitch)?`. For a partial upload, pass a rectangle pointer in place of `0` and point the pixels at the start of that region. The caller owns the buffer and releases the texture with `sdl.destroyTexture(texture)`. Both checked calls copy SDL's diagnostic on failure.

## SDL3_ttf

Add `sdl3-ttf` to your application’s `pkg-config` list and import `"sdl/ttf"`. Core-only applications require SDL3 alone. After initializing SDL, call `ttf.init()?`, open a font, and create a text engine for the renderer. Keep the renderer, engine, and font alive while their text is in use.

```text
import * as sdl from "sdl"
import * as ttf from "sdl/ttf"

label := (engine: ~ttf.TextEngine@, font: ~ttf.Font@): Void throws sdl.Error =>
    text := ttf.createText(engine, font, "Warlock")?
    ttf.drawText(text, 12, 8) ?*: ttf.destroyText(text)
```

`textSize(text)?` returns width and height by value, and `setText(text, value)?` updates a UTF-8 string. Destroy text before closing its font or destroying its engine. Destroy a renderer text engine before its renderer. Pair each successful `ttf.init()?` with `ttf.quit()`. TTF operations report the same copied `sdl.Error` diagnostic as core operations. [Complete resource lifecycle](tests/ttf/src/main.at)

## SDK coverage

With SDL 3.2.10 and SDL3_ttf 3.2.2, the binding declares 56 of 1,234 public SDL functions and 11 of 117 TTF functions. The inventory counts distinct `SDL_*` and `TTF_*` function declarations marked `SDL_DECLSPEC` and `SDLCALL` in the installed public headers. [SDL declarations](src/raw.at) · [TTF declarations](src/ttf/native.at)

| Area | Available in At | Remaining examples |
| --- | --- | --- |
| Video and 2D rendering | Window/renderer lifetime, drawing, color, scaling, texture creation, pixel uploads, rotation and BMP round trips | Render targets, custom geometry, general surface formats and GPU commands |
| Input and events | Poll, wait, push, event filters, keyboard state, gamepad enumeration and virtual controls | Mouse and touch events, richer window events and gamepad remapping |
| Text | Font lifetime, renderer text engines, UTF-8 text creation, updates, measurements and drawing | Shaping controls, font fallback, GPU and surface text engines |
| Other SDL subsystems | Timers, base path, environment lookup and selected properties | Audio, storage, haptics and camera APIs |

Run `sh tests/run.sh` for both core build profiles. Pass a TrueType or OpenType font, for example `sh tests/run.sh /path/to/font.ttf`, to also run the TTF and BMP round trips with the SDL dummy video driver.
