package ui

import rl "vendor:raylib"
import "core:strings"

Button :: struct {
    bounds: rl.Rectangle,
    background_color: rl.Color,
    text: string,
    text_color: rl.Color,
    font_size: int,
    do_draw: bool,
    alignment: Screen_Alignment,
    on_click: proc(),
    // TODO: Add hover color
    // TODO: Add text alignment
}

@(private)
buttons : [dynamic]^Button

create_button_with_text :: proc (
    background_color, text_color: rl.Color,
    text: string, font_size: int,
    is_visible: bool,
    alignment: Screen_Alignment,
    callback: proc()
) -> ^Button {
    text_width: int = int(rl.MeasureText(strings.clone_to_cstring(text, context.temp_allocator), i32(font_size)))

    window_width := rl.GetScreenWidth()
    window_height := rl.GetScreenHeight()

    new_button := new(Button)
    new_button^ = Button {
        bounds = rl.Rectangle {
            // TODO - Add 9 default positions and change the coords accordingly
            f32(window_width) - SCREEN_ALIGNMENT_PADDING - f32(text_width) - 2*BUTTON_HORIZONTAL_PADDING,
            f32(window_height) - SCREEN_ALIGNMENT_PADDING - f32(font_size) - 2*BUTTON_VERTICAL_PADDING,
            f32(text_width) + 2*BUTTON_HORIZONTAL_PADDING,
            f32(font_size) + 2*BUTTON_VERTICAL_PADDING
        },
        background_color = background_color,
        text = text,
        text_color = text_color,
        font_size = font_size,
        do_draw = is_visible,
        on_click = callback,
    }

    append(&buttons, new_button)
    return new_button
}

check_for_button_clicks :: proc () {
    mouse_position := rl.GetMousePosition()
    for btn in buttons {
        if btn.do_draw && rl.IsMouseButtonReleased(.LEFT) && rl.CheckCollisionPointRec(mouse_position, btn.bounds) {
            btn.on_click()
            return
        }
    }
}

draw_buttons :: proc() {
    for btn in buttons {
        if !btn.do_draw {
            continue
        }
        // TODO: If multiple buttons have the same placement, align button n to the edge of button n-1 + ADJACENT_BUTTON_GAP
        // Default padding: l12, t8, r12, b8
        rl.DrawRectangleRec(btn.bounds, btn.background_color)
        rl.DrawText(
            strings.clone_to_cstring(btn.text),
            i32(btn.bounds.x) + BUTTON_HORIZONTAL_PADDING,
            i32(btn.bounds.y) + BUTTON_VERTICAL_PADDING,
            i32(btn.font_size),
            btn.text_color
        )
    }
}

delete_buttons :: proc() {
    delete(buttons)
}

default_text_rectangle_padding_x: i32 = 24
default_text_rectangle_padding_y: i32 = 20
// The rectangle will be drawn at: (pos_x - half the rectangle's width, pos_y - half the rectangle's height)
// TODO: Use Text_Alignment enum in param
// TODO: Add Function that uses Screen_Alignment enum instead of pos_x, pos_y -> Figure out position inside this file
draw_text_background :: proc(pos_x, pos_y: i32, background_color, text_color: rl.Color, text: string, font_size: i32, has_border, justify_center: bool) {
    offset_x, offset_y: i32 = 0, 0

    text_width: i32 = rl.MeasureText(strings.clone_to_cstring(text, context.temp_allocator), font_size)
    line_count: i32 = i32(strings.count(text, "\n")) + 1 // TODO: Prever za platform specifi newline ( a je \n al \n\r)

    rectangle_width := text_width + 2*default_text_rectangle_padding_x
    rectangle_height := line_count * font_size + 2*default_text_rectangle_padding_y
    if justify_center {
        offset_x = rectangle_width / 2
        offset_y = rectangle_height / 2
    }
    rectangle_x := pos_x - offset_x
    rectangle_y := pos_y - offset_y
    bg_rectangle := rl.Rectangle {
        f32(rectangle_x), f32(rectangle_y), f32(rectangle_width), f32(rectangle_height)
    }

    rl.DrawRectangleRec(bg_rectangle, background_color)
    if has_border {
        rl.DrawRectangleLinesEx(bg_rectangle, 3.0, rl.BLACK)
    }
    rl.DrawText(strings.clone_to_cstring(text), rectangle_x + default_text_rectangle_padding_x, rectangle_y + default_text_rectangle_padding_y, font_size, text_color)
}
