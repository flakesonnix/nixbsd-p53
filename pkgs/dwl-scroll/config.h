/* dwl-scroll, dwl 0.9 / wlroots 0.20 — FreeBSD, p53-Preset.
 * Hand-rendered equivalent of dotfiles
 *   pkgs/dwl-scroll/niri-keybinds.nix  (Super instead of Alt, wheel.mod = "none")
 * + data/hosts/p53/settings.nix        (Discord RPC on, ms120bm rule).
 * @TERMINAL@/@LAUNCHER@/@LOCKER@/@BRIGHTNESS@/@SCREENSHOT@/@PWVUCONTROL@/@WLOPM@
 * are replaced by scripts/build.sh with /usr/local paths. Rebuild to apply. */
#define COLOR(hex) { ((hex >> 24) & 0xff) / 255.0f, \
                    ((hex >> 16) & 0xff) / 255.0f, \
                    ((hex >> 8) & 0xff) / 255.0f, (hex & 0xff) / 255.0f }
static const int sloppyfocus = 0;
static const int bypass_surface_visibility = 0;
static const unsigned int borderpx = 2;
static const unsigned int snap = 32;
static const float rootcolor[] = COLOR(0x181825ff);
static const float bordercolor[] = COLOR(0x45475aff);
static const float focuscolor[] = COLOR(0xc69bffff);
static const float urgentcolor[] = COLOR(0xf38ba8ff);
static const float fullscreen_bg[] = COLOR(0x000000ff);
#define TAGCOUNT 9
static int log_level = WLR_ERROR;
/* Public application ID from p53 (no token). IPC only, local sockets, no titles. */
#define DISCORD_RPC_ENABLED 1
#define DISCORD_RPC_CLIENT_ID "1566412441414410262"
#define DISCORD_RPC_SHOW_APP 1

static const Rule rules[] = {
	/* app_id, title, tags mask (0=current), floating, monitor (-1=current), borderless */
	{ "ms120bm", "MS-120BM · Desktop Calculator", 0, 1, -1, 1 },
	{ NULL, NULL, 0, 0, -1, 0 },
};

static const float scroll_width = 0.55f;
static const float scroll_widths[] = {0.33f, 0.5f, 0.67f, 1.0f};
static const int scroll_column_gap = 12;
static const int scroll_window_gap = 8;
static const int scroll_padding = 12;
static const int scroll_center = 0;
static const int scroll_insert = 1;
static const int scroll_step = 160;
#define MODKEY WLR_MODIFIER_LOGO
static const uint32_t scroll_wheel_mod = 0; /* p53: Achsen-Bindings unten statt Dauer-Pan */
static const double scroll_wheel_scale = 2.0;

static const Layout layouts[] = {
	{ "|||", scrolling },
	{ "[]=", tile },
	{ "><>", NULL },
	{ "[M]", monocle },
};
static const MonitorRule monrules[] = {
	{ NULL, 0.55f, 1, 1, &layouts[0], WL_OUTPUT_TRANSFORM_NORMAL, -1, -1 },
};
static const struct xkb_rule_names xkb_rules = { .options = NULL };
static const int repeat_rate = 25, repeat_delay = 600;
static const int tap_to_click = 1, tap_and_drag = 1, drag_lock = 0;
static const int natural_scrolling = 1, disable_while_typing = 1;
static const int left_handed = 0, middle_button_emulation = 0;
static const enum libinput_config_scroll_method scroll_method = LIBINPUT_CONFIG_SCROLL_2FG;
static const enum libinput_config_click_method click_method = LIBINPUT_CONFIG_CLICK_METHOD_CLICKFINGER;
static const uint32_t send_events_mode = LIBINPUT_CONFIG_SEND_EVENTS_ENABLED;
static const enum libinput_config_accel_profile accel_profile = LIBINPUT_CONFIG_ACCEL_PROFILE_ADAPTIVE;
static const double accel_speed = 0.0;
static const enum libinput_config_tap_button_map button_map = LIBINPUT_CONFIG_TAP_MAP_LRM;

