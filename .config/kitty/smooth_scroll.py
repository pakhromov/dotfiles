"""Smooth Kitty wheel scrolling with continuous position and velocity.

Install as ~/.config/kitty/smooth_scroll.py and add to kitty.conf:

mouse_map wheel_up press ungrabbed kitten smooth_scroll.py -5
mouse_map wheel_down press ungrabbed kitten smooth_scroll.py 5

Arguments: signed line count (default 5), response time in ms (default 180).
For example, `smooth_scroll.py -5 250` scrolls up five lines with a softer response.
Repeated input updates one moving target instead of restarting the animation.
"""

from math import exp, isfinite

from kittens.tui.handler import result_handler
from kitty.fast_data_types import add_timer, monotonic, remove_timer


def main(args):
    pass


class SmoothScroll:
    def __init__(self, window, position, velocity, now):
        self.window = window
        self.position = self.target = position
        self.velocity = velocity
        self.updated_at = now
        self.duration = 0.180
        self.timer = 0

    def clamp(self, position):
        return max(0.0, min(float(self.window.screen.historybuf.count), position))

    def sync(self):
        # Keep Kitty's ordinary cancellation/finish logic usable by other actions.
        animation = self.window.scroll_animation
        animation.start = self.updated_at
        animation.duration = self.duration
        animation.start_scrolled_by = self.position
        animation.last_scrolled_by = self.window.screen.scrolled_by
        animation.total = self.position - self.target

    def advance(self, now):
        screen = self.window.screen
        animation = self.window.scroll_animation
        # Preserve the viewport anchor when new shell output moves scrollback.
        drift = screen.scrolled_by - animation.last_scrolled_by
        self.position = self.clamp(self.position + drift)
        self.target = self.clamp(self.target + drift)
        elapsed = max(0.0, now - self.updated_at)
        self.updated_at = now

        # Exact critically damped spring integration, independent of frame rate.
        # Changing the target preserves both current position and velocity.
        omega = 6.0 / self.duration
        error = self.position - self.target
        coefficient = self.velocity + omega * error
        decay = exp(-omega * elapsed)
        position = self.target + (error + coefficient * elapsed) * decay
        self.velocity = (self.velocity - omega * coefficient * elapsed) * decay
        self.position = self.clamp(position)
        if self.position != position:
            self.velocity = 0.0
        screen.scroll_to_absolute(self.position)
        self.sync()

    def tick(self, timer_id):
        animation = self.window.scroll_animation
        if animation.timer != self.timer:
            return
        if not self.window.screen.is_main_linebuf():
            remove_timer(self.timer)
            animation.timer = self.timer = 0
            return

        self.advance(monotonic())
        if abs(self.position - self.target) < 0.005 and abs(self.velocity) < 0.05:
            self.position = self.target
            self.velocity = 0.0
            self.window.screen.scroll_to_absolute(self.position)
            self.sync()
            remove_timer(self.timer)
            animation.timer = self.timer = 0


@result_handler(no_ui=True)
def handle_result(args, answer, target_window_id, boss):
    if len(args) > 3:
        raise ValueError("Usage: smooth_scroll.py [signed line count] [duration_ms]")
    lines = float(args[1]) if len(args) > 1 else 5.0
    duration_ms = float(args[2]) if len(args) > 2 else 180.0
    if not isfinite(lines):
        raise ValueError("The line count must be a finite number")
    if not isfinite(duration_ms) or duration_ms <= 0:
        raise ValueError("The duration must be a positive, finite number")

    window = boss.window_id_map.get(target_window_id)
    if window is None or not lines or not window.screen.is_main_linebuf():
        return

    screen = window.screen
    animation = window.scroll_animation
    now = monotonic()
    state = getattr(animation, "_smooth_wheel_state", None)
    if state is not None and state.timer and state.timer == animation.timer:
        state.advance(now)
    else:
        position, velocity = float(screen.scrolled_by), 0.0
        if animation.timer:
            # Take over an ordinary Kitty animation without snapping to its end.
            drift = screen.scrolled_by - animation.last_scrolled_by
            progress = min(1.0, max(0.0, (now - animation.start) / animation.duration))
            position = animation.start_scrolled_by + drift - animation.total * progress
            if progress < 1.0:
                velocity = -animation.total / animation.duration
            remove_timer(animation.timer)
            animation.timer = 0
        state = SmoothScroll(window, position, velocity, now)
        state.position = state.target = state.clamp(position)
        animation._smooth_wheel_state = state

    state.duration = max(0.001, duration_ms / 1000.0)
    state.target = state.clamp(state.target - lines)
    state.sync()
    if not state.timer and (state.position != state.target or state.velocity):
        state.timer = add_timer(state.tick, 1.0 / 120.0, True)
        animation.timer = state.timer
