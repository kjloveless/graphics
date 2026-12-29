const std = @import("std");
const sdl = @import("sdl");

pub fn main() !void {
    // initialize sdl video
    if (!sdl.SDL_Init(sdl.SDL_INIT_VIDEO)) {
        return error.SDLInitFailed;
    }
    defer sdl.SDL_Quit();

    // window width and height
    var width: c_int   = 800;
    var height: c_int  = 600;
    const color       = 0xffffdfdf;

    // initialize window + make resizable
    const window = sdl.SDL_CreateWindow(
        "are we having fun yet?",
        width,
        height,
        sdl.SDL_WINDOW_RESIZABLE,
    ) orelse return error.WindowFailed;
    defer sdl.SDL_DestroyWindow(window);
    _ = sdl.SDL_RaiseWindow(window);

    // create draw surface
    var draw_surface: ?*sdl.SDL_Surface = null;

    // initialize render variables
    var running = true;
    var event: sdl.SDL_Event = undefined;
    while (running) {
        while (sdl.SDL_PollEvent(&event)) {
            if (event.type == sdl.SDL_EVENT_QUIT) {
                running = false;
            } else if (event.type == sdl.SDL_EVENT_WINDOW_RESIZED) {
                if (draw_surface != null) {
                    sdl.SDL_DestroySurface(draw_surface);
                }
                draw_surface = null;
                width = event.window.data1;
                height = event.window.data2;
            }
        }

        if (!running) {
            break;
        }

        if (draw_surface == null) {
            draw_surface = sdl.SDL_CreateSurface(width, height,
                sdl.SDL_PIXELFORMAT_RGBA32);
            _ = sdl.SDL_SetSurfaceBlendMode(draw_surface, sdl.SDL_BLENDMODE_NONE);
        }

        const rect = sdl.SDL_Rect{.x = 0, .y = 0, .w = width, .h = height};
        _ = sdl.SDL_BlitSurface(draw_surface, &rect, sdl.SDL_GetWindowSurface(window), &rect);
        
        const surface = draw_surface orelse return error.NoSurface;
        const pixels: [*]u32 = @ptrCast(@alignCast(surface.pixels));

        const w: usize = @intCast(width);
        const h: usize = @intCast(height);

        @memset(pixels[0 .. w * h], color);

        _ = sdl.SDL_UpdateWindowSurface(window);
    }
}