static const char *termcmd[] = { "@TERMINAL@", NULL };
static const char *menucmd[] = { "@LAUNCHER@", NULL };
static const char *lockcmd[] = { "@LOCKER@", NULL };
/* @DEFAULT_AUDIO_SINK@/_SOURCE@ are WirePlumber symbols (wpctl understands
 * them literally) — no Linux special path. Without WirePlumber: scripts/audio.sh. */
static const char *vol_up_cmd[] = { "@WPCTL@", "set-volume", "@DEFAULT_AUDIO_SINK@", "0.1+", "-l", "1.0", NULL };
static const char *vol_down_cmd[] = { "@WPCTL@", "set-volume", "@DEFAULT_AUDIO_SINK@", "0.1-", NULL };
static const char *vol_mute_cmd[] = { "@WPCTL@", "set-mute", "@DEFAULT_AUDIO_SINK@", "toggle", NULL };
static const char *mic_mute_cmd[] = { "@WPCTL@", "set-mute", "@DEFAULT_AUDIO_SOURCE@", "toggle", NULL };
static const char *media_play_cmd[] = { "@PLAYERCTL@", "play-pause", NULL };
static const char *media_stop_cmd[] = { "@PLAYERCTL@", "stop", NULL };
static const char *media_prev_cmd[] = { "@PLAYERCTL@", "previous", NULL };
static const char *media_next_cmd[] = { "@PLAYERCTL@", "next", NULL };
static const char *bright_up_cmd[] = { "@BRIGHTNESS@", "up", NULL };
static const char *bright_down_cmd[] = { "@BRIGHTNESS@", "down", NULL };
static const char *screenshot_area_cmd[] = { "@SCREENSHOT@", "area", NULL };
static const char *screenshot_screen_cmd[] = { "@SCREENSHOT@", "screen", NULL };
static const char *pwvucontrol_cmd[] = { "@PWVUCONTROL@", NULL };
static const char *wlopm_cmd[] = { "@WLOPM@", "--toggle", "*", NULL };

