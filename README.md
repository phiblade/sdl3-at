# sdl3-at

At bindings for the SDL3 calls used by Warlock’s spell HUD. Window setup, event handling, BMP loading, and rendering expose checked exceptions. Use `sdl.Window`, `sdl.Event`, `sdl.EventKeyDown`, and `sdl.destroyWindow` directly. Releasing a handle and quitting SDL return `Void`. `sdl.getEnv` returns a borrowed pointer or null. The native `SDL_*` names are also available. At checks their declarations against the installed SDL header. [Checked calls](src/checked.at) · [Native declarations](src/raw.at)

## Use it

Use At revision `d517191` or later for the unified function and callback declarations. [At compiler revision](https://github.com/phiblade/at/commit/d517191ae445bf4ded74eaff064f6b5e50d48d7a)

Install the native SDL 3.2 or later development library and pkg-config. On macOS, `brew install sdl3 pkg-config` supplies both. From your At project, check that the SDK is visible and add the binding.

```sh
pkg-config --modversion sdl3
ap add phiblade/sdl3-at
```

This `src/main.at` propagates a video initialization failure with `?` and prints SDL’s diagnostic at the entry point.

```text
import sdl3 as sdl
import stdio

start := (): Int =>
    sdl.init(sdl.InitVideo)?
    sdl.quit()
    0

start() ?:
    sdl.Error: (error: sdl.Error) =>
        stdio.fputs(error.operation, stdio.stderr)
        stdio.fputs(": ", stdio.stderr)
        stdio.fputs(error.message, stdio.stderr)
        stdio.fputc(b"\n", stdio.stderr)
        1
```

Build with `ap build` and run `./bin/main`. The binding’s manifest supplies the native SDL compiler and linker flags through pkg-config. [Manifest](ap.yml)

## Error handling

Each checked call uses SDL’s return value to detect failure. On failure, `sdl.Error` records the native operation name and copies up to 255 bytes of the UTF-8 message from `SDL_GetError()`. That copy survives other SDL calls during `*:` cleanup.

`sdl.pushEvent(event)?` returns `true` when SDL queues the event. It returns `false` when SDL declines it without a diagnostic, such as when a filter rejects it. A queue error with a diagnostic throws `sdl.Error`. An unset environment variable is also ordinary absence and `sdl.getEnv(name)` returns a null pointer.

Run the binding tests with `(cd tests && ap build && ./bin/main)`.

`getGamepads()?` returns an owned list of IDs, including an empty list when no gamepads are connected. Release it with `freeGamepads`. Each successful `openGamepad(id)?` also needs a matching `closeGamepad`. `findOpenGamepad(id)` borrows a handle and returns zero when none is open.

For SDL3_ttf text handles, add `sdl3-ttf` to the application's `pkg-config` list and import `sdl.ttf as ttf`. The core SDL binding requires only SDL3.
