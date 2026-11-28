"""Writes the pack's extra AFK Camera shots: kubejs/assets/cmh/cinematic_camera/cmh_cinematics.bbmodel.

AFK Camera (1.4.2) reads every assets/<ns>/cinematic_camera/*.bbmodel and only uses, per animation, the "camera"
animator's position (pixels, 1/16 block) and rotation (degrees: x = pitch, y = yaw offset) keyframes, always with
linear interpolation, at the times of the position keyframes. The camera position turns with the player's yaw:
world = player + (x*cos + z*sin, y, x*sin - z*cos), so with a south-facing player the file's -z is in front.

AFK Camera has no collision: the close shots (orbit, push-in, low arcs, pendulum, tracking, over the shoulder)
stay within about 3 blocks and 2.5 high so they still work inside a room; the wide and high ones are for outdoors.

Each shot is written here as a camera path and a look-at target in world blocks for a player at the origin facing
south (+Z), sampled every STEP seconds with easing, then converted to that file convention.
Usage: python -I tools/gen_afk_camera.py
"""
import json, math
from pathlib import Path

OUT = Path(__file__).resolve().parents[1] / 'kubejs/assets/cmh/cinematic_camera/cmh_cinematics.bbmodel'
STEP = 0.25
HEAD = (0.0, 1.6, 0.0)


def ease(t):  # smoothstep: slow start and end
    return t * t * (3 - 2 * t)


def lerp(a, b, t):
    return tuple(x + (y - x) * t for x, y in zip(a, b))


def orbit(radius, height, start_deg, sweep_deg):
    def cam(t):
        a = math.radians(start_deg + sweep_deg * t)
        return (radius * math.sin(a), height, radius * math.cos(a))
    return cam


