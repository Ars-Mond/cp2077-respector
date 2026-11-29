"""
Rebuilds mod/data/tweakdb-meta.lua from the current database and an in-game TweakDB dump.

1. In the game (CET console): GetMod("respector").DumpTweakDb()
2. pip install lupa
3. python bin/build-meta.py mod/data/tweakdb-meta.lua tweakdb-dump.lua mod/data/tweakdb-meta.lua

Classification of the known entries (packs, sets, tags, iconic variants) is kept,
names and descriptions are taken from the dump (in the game language of the dump),
the previous English names are kept as `en` for search. New records are classified by the item type.
"""
import sys, zlib
from collections import Counter

import lupa.luajit21 as l
lua = l.LuaRuntime(encoding='utf-8', unpack_returned_tuples=True)
def lua_to_py(t):
    if l.lua_type(t) == 'table':
        return {k: lua_to_py(v) for k, v in t.items()}
    return t
def load_meta(path):
    t = lua.eval('function(p) return dofile(p) end')(path)
    return {int(k): lua_to_py(v) for k, v in t.items()}
def load_dump(path):
    t = lua.eval('function(p) return dofile(p) end')(path)
    return [lua_to_py(v) for _, v in sorted(t.items())]


META_PATH, DUMP_PATH, OUT_PATH = sys.argv[1], sys.argv[2], sys.argv[3]

meta = load_meta(META_PATH)
dump = load_dump(DUMP_PATH)
dump_by_id = {d['id']: d for d in dump}


def tdb_key(name):
    data = name.encode('utf-8')
    return (len(data) << 32) | (zlib.crc32(data) & 0xFFFFFFFF)


assert tdb_key('Ammo.HandgunAmmo') == 0x00000010FE92A980

REAL_KEY_MAX = 0xFFFFFFFFFF


def tags_of(d):
    return set(t for t in (d.get('tags') or '').split(',') if t)


def fixed_quality(d):
    q = d.get('quality')
    if q in (None, '', 'Random', 'Invalid', 'Iconic'):
        return None
    return q


def display_name(d):
    return d['name'].strip().upper()


CLOTHING = {
    'Clo_Head': ('Head', 'Head'), 'Clo_Face': ('Face', 'Face'), 'Clo_OuterChest': ('Outer Torso', 'OuterChest'),
    'Clo_InnerChest': ('Inner Torso', 'InnerChest'), 'Clo_Legs': ('Legs', 'Legs'), 'Clo_Feet': ('Feet', 'Feet'),
    'Clo_Outfit': ('Special', 'Outfit'),
}

CYBERWARE_AREAS = {
    'SystemReplacementCW': 'Operating System', 'FrontalCortexCW': 'Frontal Cortex', 'EyesCW': 'Ocular System',
    'CardiovascularSystemCW': 'Circulatory System', 'NervousSystemCW': 'Nervous System',
    'IntegumentarySystemCW': 'Integumentary System', 'MusculoskeletalSystemCW': 'Skeleton', 'HandsCW': 'Hands',
    'ArmsCW': 'Arms', 'LegsCW': 'Legs', 'ImmuneSystemCW': 'Immune System',
}

ARMS = {
    'Cyb_MantisBlades': 'Mantis Blades', 'Cyb_NanoWires': 'Monowire', 'Cyb_StrongArms': 'Gorilla Arms',
    'Cyb_Launcher': 'Projectile Launch System',
}

WEAPON_TYPES = {
    'Wea_Handgun': 'Pistol', 'Wea_Revolver': 'Revolver', 'Wea_Rifle': 'Assault Rifle', 'Wea_SubmachineGun': 'SMG',
    'Wea_Shotgun': 'Shotgun', 'Wea_ShotgunDual': 'Shotgun', 'Wea_SniperRifle': 'Sniper Rifle',
    'Wea_PrecisionRifle': 'Precision Rifle', 'Wea_LightMachineGun': 'LMG', 'Wea_HeavyMachineGun': 'HMG',
    'Wea_Knife': 'Blade', 'Wea_Katana': 'Blade', 'Wea_Machete': 'Blade', 'Wea_Chainsword': 'Blade',
    'Wea_LongBlade': 'Blade', 'Wea_ShortBlade': 'Blade', 'Wea_Sword': 'Blade',
    'Wea_OneHandedClub': 'Blunt', 'Wea_TwoHandedClub': 'Blunt', 'Wea_Hammer': 'Blunt', 'Wea_Melee': 'Blunt',
    'Wea_Fists': 'Fists',
}

CONSUMABLE_GROUPS = {
    'Con_Inhaler': 'Meds', 'Con_Injector': 'Meds', 'Con_LongLasting': 'Booster',
}


