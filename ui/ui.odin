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

@(private="file")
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

delete_button :: proc(button: ^Button) {
    for btn, index in buttons {
        if btn == button {
            ordered_remove(&buttons, index)
            free(button)
        }
    }
}

delete_buttons :: proc() {
    delete(buttons)
}

check_button_actions :: proc () {
    any_button_hovered := false
    for btn in buttons {
        if rl.CheckCollisionPointRec(rl.GetMousePosition(), btn.bounds) {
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
        // Če ma .TOP alpa .BOTTOM grejo gumbi left to right, če pa .MIDDLE pa top to bottom maybe? Ehh idk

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

default_text_rectangle_padding_x: i32 = 24
default_text_rectangle_padding_y: i32 = 20

// TODO: Use Text_Alignment enum in param
// TODO: Add Function that uses Screen_Alignment enum instead of pos_x, pos_y -> Figure out position inside this file
// TODO: Add option to make a rectangle slightly transparent when hovered, so things behind it can be clicked
draw_text_background :: proc(pos_x, pos_y: i32, background_color, text_color: rl.Color, text: cstring, font_size: i32, has_border, justify_center: bool) {
    offset_x, offset_y: i32 = 0, 0

    text_width: i32 = rl.MeasureText(text, font_size)
    line_count: i32 = i32(strings.count(string(text), "\n")) + 1

    rectangle_width := text_width + 2*default_text_rectangle_padding_x
    rectangle_height := line_count * font_size + 2*default_text_rectangle_padding_y
    if justify_center {
        // The rectangle will be drawn at: (pos_x - half the rectangle's width, pos_y - half the rectangle's height)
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
    rl.DrawText(text, rectangle_x + default_text_rectangle_padding_x, rectangle_y + default_text_rectangle_padding_y, font_size, text_color)
}

// Also use some default error font
// TODO: Make Popup_Type and Popup_Actions enums @(private="file")
@(private)
Popup_Type :: enum {
    Message,
    Warning,
    Error,
    Success,
}

Popup_Actions :: enum {
    None,
    Ok,
    Retry,
    Cancel,
    Ok_Retry,
    Ok_Cancel,
    Cancel_Retry,
    Ok_Cancel_Retry,
}

@(private="file")
Popup :: struct {
    bounds: rl.Rectangle,
    message: string,
    type: Popup_Type,
    actions: Popup_Actions,
    close_on_outside_click: bool,
}

@(private="file")
active_popup: Maybe(Popup)
ok_button, retry_button, cancel_button: ^Button

window_width := rl.GetScreenWidth()
window_height := rl.GetScreenHeight()
popup_padding: i32 = 32
popup_font_size: i32 = 32
@(private="file")
popup_max_width: i32 = window_width - 2*SCREEN_ALIGNMENT_PADDING;
@(private="file")
popup_max_height: i32 = window_height - 2*SCREEN_ALIGNMENT_PADDING;
@(private="file")
popup_text_max_width: i32 = popup_max_width - 2*popup_padding
@(private="file")
popup_text_length: i32
// TODO: Ta funkcija bo vrjetn overloaded za specific cases
// TODO: Add option/logic for popups to disappear after x amount of time, or after being clicked etc.
// TODO: Add dark background when opening popup. Blink background if you close_on_outside_click is false and you try to click outside.
// TODO: Add default time after which a popup disappears (Only if type is .None)
create_popup :: proc (message: string, type: Popup_Type, actions: Popup_Actions, close_on_outside_click: bool) {
    background_color, text_color: rl.Color;
    switch type {
        case .Message:
            background_color = rl.GRAY
            text_color = rl.BLACK
        case .Warning:
            background_color = rl.GOLD
            text_color = rl.BLACK
        case .Error:
            background_color = rl.RED
            text_color = rl.RAYWHITE
        case .Success:
            background_color = rl.LIME
            text_color = rl.RAYWHITE
    }

    line_count: i32 = i32(strings.count(message, "\n")) + 1
    width: i32 = rl.MeasureText(strings.clone_to_cstring(message), popup_font_size) + 2 * popup_padding
    height: i32 = line_count * popup_font_size + 2 * popup_padding

    popup_bounds := rl.Rectangle {
        x = f32((rl.GetScreenWidth() / 2) - (width / 2)),
        y = f32((rl.GetScreenHeight() / 2) - (height / 2)),
        width = f32(width),
        height = f32(height),
    }

    active_popup = Popup {
        bounds = popup_bounds,
        message = message,
        type = type,
        actions = actions,
        close_on_outside_click = actions == .None ? true : close_on_outside_click,
    }

    // Calculate number of text lines to draw
    popup_text_length = rl.MeasureText(strings.clone_to_cstring(message), popup_font_size)
    number_of_lines := 1
    lines: [dynamic]string
    defer delete(lines)
    for popup_text_length > popup_text_max_width {
        popup_text_length /= 2 // TODO: Kva pa vem čej / 2 the move...
        number_of_lines += 1
    }
}

// TODO - Popup with text box - will need callback param
create_dialog_popup :: proc() {

}

draw_popup :: proc() {
    if active_popup == nil {
        return
    }

    // TODO: Kva če je text height večji od popup_max_height? Scrollable text? Idk
    rl.DrawRectangle(window_width / 2, window_height / 2,)
}

check_popup_outside_click :: proc() {
    if active_popup != nil && rl.IsMouseButtonReleased(.LEFT) && !rl.CheckCollisionPointRec(rl.GetMousePosition(), active_popup.?.bounds) && active_popup.?.close_on_outside_click {
        active_popup = nil
    }
}

delete_popup :: proc() {
    active_popup = nil
    // TODO - fukn vn popup buttons vn iz buttons

    if ok_button != nil {
        delete_button(ok_button)
    }
    if retry_button != nil {
        delete_button(retry_button)
    }
    if cancel_button != nil {
        delete_button(cancel_button)
    }
}