# name: (seconds, camera(t) -> (x, y, z), target(t) -> (x, y, z)); t runs 0..1 after easing.
SHOTS = {
    'cmh_slow_orbit':        (14, orbit(2.6, 1.9, 0, 360), lambda t: HEAD),
    'cmh_crane_reveal':      (10, lambda t: lerp((0, 1.8, -2.2), (0, 13, -9), t), lambda t: lerp(HEAD, (0, 0.5, 0), t)),
    'cmh_spiral_descent':    (12, lambda t: (math.sin(t * 4.0) * (6 - 5 * t), 22 - 17 * t, math.cos(t * 4.0) * (6 - 5 * t)), lambda t: (0, 0.2, 0)),
    'cmh_hero_low_arc':      (8, orbit(2.3, 0.25, 35, -70), lambda t: (0, 1.75, 0)),
    'cmh_drone_flyover':     (11, lambda t: lerp((3.5, 9, 24), (3.5, 9, -24), t), lambda t: (0, 0.8, 0)),
    'cmh_push_in':           (8, lambda t: lerp((0, 1.7, 6), (0, 1.62, 1.25), t), lambda t: HEAD),
    'cmh_pull_back_rise':    (10, lambda t: lerp((0, 1.65, 1.3), (6, 14, 14), t), lambda t: lerp(HEAD, (0, 0.5, 0), t)),
    'cmh_horizon_pan':       (9, lambda t: (-0.7, 2.1, -1.4), lambda t: (math.sin(math.radians(-40 + 80 * t)) * 60, 4, math.cos(math.radians(-40 + 80 * t)) * 60)),
    'cmh_side_tracking':     (9, lambda t: lerp((3, 1.4, -4), (3, 1.4, 4), t), lambda t: (0, 1.2, 0)),
    'cmh_top_down_tilt':     (8, lambda t: lerp((0, 7, 0.01), (0, 4.5, 7), t), lambda t: lerp((0, 0, 0), HEAD, t)),
    'cmh_sky_drop':          (6, lambda t: lerp((0.01, 26, 0), (2, 6, 3), t), lambda t: (0, 0.5, 0)),
    'cmh_high_half_orbit':   (11, orbit(7.5, 6.5, 90, 180), lambda t: (0, 1, 0)),
    'cmh_low_reverse_orbit': (10, orbit(2.6, 0.55, 200, -180), lambda t: HEAD),
    'cmh_pendulum':          (10, lambda t: (3 * math.sin(math.radians(55 * math.sin(t * math.tau))), 2.2, 3 * math.cos(math.radians(55 * math.sin(t * math.tau)))), lambda t: HEAD),
    'cmh_wide_establishing': (12, lambda t: lerp((-16, 12, 18), (-6, 10, 21), t), lambda t: (0, 1, 0)),
    'cmh_over_the_shoulder': (8, lambda t: lerp((-0.55, 1.95, -1.4), (-0.55, 2.0, -0.9), t), lambda t: (0, 1.5, 40)),
    # Environment shots: slow, cinematic views of the surroundings that never frame the player (checked in
    # build()); for outdoors.
    'cmh_env_panorama':       (30, lambda t: (0, 3.5, -0.5), lambda t: horizon(-60 + 120 * t, 80, 6)),
    'cmh_env_horizon_glide':  (24, lambda t: lerp((0, 6, 2), (0, 7.5, 20), t), lambda t: (0, 5, 140)),
    'cmh_env_valley_drift':   (26, lambda t: lerp((-10, 10, 10), (10, 10, 10), t), lambda t: lerp((-7, 2, 60), (7, 2, 60), t)),
    'cmh_env_sky_tilt':       (22, lambda t: (0.6, 2.4, -1.2), lambda t: lerp((0, 4, 60), (0, 55, 35), t)),
    'cmh_env_ground_reveal':  (22, lambda t: lerp((1.2, 0.35, 2.5), (1.2, 1.3, 3.2), t), lambda t: lerp((2.5, 0, 10), (4, 7, 90), t)),
    'cmh_env_lookout_rise':   (26, lambda t: lerp((0.6, 2.2, 0.6), (0.6, 18, 0.6), t), lambda t: horizon(-30 + 60 * t, 110, 12)),
    'cmh_env_wide_circle':    (28, orbit(28, 12, 0, 40), lambda t: ahead_on_orbit(28, 10, 0, 40, t)),
    'cmh_env_shoulder_reveal': (24, lambda t: lerp((-0.6, 2.1, -1.1), (-2, 9, -14), t), lambda t: (0, 4, 100)),
    'cmh_env_behind_pan':     (22, lambda t: (0.7, 2.5, 1.2), lambda t: horizon(155 + 50 * t, 70, 5)),
    'cmh_env_aerial_drift':   (28, lambda t: lerp((-14, 30, -14), (2, 25, 2), t), lambda t: lerp((40, 0, 70), (50, 6, 100), t)),
}
ENVIRONMENT_MIN_DISTANCE = 8   # blocks between the player and what an environment shot looks at
ENVIRONMENT_MAX_SPEED = 1.5    # blocks per second, at the fastest point of the shot
ENVIRONMENT_MAX_TURN = 8.0     # degrees per second of yaw or pitch, at the fastest point of the shot


def horizon(deg, distance, height):
    """A point on the horizon, `deg` degrees from straight ahead (+Z), turning toward +X."""
    a = math.radians(deg)
    return (distance * math.sin(a), height, distance * math.cos(a))


def peak_speeds(seconds, cam, target, eased=True, samples=400):
    """(fastest camera speed in blocks/s, fastest yaw or pitch change in degrees/s) along an eased shot."""
    dt = seconds / samples
    speed = turn = 0.0
    prev = None
    for i in range(samples + 1):
        u = ease(i / samples) if eased else i / samples
        c = cam(u)
        yaw, pitch = look(c, target(u))
        if prev:
            pc, pyaw, ppitch = prev
            speed = max(speed, math.dist(c, pc) / dt)
            turn = max(turn, abs((yaw - pyaw + 180) % 360 - 180) / dt, abs(pitch - ppitch) / dt)
        prev = (c, yaw, pitch)
    return speed, turn


