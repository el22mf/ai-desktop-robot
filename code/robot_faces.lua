-- robot_faces.lua
-- Cute, friendly expressions for the UNIHIKER K10 LCD.
-- Run with: robot_faces.lua happy
-- Expressions: happy, thinking, shocked, sad
-- Added: optional status argument to display a small status bar at the bottom.
-- Improved: robust display initialization to avoid partial-top-only updates on boot.

local bm = require('board_manager')
local display = require('display')
local delay = require('delay')

local panel_handle, io_handle, w, h, panel_if, pixel_format =
    bm.get_display_lcd_params('display_lcd')

w = math.floor(w or 0)
h = math.floor(h or 0)

local expression = 'happy'
local status = nil

if args and args.expression then
    expression = string.lower(tostring(args.expression))
end
if args and args.status then
    status = tostring(args.status)
else
    -- Ensure the status bar appears automatically for common expressions
    if expression == 'thinking' then
        status = 'thinking'
    elseif expression == 'happy' then
        status = 'ready'
    end
end

-- Reserve this many pixels at the bottom for the status bar.
local STATUS_HEIGHT = 56
if STATUS_HEIGHT < 40 then
    STATUS_HEIGHT = 40
end

-- Face drawing area height (do not draw face into the status bar)
local face_h
if status and status ~= '' then
    face_h = math.max(0, h - STATUS_HEIGHT)
else
    face_h = h
end

-- Robust init: try multiple times and detect swapped geometry.
local function try_display_init(p_handle, io_h, lw, lh, p_if, p_format)
    local max_attempts = 3
    local attempt = 1
    while attempt <= max_attempts do
        local ok, err = pcall(display.init, p_handle, io_h, lw, lh, p_if, p_format)
        if ok then
            -- small settle delay
            delay.delay_ms(40)
            -- check reported display size
            local dw = display.width or 0
            local dh = display.height or 0
            if dw == lw and dh == lh then
                return true
            end
            -- If driver reports swapped dims, try swapping and re-init once
            if dw == lh and dh == lw then
                pcall(display.deinit)
                local ok2, err2 = pcall(display.init, p_handle, io_h, lh, lw, p_if, p_format)
                if ok2 then
                    delay.delay_ms(40)
                    return true
                end
            end
            -- If sizes mismatch but init succeeded, still accept (driver may handle mapping)
            return true
        else
            -- wait and retry
            delay.delay_ms(150)
            attempt = attempt + 1
        end
    end
    return false, 'display.init failed after retries'
end

local function safe_init()
    local ok, err = try_display_init(panel_handle, io_handle, w, h, panel_if, pixel_format)
    if not ok then
        error(err or 'display init failed')
    end
end

