package ui

import rl "vendor:raylib"
import "core:strings"

Button :: struct {
    bounds: rl.Rectangle,
    background_color: rl.Color,
    text: string,
    text_color: rl.Color,
    font_size: i32,
    draw: bool,
    has_border: bool,
    alignment: Screen_Alignment,
    has_activated: bool,
    on_click: proc(),
    // TODO: Add hover color
    // TODO: Add text hover color?
}

@(private)
buttons : [dynamic]^Button

create_button_with_text :: proc (
    background_color, text_color: rl.Color,
    text: string, font_size: i32,
    draw, has_border: bool,
    alignment: Screen_Alignment,
    callback: proc()
) -> ^Button {
    text_width: f32 = f32(rl.MeasureText(strings.clone_to_cstring(text, context.temp_allocator), font_size))

    window_width := f32(rl.GetScreenWidth())
    window_height := f32(rl.GetScreenHeight())

    pos_x, pos_y: f32;

    switch alignment {
        case .TOP_LEFT, .MIDDLE_LEFT, .BOTTOM_LEFT:
            pos_x = SCREEN_ALIGNMENT_PADDING
        case .TOP_CENTRE, .MIDDLE_CENTRE, .BOTTOM_CENTRE:
            pos_x = (window_width / 2) - (text_width / 2) - BUTTON_HORIZONTAL_PADDING
        case .TOP_RIGHT, .MIDDLE_RIGHT, .BOTTOM_RIGHT:
            pos_x = window_width - SCREEN_ALIGNMENT_PADDING - text_width - 2*BUTTON_HORIZONTAL_PADDING
    }

    switch alignment {
        case .TOP_LEFT, .TOP_CENTRE, .TOP_RIGHT:
            pos_y = SCREEN_ALIGNMENT_PADDING
        case .MIDDLE_LEFT, .MIDDLE_CENTRE, .MIDDLE_RIGHT:
            pos_y = (window_height / 2) - (f32(font_size) / 2) - BUTTON_VERTICAL_PADDING
        case .BOTTOM_LEFT, .BOTTOM_CENTRE, .BOTTOM_RIGHT:
            pos_y = window_height - SCREEN_ALIGNMENT_PADDING - f32(font_size) - 2*BUTTON_VERTICAL_PADDING
    }

    new_button := new(Button)
    new_button^ = Button {
        bounds = rl.Rectangle {
            pos_x,
            pos_y,
            // TODO - Add 9 default positions and change the coords accordingly
            f32(text_width) + 2*BUTTON_HORIZONTAL_PADDING,
            f32(font_size) + 2*BUTTON_VERTICAL_PADDING
        },
        background_color = background_color,
        text = text,
        text_color = text_color,
        font_size = font_size,
        draw = draw,
        has_border = has_border,
        has_activated = false,
        on_click = callback,
    }

    append(&buttons, new_button)
    return new_button
}

check_for_button_clicks :: proc () { // TODO: Rename na check_button_actions?? alneki? Ker zj gledat tut hover, eventually tut clicked ampak not released type shi
    mouse_position := rl.GetMousePosition()
    any_button_hovered := false
    for btn in buttons {
        if rl.CheckCollisionPointRec(mouse_position, btn.bounds) {
            if !btn.draw {
                continue
            }

            any_button_hovered = true
            rl.SetMouseCursor(.POINTING_HAND)

            if rl.IsMouseButtonPressed(.LEFT) && !btn.has_activated {
                btn.bounds.y += BUTTON_ACTIVATION_OFFSET
                btn.has_activated = true
            }

            if rl.IsMouseButtonReleased(.LEFT) {
                if btn.has_activated {
                    btn.bounds.y -= BUTTON_ACTIVATION_OFFSET
                    btn.has_activated = false
                }
                btn.on_click()
                return // Return to prevent clicking on overlapping (hidden) buttons. Only one click happens
            }
        } else if btn.has_activated {
            btn.bounds.y -= BUTTON_ACTIVATION_OFFSET
            btn.has_activated = false
        }
    }

    if !any_button_hovered {
        rl.SetMouseCursor(.DEFAULT)
    }
}

draw_buttons :: proc() {
    for btn in buttons {
        if !btn.draw {
            continue
        }
        // TODO: If multiple buttons have the same placement, align button n to the edge of button n-1 + ADJACENT_BUTTON_GAP
        // Default padding: l12, t8, r12, b8
        rl.DrawRectangleRec(btn.bounds, btn.background_color)
        if btn.has_border {
            rl.DrawRectangleLinesEx(btn.bounds, 3.0, rl.BLACK)
        }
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

// TODO - Message, Warning, Error popups
// Also use some default error font
// TODO: Make Popup_Type and Popup_Actions enums @(private="file")
Popup_Type :: enum {
    Message,
    Warning,
    Error,
    Success, // Green bg alneki? idk
}

Popup_Actions :: enum {
    Ok,
    Retry,
    Cancel,
    Ok_Retry,
    Ok_Cancel,
    Cancel_Retry,
    Ok_Cancel_Retry,
}

// TODO: Ta funkcija bo vrjetn overloaded za specific cases
display_message :: proc (message: string, type: Popup_Type, actions: Popup_Actions) {

}