def classify(d):
    """Returns meta fields for an entry unknown to the old database."""
    t = d.get('type') or ''
    cat = d.get('category')
    tags = tags_of(d)
    e = {}

    if d['record'] == 'gamedataVehicle_Record':
        e['kind'] = 'Vehicle'
        e['group'] = t or 'Vehicle'
        if d['id'].endswith('_player'):
            e['set'] = 'Garage'
        return e

    if t.startswith('Cyb_') or t == 'Cyberware' or cat == 'Cyberware':
        e['kind'] = 'Cyberware'
        area = d.get('area')
        if t in ARMS:
            area = area or 'ArmsCW'
            e['group2'] = ARMS[t]
        if area:
            e['area'] = area
            e['group'] = CYBERWARE_AREAS.get(area, area)
        if area == 'SystemReplacementCW':
            for tag, group2 in (('Cyberdeck', 'Cyberdeck'), ('Sandevistan', 'Sandevistan'), ('Berserk', 'Berserk')):
                if tag in tags or tag.lower() in d['id'].lower():
                    e['group2'] = group2
                    break
        e['rng'] = True
        return e

    if t.startswith('Wea_'):
        e['kind'] = 'Weapon'
        if 'SmartWeapon' in tags:
            e['group'] = 'Smart'
        elif 'TechWeapon' in tags:
            e['group'] = 'Tech'
        elif 'PowerWeapon' in tags:
            e['group'] = 'Power'
        elif 'MeleeWeapon' in tags or 'Melee' in tags:
            e['group'] = 'Melee'
        else:
            e['group'] = 'Other'
        group2 = WEAPON_TYPES.get(t)
        if e['group'] == 'Melee':
            if 'BladeWeapon' in tags:
                group2 = 'Blade'
            elif 'BluntWeapon' in tags:
                group2 = 'Blunt'
        e['group2'] = group2 or t[4:]
        e['area'] = 'Weapon'
        e['rng'] = True
        return e

    if t.startswith('Clo_'):
        e['kind'] = 'Clothing'
        group, area = CLOTHING.get(t, (t[4:], d.get('area')))
        e['group'] = group
        if area:
            e['area'] = area
        e['rng'] = True
        return e

    if t == 'Prt_Program':
        e['kind'] = 'Quickhack'
        return e

    if t.startswith('Prt_') or d.get('part') or cat in ('WeaponMod', 'Part'):
        e['kind'] = 'Mod'
        if 'Scope' in t:
            e['group'] = 'Scope'
        elif 'Muzzle' in t:
            e['group'] = 'Muzzle'
        elif t == 'Prt_FabricEnhancer':
            e['group'] = 'Clothing'
        elif t == 'Prt_Fragment' or cat == 'Part':
            e['group'] = 'Cyberware'
            e['group2'] = 'Cyberware'
        else:
            e['group'] = 'Weapon'
        e['rng'] = True
        return e

    if t == 'Con_Skillbook':
        e['kind'] = 'Progression Shard'
        e['stack'] = True
        return e

    if t == 'Con_Ammo':
        e['kind'] = 'Ammo'
        return e

    if t.startswith('Con_') or cat == 'Consumable':
        e['kind'] = 'Consumable'
        group = CONSUMABLE_GROUPS.get(t)
        if not group:
            for tag in ('Alcohol', 'Drink', 'Food'):
                if tag in tags:
                    group = tag
                    break
        if group:
            e['group'] = group
        e['stack'] = True
        return e

    if t == 'Gen_CraftingMaterial':
        e['kind'] = 'Component'
        e['tag'] = 'Crafting'
        e['stack'] = True
        return e

    if t in ('Gen_Junk', 'Gen_Jewellery'):
        e['kind'] = 'Junk'
        e['stack'] = True
        return e

    if t == 'Gen_Readable':
        e['kind'] = 'Shard'
        return e

    e['kind'] = 'Misc'
    return e


def hidden(d, e):
    tags = tags_of(d)
    t = d.get('type') or ''
    if 'HideInUI' in tags or 'DummyPart' in tags or 'Deprecated' in tags or 'DeprecatedIconic' in tags:
        return True
    if t in ('Wea_VehiclePowerWeapon', 'Prt_FabricEnhancer'):
        return True
    if e['kind'] in ('Misc', 'Shard', 'Junk') and 'Quest' in tags:
        return True
    return False


entries = {}

