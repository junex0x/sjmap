import math

MODES = {
    "Đi bộ": dict(default=5, low=2, high=10, acc=0.8, dec=1.0, jerk=1.5, var=0.08, corner=0.60),
    "Xe máy": dict(default=35, low=10, high=80, acc=2.2, dec=3.2, jerk=3.5, var=0.06, corner=0.42),
    "Ô tô": dict(default=50, low=10, high=120, acc=2.8, dec=3.8, jerk=4.5, var=0.05, corner=0.35),
}

def simulate(mode, seconds=180):
    speed = accel = stop = 0.0
    next_stop = 240 if mode["default"] == 5 else 55
    peak = 0.0
    saw_stop = False
    saw_corner_slowdown = False
    for step in range(int(seconds / 0.25)):
        t = step * 0.25
        if stop <= 0 and t >= next_stop and speed > 2:
            stop = 7 if mode["default"] == 5 else 12
            next_stop = t + (220 if mode["default"] == 5 else 75)
        target = mode["default"] * (1 + (math.sin(t * .23) * .6 + math.sin(t * .071 + 1.7) * .4) * mode["var"])
        if t % 45 > 38:
            corner = mode["default"] * mode["corner"]
            if target > corner:
                saw_corner_slowdown = True
            target = min(target, corner)
        if stop > 0:
            stop -= .25
            target = 0
            saw_stop = saw_stop or speed < 1
        desired = min(mode["acc"], (target / 3.6 - speed / 3.6) / .25) if target > speed else max(-mode["dec"], (target / 3.6 - speed / 3.6) / .25)
        accel += max(-mode["jerk"] * .25, min(mode["jerk"] * .25, desired - accel))
        assert -mode["dec"] - .01 <= accel <= mode["acc"] + .01
        speed = max(0, min(mode["high"], speed + accel * .25 * 3.6))
        peak = max(peak, speed)
    return peak, saw_stop, saw_corner_slowdown

for name, mode in MODES.items():
    peak, stopped, cornered = simulate(mode)
    assert peak <= mode["high"]
    assert peak > mode["default"] * .75, (name, peak)
    assert cornered, name
    print(name, "đỉnh", round(peak, 1), "km/h; dừng chờ", stopped, "; cua chậm", cornered)
print("Đậu kiểm thử tốc độ Đi bộ/Xe máy/Ô tô")
