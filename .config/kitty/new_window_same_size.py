"""Open a new OS window in the current directory, sized like the current one.

kitty's remember_window_size only records a size when a window closes, so
record the current window's size just before opening the new one.
"""
from kittens.tui.handler import result_handler


def main(args):
    pass


@result_handler(no_ui=True)
def handle_result(args, answer, target_window_id, boss):
    from kitty.fast_data_types import get_os_window_size

    window = boss.window_id_map.get(target_window_id)
    size = get_os_window_size(window.os_window_id) if window else None
    if size:
        boss.cached_values['window-size'] = size['width'], size['height']
    boss.new_os_window_with_cwd()