# 1. Entries of the old database
for key, old in meta.items():
    e = dict(old)
    record = dump_by_id.get(e.get('id')) if key <= REAL_KEY_MAX else None

    if key > REAL_KEY_MAX:
        # Packs, facts, hacks, money: defined by the mod
        entries[key] = e
        continue

    if record is None:
        # Records without a display name in 2.x (deprecated) or not dumped (gadgets, slots)
        if e['kind'] not in ('Slot', 'Grenade', 'Ammo', 'Component', 'Money'):
            e['tweak'] = False
        entries[key] = e
        continue

    # Keep the English name for search (only once, the next dumps may be in other languages)
    if 'en' not in e and e.get('name') and all(ord(ch) < 128 for ch in e['name']):
        e['en'] = e['name']
    e['name'] = display_name(record)
    if e.get('en') == e['name']:
        e.pop('en')

    if record.get('desc'):
        e['comment'] = record['desc']
    else:
        e.pop('comment', None)

    # Stats descriptions from 1.x are outdated
    e.pop('desc', None)

    quality = fixed_quality(record)
    if quality:
        e['quality'] = quality
    elif e.get('kind') not in ('Component', 'Ammo', 'Money'):
        e.pop('quality', None)

    if e['kind'] == 'Cyberware' and record.get('area'):
        e['area'] = record['area']
        e['group'] = CYBERWARE_AREAS.get(record['area'], record['area'])

    if record.get('craft'):
        e['craft'] = e.get('craft') or True

    entries[key] = e

# 2. New entries from the dump
vehicle_names = set()
for d in sorted(dump, key=lambda x: x['id']):
    key = tdb_key(d['id'])
    if key in entries:
        continue

    e = {'id': d['id'], 'name': display_name(d)}
    e.update(classify(d))

    quality = fixed_quality(d)
    if quality and e['kind'] != 'Vehicle':
        e['quality'] = quality

    tags = tags_of(d)
    if 'IconicWeapon' in tags or any(t.startswith('Iconic_') for t in tags):
        e['iconic'] = True
    if 'EP1' in tags and 'tag' not in e:
        e['tag'] = 'EP1'
    if d.get('craft'):
        e['craft'] = True
    if 'Quest' in tags and e['kind'] not in ('Vehicle',):
        e['quest'] = True
    if d.get('desc'):
        e['comment'] = d['desc']

    if hidden(d, e):
        e['tweak'] = False

    # Many traffic vehicles share the same name, keep one visible per name
    if e['kind'] == 'Vehicle' and not e.get('set'):
        if e['name'] in vehicle_names:
            e['tweak'] = False
        vehicle_names.add(e['name'])

    entries[key] = e

# 3. Output
KIND_ORDER = ['Ammo', 'Clothing', 'Weapon', 'Cyberware', 'Mod', 'Quickhack', 'Grenade', 'Consumable',
              'Progression Shard', 'Component', 'Junk', 'Misc', 'Shard', 'Vehicle', 'Money', 'Slot', 'Fact', 'Hack', 'Pack']
FIELD_ORDER = ['id', 'tweak', 'name', 'en', 'kind', 'pack', 'quality', 'max', 'group', 'group2', 'tag', 'set', 'iconic',
               'rng', 'stack', 'craft', 'quest', 'area', 'mod', 'ref', 'comment', 'desc']


def lua_str(s):
    out = []
    for ch in s:
        if ch == '\\':
            out.append('\\\\')
        elif ch == '"':
            out.append('\\"')
        elif ch == '\n':
            out.append('\\n')
        elif ch == '\r':
            continue
        elif ch == '\t':
            out.append('\\t')
        elif ord(ch) < 32:
            out.append('\\%03d' % ord(ch))
        else:
            out.append(ch)
    return '"' + ''.join(out) + '"'


def lua_value(field, v):
    if isinstance(v, bool):
        return 'true' if v else 'false'
    if isinstance(v, (int, float)):
        if field == 'ref':
            return '0x%016X' % v
        if isinstance(v, float) and v.is_integer():
            v = int(v)
        return str(v)
    return lua_str(str(v))


def sort_key(item):
    key, e = item
    kind = e.get('kind', '')
    ko = KIND_ORDER.index(kind) if kind in KIND_ORDER else len(KIND_ORDER)
    return (ko, (e.get('name') or ''), e.get('id') or '', key)


lines = ['return {']
for key, e in sorted(entries.items(), key=sort_key):
    fields = []
    for f in FIELD_ORDER:
        if f in e and e[f] is not None:
            fields.append('%s = %s' % (f, lua_value(f, e[f])))
    for f in sorted(e):
        if f not in FIELD_ORDER and not f.startswith('_') and e[f] is not None:
            fields.append('%s = %s' % (f, lua_value(f, e[f])))
    lines.append('[0x%016X] = { %s, },' % (key, ', '.join(fields)))
lines.append('}')

open(OUT_PATH, 'w', encoding='utf-8').write('\n'.join(lines) + '\n')

stats = Counter(e['kind'] for e in entries.values())
visible = Counter(e['kind'] for e in entries.values() if e.get('tweak') is not False)
print('entries', len(entries))
for k in sorted(stats, key=lambda k: -stats[k]):
    print('  %-18s %5d (visible %d)' % (k, stats[k], visible[k]))
