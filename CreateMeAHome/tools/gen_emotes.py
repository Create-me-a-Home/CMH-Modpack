"""Writes the pack's own Emotecraft emotes into emotes/ (shipped with the client pack).

Emotecraft 2.2 legacy JSON: 20 ticks per second, parts head/torso/rightArm/leftArm/rightLeg/leftLeg with
x/y/z (pixels; vanilla pivots: arms x=+-5 y=2, legs x=+-1.9 y=12, a bigger y is lower) and pitch/yaw/roll in
degrees ("degrees": true). The JSON "torso" is the WHOLE body in playerAnimator: its x/y/z move the entire player
(in blocks, y > 0 is up) and its rotations tilt the entire player. Conventions checked on the built-in emotes: arm pitch < 0 raises the arm forward, right
arm roll > 0 raises it sideways (left arm mirrored), right arm yaw < 0 brings the hand inward, head pitch > 0 looks
down. A part not mentioned in a pose goes back to its rest value.
Usage: python -I tools/gen_emotes.py
"""
import json, uuid
from pathlib import Path

OUT = Path(__file__).resolve().parents[1] / 'emotes'
REST = {
    'head': {'x': 0, 'y': 0, 'z': 0, 'pitch': 0, 'yaw': 0, 'roll': 0},
    'torso': {'x': 0, 'y': 0, 'z': 0, 'pitch': 0, 'yaw': 0, 'roll': 0},
    'rightArm': {'x': -5, 'y': 2, 'z': 0, 'pitch': 0, 'yaw': 0, 'roll': 0},
    'leftArm': {'x': 5, 'y': 2, 'z': 0, 'pitch': 0, 'yaw': 0, 'roll': 0},
    'rightLeg': {'x': -1.9, 'y': 12, 'z': 0, 'pitch': 0, 'yaw': 0, 'roll': 0},
    'leftLeg': {'x': 1.9, 'y': 12, 'z': 0, 'pitch': 0, 'yaw': 0, 'roll': 0},
}


def body_moved(dy, **pose):
    """Pose with the whole body moved up by dy blocks (negative = down, e.g. sitting)."""
    out = {p: dict(v) for p, v in pose.items()}
    out.setdefault('torso', {})['y'] = dy
    return out


