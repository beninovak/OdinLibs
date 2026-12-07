package ui

@(private)
BUTTON_VERTICAL_PADDING :: 8

@(private)
BUTTON_HORIZONTAL_PADDING :: 12

@(private)
ADJACENT_BUTTON_GAP :: 24

@(private)
SCREEN_ALIGNMENT_PADDING :: 32

@(private)
BUTTON_ACTIVATION_OFFSET :: 4

// TODO: Decide on ALL CAPS or Capitalized enum values
Text_Alignment :: enum {
    LEFT, CENTRE, RIGHT
}

Screen_Alignment :: enum {
    TOP_LEFT, TOP_CENTRE, TOP_RIGHT,
    MIDDLE_LEFT, MIDDLE_CENTRE, MIDDLE_RIGHT,
    BOTTOM_LEFT, BOTTOM_CENTRE, BOTTOM_RIGHT,
}