static const Key keys[] = {
	/* --- niri-keybinds.nix: core --- */
	{ MODKEY, XKB_KEY_Return, spawn, {.v = termcmd} },
	{ MODKEY, XKB_KEY_d, showlauncher, {0} },
	{ MODKEY|WLR_MODIFIER_CTRL, XKB_KEY_Escape, spawn, {.v = lockcmd} },
	{ MODKEY|WLR_MODIFIER_SHIFT, XKB_KEY_a, spawn, {.v = pwvucontrol_cmd} },
	{ MODKEY, XKB_KEY_w, killclient, {0} },
	{ MODKEY, XKB_KEY_v, togglefloating, {0} },
	{ MODKEY, XKB_KEY_f, scrollmaximize, {0} },
	{ MODKEY|WLR_MODIFIER_SHIFT, XKB_KEY_f, togglefullscreen, {0} },
	{ MODKEY, XKB_KEY_r, scrollpreset, {0} },
	{ MODKEY, XKB_KEY_minus, scrollwidth, {.f = -0.1f} },
	{ MODKEY, XKB_KEY_equal, scrollwidth, {.f = 0.1f} },
	{ MODKEY, XKB_KEY_period, scrollsplit, {.i = 1} },
	{ MODKEY|WLR_MODIFIER_SHIFT, XKB_KEY_e, quit, {0} },
	{ MODKEY|WLR_MODIFIER_CTRL, XKB_KEY_Delete, quit, {0} },
	/* --- Media / screenshot / display --- */
	{ 0, XKB_KEY_XF86AudioRaiseVolume, spawn, {.v = vol_up_cmd} },
	{ 0, XKB_KEY_XF86AudioLowerVolume, spawn, {.v = vol_down_cmd} },
	{ 0, XKB_KEY_XF86AudioMute, spawn, {.v = vol_mute_cmd} },
	{ 0, XKB_KEY_XF86AudioMicMute, spawn, {.v = mic_mute_cmd} },
	{ 0, XKB_KEY_XF86AudioPlay, spawn, {.v = media_play_cmd} },
	{ 0, XKB_KEY_XF86AudioStop, spawn, {.v = media_stop_cmd} },
	{ 0, XKB_KEY_XF86AudioPrev, spawn, {.v = media_prev_cmd} },
	{ 0, XKB_KEY_XF86AudioNext, spawn, {.v = media_next_cmd} },
	{ 0, XKB_KEY_XF86MonBrightnessUp, spawn, {.v = bright_up_cmd} },
	{ 0, XKB_KEY_XF86MonBrightnessDown, spawn, {.v = bright_down_cmd} },
	{ 0, XKB_KEY_Print, spawn, {.v = screenshot_area_cmd} },
	{ WLR_MODIFIER_CTRL, XKB_KEY_Print, spawn, {.v = screenshot_screen_cmd} },
	{ MODKEY|WLR_MODIFIER_SHIFT, XKB_KEY_s, spawn, {.v = screenshot_area_cmd} },
	{ MODKEY|WLR_MODIFIER_CTRL|WLR_MODIFIER_SHIFT, XKB_KEY_s, spawn, {.v = screenshot_screen_cmd} },
	{ MODKEY|WLR_MODIFIER_SHIFT, XKB_KEY_p, spawn, {.v = wlopm_cmd} },
	/* --- Directions: Left/h, Right/l = column; Up/k, Down/j = window --- */
	{ MODKEY, XKB_KEY_Left, scrollfocuscolumn, {.i = -1} },
	{ MODKEY|WLR_MODIFIER_CTRL, XKB_KEY_Left, scrollmovecolumn, {.i = -1} },
	{ MODKEY|WLR_MODIFIER_SHIFT, XKB_KEY_Left, focusmon, {.i = WLR_DIRECTION_LEFT} },
	{ MODKEY|WLR_MODIFIER_CTRL|WLR_MODIFIER_SHIFT, XKB_KEY_Left, tagmon, {.i = WLR_DIRECTION_LEFT} },
	{ MODKEY, XKB_KEY_h, scrollfocuscolumn, {.i = -1} },
	{ MODKEY|WLR_MODIFIER_CTRL, XKB_KEY_h, scrollmovecolumn, {.i = -1} },
	{ MODKEY|WLR_MODIFIER_SHIFT, XKB_KEY_h, focusmon, {.i = WLR_DIRECTION_LEFT} },
	{ MODKEY|WLR_MODIFIER_CTRL|WLR_MODIFIER_SHIFT, XKB_KEY_h, tagmon, {.i = WLR_DIRECTION_LEFT} },
	{ MODKEY, XKB_KEY_Right, scrollfocuscolumn, {.i = 1} },
	{ MODKEY|WLR_MODIFIER_CTRL, XKB_KEY_Right, scrollmovecolumn, {.i = 1} },
	{ MODKEY|WLR_MODIFIER_SHIFT, XKB_KEY_Right, focusmon, {.i = WLR_DIRECTION_RIGHT} },
	{ MODKEY|WLR_MODIFIER_CTRL|WLR_MODIFIER_SHIFT, XKB_KEY_Right, tagmon, {.i = WLR_DIRECTION_RIGHT} },
	{ MODKEY, XKB_KEY_l, scrollfocuscolumn, {.i = 1} },
	{ MODKEY|WLR_MODIFIER_CTRL, XKB_KEY_l, scrollmovecolumn, {.i = 1} },
	{ MODKEY|WLR_MODIFIER_SHIFT, XKB_KEY_l, focusmon, {.i = WLR_DIRECTION_RIGHT} },
	{ MODKEY|WLR_MODIFIER_CTRL|WLR_MODIFIER_SHIFT, XKB_KEY_l, tagmon, {.i = WLR_DIRECTION_RIGHT} },
	{ MODKEY, XKB_KEY_Up, scrollfocuswindow, {.i = -1} },
	{ MODKEY|WLR_MODIFIER_CTRL, XKB_KEY_Up, scrollmovewindow, {.i = -1} },
	{ MODKEY|WLR_MODIFIER_SHIFT, XKB_KEY_Up, focusmon, {.i = WLR_DIRECTION_UP} },
	{ MODKEY|WLR_MODIFIER_CTRL|WLR_MODIFIER_SHIFT, XKB_KEY_Up, tagmon, {.i = WLR_DIRECTION_UP} },
	{ MODKEY, XKB_KEY_k, scrollfocuswindow, {.i = -1} },
	{ MODKEY|WLR_MODIFIER_CTRL, XKB_KEY_k, scrollmovewindow, {.i = -1} },
	{ MODKEY|WLR_MODIFIER_SHIFT, XKB_KEY_k, focusmon, {.i = WLR_DIRECTION_UP} },
	{ MODKEY|WLR_MODIFIER_CTRL|WLR_MODIFIER_SHIFT, XKB_KEY_k, tagmon, {.i = WLR_DIRECTION_UP} },
	{ MODKEY, XKB_KEY_Down, scrollfocuswindow, {.i = 1} },
	{ MODKEY|WLR_MODIFIER_CTRL, XKB_KEY_Down, scrollmovewindow, {.i = 1} },
	{ MODKEY|WLR_MODIFIER_SHIFT, XKB_KEY_Down, focusmon, {.i = WLR_DIRECTION_DOWN} },
	{ MODKEY|WLR_MODIFIER_CTRL|WLR_MODIFIER_SHIFT, XKB_KEY_Down, tagmon, {.i = WLR_DIRECTION_DOWN} },
	{ MODKEY, XKB_KEY_j, scrollfocuswindow, {.i = 1} },
	{ MODKEY|WLR_MODIFIER_CTRL, XKB_KEY_j, scrollmovewindow, {.i = 1} },
	{ MODKEY|WLR_MODIFIER_SHIFT, XKB_KEY_j, focusmon, {.i = WLR_DIRECTION_DOWN} },
	{ MODKEY|WLR_MODIFIER_CTRL|WLR_MODIFIER_SHIFT, XKB_KEY_j, tagmon, {.i = WLR_DIRECTION_DOWN} },
	/* --- Tags 1..9 (p53: view / tag, no toggle) --- */
	{ MODKEY, XKB_KEY_1, view, {.ui = 1 << 0} },
	{ MODKEY|WLR_MODIFIER_CTRL, XKB_KEY_1, tag, {.ui = 1 << 0} },
	{ MODKEY|WLR_MODIFIER_SHIFT, XKB_KEY_1, tag, {.ui = 1 << 0} },
	{ MODKEY, XKB_KEY_2, view, {.ui = 1 << 1} },
	{ MODKEY|WLR_MODIFIER_CTRL, XKB_KEY_2, tag, {.ui = 1 << 1} },
	{ MODKEY|WLR_MODIFIER_SHIFT, XKB_KEY_2, tag, {.ui = 1 << 1} },
	{ MODKEY, XKB_KEY_3, view, {.ui = 1 << 2} },
	{ MODKEY|WLR_MODIFIER_CTRL, XKB_KEY_3, tag, {.ui = 1 << 2} },
	{ MODKEY|WLR_MODIFIER_SHIFT, XKB_KEY_3, tag, {.ui = 1 << 2} },
	{ MODKEY, XKB_KEY_4, view, {.ui = 1 << 3} },
	{ MODKEY|WLR_MODIFIER_CTRL, XKB_KEY_4, tag, {.ui = 1 << 3} },
	{ MODKEY|WLR_MODIFIER_SHIFT, XKB_KEY_4, tag, {.ui = 1 << 3} },
	{ MODKEY, XKB_KEY_5, view, {.ui = 1 << 4} },
	{ MODKEY|WLR_MODIFIER_CTRL, XKB_KEY_5, tag, {.ui = 1 << 4} },
	{ MODKEY|WLR_MODIFIER_SHIFT, XKB_KEY_5, tag, {.ui = 1 << 4} },
	{ MODKEY, XKB_KEY_6, view, {.ui = 1 << 5} },
	{ MODKEY|WLR_MODIFIER_CTRL, XKB_KEY_6, tag, {.ui = 1 << 5} },
	{ MODKEY|WLR_MODIFIER_SHIFT, XKB_KEY_6, tag, {.ui = 1 << 5} },
	{ MODKEY, XKB_KEY_7, view, {.ui = 1 << 6} },
	{ MODKEY|WLR_MODIFIER_CTRL, XKB_KEY_7, tag, {.ui = 1 << 6} },
	{ MODKEY|WLR_MODIFIER_SHIFT, XKB_KEY_7, tag, {.ui = 1 << 6} },
	{ MODKEY, XKB_KEY_8, view, {.ui = 1 << 7} },
	{ MODKEY|WLR_MODIFIER_CTRL, XKB_KEY_8, tag, {.ui = 1 << 7} },
	{ MODKEY|WLR_MODIFIER_SHIFT, XKB_KEY_8, tag, {.ui = 1 << 7} },
	{ MODKEY, XKB_KEY_9, view, {.ui = 1 << 8} },
	{ MODKEY|WLR_MODIFIER_CTRL, XKB_KEY_9, tag, {.ui = 1 << 8} },
	{ MODKEY|WLR_MODIFIER_SHIFT, XKB_KEY_9, tag, {.ui = 1 << 8} },
	/* --- dwl-only (extraKeybinds) --- */
	{ MODKEY, XKB_KEY_Tab, view, {0} },
	{ MODKEY, XKB_KEY_0, view, {.ui = ~0} },
	{ MODKEY|WLR_MODIFIER_ALT, XKB_KEY_h, scrollpan, {.i = -1} },
	{ MODKEY|WLR_MODIFIER_ALT, XKB_KEY_l, scrollpan, {.i = 1} },
	{ MODKEY|WLR_MODIFIER_ALT, XKB_KEY_i, scrollsetinsert, {.i = 2} },
	{ MODKEY|WLR_MODIFIER_ALT, XKB_KEY_Return, scrollmerge, {.i = 1} },
	{ MODKEY|WLR_MODIFIER_ALT|WLR_MODIFIER_SHIFT, XKB_KEY_Return, scrollmerge, {.i = -1} },
	{ MODKEY|WLR_MODIFIER_ALT, XKB_KEY_bracketleft, scrolltransfer, {.i = -1} },
	{ MODKEY|WLR_MODIFIER_ALT, XKB_KEY_bracketright, scrolltransfer, {.i = 1} },
	{ MODKEY|WLR_MODIFIER_ALT, XKB_KEY_s, setlayout, {.v = &layouts[0]} },
	{ MODKEY|WLR_MODIFIER_ALT, XKB_KEY_t, setlayout, {.v = &layouts[1]} },
	{ MODKEY|WLR_MODIFIER_ALT, XKB_KEY_v, setlayout, {.v = &layouts[2]} },
	{ MODKEY|WLR_MODIFIER_ALT, XKB_KEY_m, setlayout, {.v = &layouts[3]} },
#define CHVT(n) { WLR_MODIFIER_CTRL|WLR_MODIFIER_ALT, XKB_KEY_F##n, chvt, {.ui = n} }
	CHVT(1), CHVT(2), CHVT(3), CHVT(4), CHVT(5), CHVT(6),
	CHVT(7), CHVT(8), CHVT(9), CHVT(10), CHVT(11), CHVT(12),
};
static const Button buttons[] = {
	{ MODKEY, BTN_LEFT, moveresize, {.ui = CurMove} },
	{ MODKEY, BTN_RIGHT, moveresize, {.ui = CurResize} },
	{ MODKEY, BTN_MIDDLE, togglefloating, {0} },
};
static const Axis axes[] = {
	{ MODKEY, AxisLeft, scrollfocuscolumn, {.i = -1} },
	{ MODKEY, AxisRight, scrollfocuscolumn, {.i = 1} },
	{ MODKEY|WLR_MODIFIER_CTRL, AxisLeft, scrollmovecolumn, {.i = -1} },
	{ MODKEY|WLR_MODIFIER_CTRL, AxisRight, scrollmovecolumn, {.i = 1} },
	{ MODKEY|WLR_MODIFIER_SHIFT, AxisUp, scrollfocuscolumn, {.i = -1} },
	{ MODKEY|WLR_MODIFIER_SHIFT, AxisDown, scrollfocuscolumn, {.i = 1} },
	{ MODKEY|WLR_MODIFIER_CTRL|WLR_MODIFIER_SHIFT, AxisUp, scrollmovecolumn, {.i = -1} },
	{ MODKEY|WLR_MODIFIER_CTRL|WLR_MODIFIER_SHIFT, AxisDown, scrollmovecolumn, {.i = 1} },
};