# name: (display name, description, loop, [(tick, pose), ...]); poses list only what differs from rest.
EMOTES = {
    'cmh_stretch': ('Stretch', 'A long morning stretch', False, [
        (0, {}),
        (12, {'rightArm': {'pitch': -170, 'roll': 12}, 'leftArm': {'pitch': -170, 'roll': -12}, 'torso': {'pitch': -8}, 'head': {'pitch': -25}}),
        (30, {'rightArm': {'pitch': -178, 'roll': 20}, 'leftArm': {'pitch': -178, 'roll': -20}, 'torso': {'pitch': -12}, 'head': {'pitch': -30}}),
        (44, {'rightArm': {'pitch': -20, 'roll': 35}, 'leftArm': {'pitch': -20, 'roll': -35}}),
        (56, {}),
    ]),
    'cmh_cheers': ('Cheers!', 'Raise your drink to the table', False, [
        (0, {}),
        (8, {'rightArm': {'pitch': -125, 'yaw': -15}, 'head': {'pitch': -10}}),
        (14, {'rightArm': {'pitch': -150, 'yaw': -10}, 'head': {'pitch': -15}, 'torso': {'y': 0.04}}),
        (20, {'rightArm': {'pitch': -125, 'yaw': -15}, 'head': {'pitch': -10}}),
        (26, {'rightArm': {'pitch': -150, 'yaw': -10}, 'head': {'pitch': -15}}),
        (34, {'rightArm': {'pitch': -95, 'yaw': -30}, 'head': {'pitch': 5}}),
        (46, {}),
    ]),
    'cmh_bow': ('Bow', 'A polite bow', False, [
        (0, {}),
        (10, {'rightArm': {'pitch': -55, 'yaw': -45}, 'leftArm': {'pitch': 25}}),
        (20, {'torso': {'pitch': 12}, 'head': {'pitch': 40, 'z': -4, 'y': 1.5}, 'rightArm': {'pitch': -25, 'yaw': -45, 'z': -2.5, 'y': 3}, 'leftArm': {'pitch': 45, 'z': -2.5, 'y': 3}}),
        (34, {'torso': {'pitch': 12}, 'head': {'pitch': 40, 'z': -4, 'y': 1.5}, 'rightArm': {'pitch': -25, 'yaw': -45, 'z': -2.5, 'y': 3}, 'leftArm': {'pitch': 45, 'z': -2.5, 'y': 3}}),
        (46, {}),
    ]),
    'cmh_think': ('Thinking', 'Hand on the chin, thinking it over', True, [
        (0, {}),
        (10, {'rightArm': {'pitch': -95, 'yaw': -50}, 'leftArm': {'pitch': -45, 'yaw': 45}, 'head': {'pitch': 10, 'roll': 8}}),
        (40, {'rightArm': {'pitch': -92, 'yaw': -50}, 'leftArm': {'pitch': -45, 'yaw': 45}, 'head': {'pitch': 5, 'yaw': 12, 'roll': 5}}),
        (70, {'rightArm': {'pitch': -95, 'yaw': -50}, 'leftArm': {'pitch': -45, 'yaw': 45}, 'head': {'pitch': 10, 'roll': 8}}),
    ]),
    'cmh_sit': ('Sit down', 'Sit on the floor', True, [
        (0, {}),
        (12, body_moved(-0.6, rightLeg={'pitch': -90, 'yaw': 8}, leftLeg={'pitch': -90, 'yaw': -8}, rightArm={'pitch': -25, 'roll': 8}, leftArm={'pitch': -25, 'roll': -8})),
        (60, body_moved(-0.6, rightLeg={'pitch': -90, 'yaw': 8}, leftLeg={'pitch': -90, 'yaw': -8}, rightArm={'pitch': -25, 'roll': 8}, leftArm={'pitch': -25, 'roll': -8}, head={'yaw': 10})),
        (110, body_moved(-0.6, rightLeg={'pitch': -90, 'yaw': 8}, leftLeg={'pitch': -90, 'yaw': -8}, rightArm={'pitch': -25, 'roll': 8}, leftArm={'pitch': -25, 'roll': -8})),
    ]),
    'cmh_celebrate': ('Celebrate', 'Jump for joy', False, [
        (0, {}),
        (6, body_moved(-0.08, rightLeg={'pitch': -15}, leftLeg={'pitch': -15})),
        (11, body_moved(0.3, rightArm={'pitch': -175, 'roll': 25}, leftArm={'pitch': -175, 'roll': -25}, head={'pitch': -20})),
        (17, body_moved(-0.05, rightArm={'pitch': -150, 'roll': 30}, leftArm={'pitch': -150, 'roll': -30})),
        (22, body_moved(0.3, rightArm={'pitch': -175, 'roll': 25}, leftArm={'pitch': -175, 'roll': -25}, head={'pitch': -20})),
        (28, body_moved(-0.02, rightArm={'pitch': -160, 'roll': 30}, leftArm={'pitch': -160, 'roll': -30})),
        (40, {}),
    ]),
    'cmh_hammer': ('Hammering', 'Hard at work on the next machine', True, [
        (0, {'rightArm': {'pitch': -150, 'yaw': -10}, 'leftArm': {'pitch': -55, 'yaw': 25}, 'head': {'pitch': 30}, 'torso': {'pitch': 6}}),
        (6, {'rightArm': {'pitch': -55, 'yaw': -15}, 'leftArm': {'pitch': -55, 'yaw': 25}, 'head': {'pitch': 32}, 'torso': {'pitch': 8}}),
        (8, {'rightArm': {'pitch': -60, 'yaw': -15}, 'leftArm': {'pitch': -56, 'yaw': 25}, 'head': {'pitch': 31}, 'torso': {'pitch': 8}}),
        (16, {'rightArm': {'pitch': -150, 'yaw': -10}, 'leftArm': {'pitch': -55, 'yaw': 25}, 'head': {'pitch': 30}, 'torso': {'pitch': 6}}),
    ]),
    'cmh_shrug': ('Shrug', 'No idea!', False, [
        (0, {}),
        (8, {'rightArm': {'pitch': -35, 'roll': 30, 'y': 0.5}, 'leftArm': {'pitch': -35, 'roll': -30, 'y': 0.5}, 'head': {'roll': 12, 'y': 0.5}}),
        (24, {'rightArm': {'pitch': -35, 'roll': 30, 'y': 0.5}, 'leftArm': {'pitch': -35, 'roll': -30, 'y': 0.5}, 'head': {'roll': 12, 'y': 0.5}}),
        (34, {}),
    ]),
    'cmh_warm_hands': ('Warm hands', 'Warm your hands by the fire', True, [
        (0, {}),
        (10, {'rightArm': {'pitch': -70, 'yaw': -22}, 'leftArm': {'pitch': -70, 'yaw': 22}, 'head': {'pitch': 18}}),
        (16, {'rightArm': {'pitch': -72, 'yaw': -10}, 'leftArm': {'pitch': -68, 'yaw': 30}, 'head': {'pitch': 18}}),
        (22, {'rightArm': {'pitch': -68, 'yaw': -30}, 'leftArm': {'pitch': -72, 'yaw': 10}, 'head': {'pitch': 18}}),
        (28, {'rightArm': {'pitch': -70, 'yaw': -22}, 'leftArm': {'pitch': -70, 'yaw': 22}, 'head': {'pitch': 18}}),
    ]),
    'cmh_phew': ('Phew', 'Wipe your forehead after hard work', False, [
        (0, {}),
        (8, {'rightArm': {'pitch': -150, 'yaw': -50}, 'head': {'pitch': -8}}),
        (18, {'rightArm': {'pitch': -150, 'yaw': 15}, 'head': {'pitch': -8}}),
        (26, {'rightArm': {'pitch': -20, 'roll': 10}, 'leftArm': {'pitch': -20, 'roll': -10}, 'torso': {'pitch': 6}, 'head': {'pitch': 18}}),
        (40, {'rightArm': {'pitch': -10, 'roll': 6}, 'leftArm': {'pitch': -10, 'roll': -6}, 'torso': {'pitch': 6}, 'head': {'pitch': 15}}),
        (52, {}),
    ]),
}


