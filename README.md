# sdl3-at

At bindings for the SDL3 calls used by Warlock’s spell HUD. The package exposes the C names for window and renderer setup, keyboard and quit events, BMP surfaces, textures, 2D drawing, and reading rendered pixels. The At compiler checks the declarations against the installed SDL header. [Declarations](src/index.at)

## Use it

Install the native SDL 3.2 or later development library and pkg-config. On macOS, `brew install sdl3 pkg-config` supplies both. From your At project, check that the SDK is visible and add the binding.

```sh
pkg-config --modversion sdl3
ap add phiblade/sdl3-at
```

This `src/main.at` checks whether SDL can initialize video and reports the native error if it fails.

```text
import sdl3 as sdl, stdio

if sdl.SDL_Init(sdl.SDL_INIT_VIDEO):
    sdl.SDL_Quit()
    0
else:
    stdio.fputs(sdl.SDL_GetError(), stdio.stderr)
    stdio.fputc(b"\n", stdio.stderr)
    1
```

Build with `ap build` and run `./bin/main`. The binding’s manifest supplies the native SDL compiler and linker flags through pkg-config. [Manifest](ap.yml)
