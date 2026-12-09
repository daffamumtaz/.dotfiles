"""Custom Kitty tab bar with slanted powerline style and clickable close (×) button."""

from __future__ import annotations

from kitty.fast_data_types import (
    GLFW_MOUSE_BUTTON_LEFT,
    GLFW_PRESS,
    GLFW_RELEASE,
    Screen,
    get_boss,
)
from kitty.tab_bar import (
    DrawData,
    ExtraData,
    TabBarData,
    as_rgb,
    draw_title,
    powerline_symbols,
)
from kitty.tabs import TabManager

# Maps tab_id -> (start_col, end_col) inclusive for the clickable '×' cell range
_CLOSE_BTN_RANGES: dict[int, tuple[int, int]] = {}
_CLOSE_SYMBOL = "×"


def _install_mouse_hook() -> None:
    """Wrap TabManager.handle_tab_bar_mouse once (idempotent across config reloads)."""
    if getattr(TabManager, "_kitty_close_btn_hooked", False):
        return

    orig_handler = TabManager.handle_tab_bar_mouse
    TabManager._orig_handle_tab_bar_mouse = orig_handler  # type: ignore[attr-defined]

    def _handle_tab_bar_mouse(
        self: TabManager,
        x: float,
        y: float,
        button: int,
        modifiers: int,
        action: int,
    ) -> None:
        if button == GLFW_MOUSE_BUTTON_LEFT and action in (GLFW_PRESS, GLFW_RELEASE):
            tab_bar = self.tab_bar
            if tab_bar.contains(x, y):
                tab_id = tab_bar.tab_id_at(int(x), int(y))
                btn_range = _CLOSE_BTN_RANGES.get(tab_id)
                if btn_range is not None:
                    col, _row, _left_half = tab_bar.cell_at(x, y)
                    if btn_range[0] <= col <= btn_range[1]:
                        if action == GLFW_PRESS:
                            # Swallow press so clicking '×' does not initiate a tab drag
                            return
                        tab = self.tab_for_id(tab_id)
                        if tab is not None:
                            get_boss().close_tab(tab)
                            self.recent_tab_bar_mouse_events.clear()
                        return

        orig_handler(self, x, y, button, modifiers, action)

    TabManager.handle_tab_bar_mouse = _handle_tab_bar_mouse  # type: ignore[method-assign]
    TabManager._kitty_close_btn_hooked = True  # type: ignore[attr-defined]


_install_mouse_hook()


def draw_tab(
    draw_data: DrawData,
    screen: Screen,
    tab: TabBarData,
    before: int,
    max_tab_length: int,
    index: int,
    is_last: bool,
    extra_data: ExtraData,
) -> int:
    if index == 1:
        _CLOSE_BTN_RANGES.clear()

    tab_bg = screen.cursor.bg
    tab_fg = screen.cursor.fg
    default_bg = as_rgb(int(draw_data.default_bg))
    if extra_data.next_tab:
        next_tab_bg = as_rgb(draw_data.tab_bg(extra_data.next_tab))
        needs_soft_separator = next_tab_bg == tab_bg
    else:
        next_tab_bg = default_bg
        needs_soft_separator = False

    separator_symbol, soft_separator_symbol = powerline_symbols.get(
        draw_data.powerline_style, ("", "")
    )

    # Reserve 2 cells for " ×" before the separator
    close_width = 2
    start_draw = 2
    if screen.cursor.x == 0:
        screen.cursor.bg = tab_bg
        screen.draw(" ")
        start_draw = 1

    screen.cursor.bg = tab_bg
    title_max = max(1, max_tab_length - close_width)
    min_title_length = 3

    if min_title_length >= title_max:
        screen.draw("…")
    else:
        draw_title(draw_data, screen, tab, index, title_max)
        extra = screen.cursor.x + start_draw + close_width - before - max_tab_length
        if extra > 0 and extra + 1 < screen.cursor.x:
            screen.cursor.x -= extra + 1
            screen.draw("…")

    # Draw clickable close button " ×"
    screen.cursor.bg = tab_bg
    screen.cursor.fg = tab_fg
    screen.draw(" ")
    close_col = screen.cursor.x
    screen.draw(_CLOSE_SYMBOL)
    # Allow clicking on '×' (and the trailing space right next to it) for comfortable targeting
    _CLOSE_BTN_RANGES[tab.tab_id] = (close_col, close_col + 1)

    if not needs_soft_separator:
        screen.draw(" ")
        screen.cursor.fg = tab_bg
        screen.cursor.bg = next_tab_bg
        screen.draw(separator_symbol)
    else:
        prev_fg = screen.cursor.fg
        if tab_bg == tab_fg:
            screen.cursor.fg = default_bg
        elif tab_bg != default_bg:
            c1 = draw_data.inactive_bg.contrast(draw_data.default_bg)
            c2 = draw_data.inactive_bg.contrast(draw_data.inactive_fg)
            if c1 < c2:
                screen.cursor.fg = default_bg
        screen.draw(f" {soft_separator_symbol}")
        screen.cursor.fg = prev_fg

    end = screen.cursor.x
    if end < screen.columns:
        screen.draw(" ")
    return end