def build(name, display, description, loop, keys):
    moves = []
    for tick, pose in keys:
        for part, rest in REST.items():
            values = {**rest, **pose.get(part, {})}
            moves.append({'tick': tick, 'easing': 'EASEINOUTQUAD', part: values})
    last = keys[-1][0]
    emote = {'beginTick': keys[1][0] if loop else 0, 'endTick': last, 'stopTick': last + (10 if loop else 2),
             'degrees': True, 'moves': moves}
    if loop:
        emote.update({'isLoop': 'true', 'returnTick': keys[1][0]})
    return {'name': display, 'author': 'Create Me a Home', 'description': description,
            'uuid': str(uuid.uuid5(uuid.NAMESPACE_URL, 'createmeahome:emote/' + name)), 'emote': emote}


if __name__ == '__main__':
    OUT.mkdir(exist_ok=True)
    for name, (display, description, loop, keys) in EMOTES.items():
        ticks = [t for t, _ in keys]
        assert ticks == sorted(ticks) and len(set(ticks)) == len(ticks), name
        assert all(set(pose) <= set(REST) for _, pose in keys), name
        (OUT / f'{name}.json').write_text(json.dumps(build(name, display, description, loop, keys), indent=1) + '\n', encoding='utf-8')
    print(len(EMOTES), 'emotes ->', OUT)
