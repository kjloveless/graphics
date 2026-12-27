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

    // initialize window + make resizable
    const window = sdl.SDL_CreateWindow(
        "are we having fun yet?",
        width,
        height,
        sdl.SDL_WINDOW_RESIZABLE,
    ) orelse return error.WindowFailed;
    defer sdl.SDL_DestroyWindow(window);

    // initialize renderer
    const renderer = sdl.SDL_CreateRenderer(
        window,
        null,
    ) orelse return error.RendererFailed;
    defer sdl.SDL_DestroyRenderer(renderer);

    // initialize render variables
    var running = true;
    var event: sdl.SDL_Event = undefined;
    var x: f32 = 0;
    while (running) {
        while (sdl.SDL_PollEvent(&event)) {
            if (event.type == sdl.SDL_EVENT_QUIT) {
                running = false;
            } else if (event.type == sdl.SDL_EVENT_WINDOW_RESIZED) {
                width = event.window.data1;
                height = event.window.data2;
                break;
            }
        }

        // set background window color
        _ = sdl.SDL_SetRenderDrawColor(
            renderer, 223, 223, 255, 255,
        );
        _ = sdl.SDL_RenderClear(renderer);

        // create rect and color
        const rect = sdl.SDL_FRect{
            .x = x,
            .y = 250,
            .w = 100,
            .h = 100,
        };

        _ = sdl.SDL_SetRenderDrawColor(
            renderer, 255, 100, 80, 255,
        );
        _ = sdl.SDL_RenderFillRect(renderer, &rect);

        // draw renderer to window
        _ = sdl.SDL_RenderPresent(renderer);

        // walk the rect across the screen; left -> right
        x += 2;
        if (x > @as(f32, @floatFromInt(width))) x = 0;
        sdl.SDL_Delay(16);
    }
}