local ok, err = pcall(function()

    safe_init()

    -- Clear full screen background (dark)
    display.begin_frame({
        clear = true,
        color = '#101827'
    })

    local cx = math.floor(w / 2)
    local s = math.min(w, face_h)

    -- =========================================================
    -- FACE PROPORTIONS (use face_h so face remains above status)
    -- =========================================================

    local eye_x = math.floor(s * 0.20)
    local eye_y = math.floor(face_h * 0.34)

    local eye_r = math.floor(s * 0.105)
    local pupil_r = math.floor(s * 0.040)

    local mouth_y = math.floor(face_h * 0.66)

    -- =========================================================
    -- COLOURS
    -- =========================================================

    local white = '#ffffff'
    local cyan = '#5edcff'
    local pink = '#ff8fb3'
    local black = '#101827'

    -- =========================================================
    -- HAPPY
    -- =========================================================

    if expression == 'happy' then

        -- Eyes
        display.fill_circle(
            cx - eye_x,
            eye_y,
            eye_r,
            white
        )

        display.fill_circle(
            cx + eye_x,
            eye_y,
            eye_r,
            white
        )

        -- Pupils
        display.fill_circle(
            cx - eye_x,
            eye_y,
            pupil_r,
            cyan
        )

        display.fill_circle(
            cx + eye_x,
            eye_y,
            pupil_r,
            cyan
        )

        -- Soft pink cheeks
        local cheek_x = math.floor(s * 0.25)
        local cheek_y = mouth_y - math.floor(s * 0.09)
        local cheek_r = math.floor(s * 0.025)

        display.fill_circle(
            cx - cheek_x,
            cheek_y,
            cheek_r,
            pink
        )

        display.fill_circle(
            cx + cheek_x,
            cheek_y,
            cheek_r,
            pink
        )

        -- Smooth curved smile
        local smile_radius = math.floor(s * 0.15)
        local smile_thickness = math.floor(s * 0.035)

        display.fill_arc(
            cx,
            mouth_y - math.floor(s * 0.01),
            smile_radius - smile_thickness,
            smile_radius,
            0,
            180,
            cyan
        )


    -- =========================================================
    -- THINKING
    -- =========================================================

    elseif expression == 'thinking' then

        -- Eyes
        display.fill_circle(
            cx - eye_x,
            eye_y,
            eye_r,
            white
        )

        display.fill_circle(
            cx + eye_x,
            eye_y,
            eye_r,
            white
        )

        -- Pupils looking upward and slightly to the right
        local look_x = math.floor(s * 0.025)
        local look_y = math.floor(s * 0.025)

        display.fill_circle(
            cx - eye_x + look_x,
            eye_y - look_y,
            pupil_r,
            cyan
        )

        display.fill_circle(
            cx + eye_x + look_x,
            eye_y - look_y,
            pupil_r,
            cyan
        )

        -- Small neutral mouth
        local neutral_w = math.floor(s * 0.10)
        local neutral_h = math.floor(s * 0.018)

        display.fill_rect(
            cx - neutral_w,
            mouth_y - neutral_h,
            neutral_w * 2,
            neutral_h * 2,
            cyan
        )

        -- Thought bubbles
        display.fill_circle(
            cx + math.floor(s * 0.24),
            mouth_y - math.floor(s * 0.02),
            5,
            white
        )

        display.fill_circle(
            cx + math.floor(s * 0.30),
            mouth_y - math.floor(s * 0.08),
            4,
            white
        )

        display.fill_circle(
            cx + math.floor(s * 0.35),
            mouth_y - math.floor(s * 0.14),
            3,
            white
        )


    -- =========================================================
    -- SHOCKED
    -- =========================================================

    elseif expression == 'shocked' then

        -- Larger eyes
        local shocked_r = math.floor(s * 0.115)

        display.fill_circle(
            cx - eye_x,
            eye_y,
            shocked_r,
            white
        )

        display.fill_circle(
            cx + eye_x,
            eye_y,
            shocked_r,
            white
        )

        -- Smaller cyan pupils
        local shocked_pupil_r = math.floor(s * 0.045)

        display.fill_circle(
            cx - eye_x,
            eye_y,
            shocked_pupil_r,
            cyan
        )

        display.fill_circle(
            cx + eye_x,
            eye_y,
            shocked_pupil_r,
            cyan
        )

        -- Small open mouth
        local shocked_mouth_r = math.floor(s * 0.070)

        display.fill_circle(
            cx,
            mouth_y,
            shocked_mouth_r,
            pink
        )

        display.fill_circle(
            cx,
            mouth_y,
            math.floor(s * 0.038),
            black
        )


    -- =========================================================
    -- SAD
    -- =========================================================

    elseif expression == 'sad' then

        -- Eyes
        display.fill_circle(
            cx - eye_x,
            eye_y,
            eye_r,
            white
        )

        display.fill_circle(
            cx + eye_x,
            eye_y,
            eye_r,
            white
        )

        -- Pupils slightly lower, giving a softer sad look
        local sad_pupil_y = eye_y + math.floor(s * 0.025)

        display.fill_circle(
            cx - eye_x,
            sad_pupil_y,
            pupil_r,
            cyan
        )

        display.fill_circle(
            cx + eye_x,
            sad_pupil_y,
            pupil_r,
            cyan
        )

        -- Small pink cheeks, slightly softer than happy
        local cheek_x = math.floor(s * 0.25)
        local cheek_y = mouth_y - math.floor(s * 0.09)
        local cheek_r = math.floor(s * 0.020)

        display.fill_circle(
            cx - cheek_x,
            cheek_y,
            cheek_r,
            pink
        )

        display.fill_circle(
            cx + cheek_x,
            cheek_y,
            cheek_r,
            pink
        )

        -- Curved sad mouth
        -- 180 -> 360 produces the opposite arc
        local sad_radius = math.floor(s * 0.14)
        local sad_thickness = math.floor(s * 0.032)

        display.fill_arc(
            cx,
            mouth_y + math.floor(s * 0.025),
            sad_radius - sad_thickness,
            sad_radius,
            180,
            360,
            cyan
        )


    -- =========================================================
    -- FALLBACK / NEUTRAL
    -- =========================================================

    else

        -- Eyes
        display.fill_circle(
            cx - eye_x,
            eye_y,
            eye_r,
            white
        )

        display.fill_circle(
            cx + eye_x,
            eye_y,
            eye_r,
            white
        )

        -- Pupils
        display.fill_circle(
            cx - eye_x,
            eye_y,
            pupil_r,
            cyan
        )

        display.fill_circle(
            cx + eye_x,
            eye_y,
            pupil_r,
            cyan
        )

        -- Simple neutral mouth
        local neutral_w = math.floor(s * 0.08)
        local neutral_h = math.floor(s * 0.018)

        display.fill_rect(
            cx - neutral_w,
            mouth_y - neutral_h,
            neutral_w * 2,
            neutral_h * 2,
            cyan
        )

    end

    -- =========================================================
    -- STATUS BAR (draw at bottom without changing face proportions)
    -- =========================================================

    if status and status ~= '' then
        -- subtle translucent panel over background
        display.fill_rect(0, h - STATUS_HEIGHT, w, STATUS_HEIGHT, '#0a0f14')

        -- centered, subtle text
        display.draw_text_aligned(0, h - STATUS_HEIGHT, w, STATUS_HEIGHT, status, {
            color = '#c8d2dc',
            font_size = 16,
            align = 'center',
            valign = 'middle'
        })
    end

    -- Present the full frame and keep the session active
    display.present_full()
    display.end_frame()

    -- Keep the expression visible
    while true do
        delay.delay_ms(1000)
    end

end)

if not ok then
    print('robot_faces ERROR:', err)
end