def ahead_on_orbit(radius, height, start_deg, sweep_deg, t):
    """The point 25 degrees further along an orbit: the camera looks where it is travelling."""
    a = math.radians(start_deg + sweep_deg * t + 25)
    return (radius * math.sin(a), height, radius * math.cos(a))


def look(cam, target):
    """Minecraft yaw/pitch (degrees) from cam toward target: yaw 0 = +Z, pitch > 0 looks down."""
    dx, dy, dz = (b - a for a, b in zip(cam, target))
    yaw = math.degrees(math.atan2(-dx, dz))
    pitch = math.degrees(math.atan2(-dy, math.hypot(dx, dz)))
    return yaw, max(-90.0, min(90.0, pitch))


def keyframes(seconds, cam, target, eased=True):
    n = round(seconds / STEP)
    out, prev_yaw = [], None
    for i in range(n + 1):
        t = i / n
        u = ease(t) if eased else t
        c = cam(u)
        yaw, pitch = look(c, target(u))
        d = [b - a for a, b in zip(c, target(u))]; dn = math.sqrt(sum(v * v for v in d))
        fwd = (-math.sin(math.radians(yaw)) * math.cos(math.radians(pitch)), -math.sin(math.radians(pitch)), math.cos(math.radians(yaw)) * math.cos(math.radians(pitch)))
        assert sum(f * v / dn for f, v in zip(fwd, d)) > math.cos(math.radians(0.5)), 'camera does not aim at its target'
        assert c[1] > 0.1, 'camera below the feet'
        if prev_yaw is not None:  # keep yaw continuous so linear interpolation never spins the long way
            yaw = prev_yaw + ((yaw - prev_yaw + 180) % 360 - 180)
        prev_yaw = yaw
        time = round(t * seconds, 4)
        pos = {'x': round(c[0] * 16, 3), 'y': round(c[1] * 16, 3), 'z': round(-c[2] * 16, 3)}
        rot = {'x': round(pitch, 3), 'y': round(yaw, 3), 'z': 0}
        out.append({'channel': 'position', 'time': time, 'data_points': [pos], 'interpolation': 'linear'})
        out.append({'channel': 'rotation', 'time': time, 'data_points': [rot], 'interpolation': 'linear'})
    return out


def build():
    anims = []
    for name, (seconds, cam, target) in SHOTS.items():
        if name.startswith('cmh_env_'):
            for i in range(101):
                x, _, z = target(i / 100)
                assert math.hypot(x, z) >= ENVIRONMENT_MIN_DISTANCE, f'{name} looks at the player'
            speed, turn = peak_speeds(seconds, cam, target)
            assert speed <= ENVIRONMENT_MAX_SPEED, f'{name} moves too fast: {speed:.2f} blocks/s'
            assert turn <= ENVIRONMENT_MAX_TURN, f'{name} turns too fast: {turn:.1f} deg/s'
        eased = name not in ('cmh_slow_orbit', 'cmh_pendulum')  # constant-speed motions
        anims.append({'name': name, 'loop': 'once', 'length': seconds,
                      'animators': {'cmh-camera': {'name': 'camera', 'type': 'bone', 'keyframes': keyframes(seconds, cam, target, eased)}}})
    return {'meta': {'format_version': '4.10', 'model_format': 'free', 'box_uv': True},
            'name': 'cmh_cinematics', 'elements': [], 'outliner': [], 'textures': [], 'animations': anims}


if __name__ == '__main__':
    data = build()
    OUT.parent.mkdir(parents=True, exist_ok=True)
    OUT.write_text(json.dumps(data, indent=1) + '\n', encoding='utf-8', newline='\n')  # LF like the repo (.gitattributes)
    print(len(data['animations']), 'shots,', sum(len(a['animators']['cmh-camera']['keyframes']) for a in data['animations']) // 2, 'keyframes ->', OUT)
