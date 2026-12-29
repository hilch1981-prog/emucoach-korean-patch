"""Compare offline 8.1 snapshots and actual world start logs. No DB writes.

Use the same signed stock media and previous Korean patch for both sides.
Capture 'before' without 0002 and 'after' with 0002. The query below uses
MySQL batch mode, --skip-column-names --raw, the world schema and UTF-8.
Keep logs and snapshots off Git. No credentials or private text are needed.
"""
from collections import Counter
from pathlib import Path
import argparse
import re

COMMON = """
SELECT 'TXT',id,locale,IFNULL(SHA2(CAST(description AS BINARY),256),'none')
FROM world.locales_quest_objective ORDER BY id,locale;
SELECT 'U',questId,id,`index`,type,objectId,amount,flags
FROM world.quest_objective ORDER BY id;
"""
ARCHIVE = """
SELECT 'HOLD',objective_id,language_id,SHA2(original_bytes,256),LOWER(content_sha256),reason
FROM world.pandaria_ko_objective_0002 ORDER BY objective_id,language_id;
"""

def require(ok, message):
    if not ok:
        raise SystemExit('FAIL ' + message)

def snapshot(path):
    active, held, reasons, objectives = {}, {}, Counter(), Counter()
    for line in path.read_text(encoding='utf-8-sig').splitlines():
        fields = line.split('\t')
        if fields[0] == 'U':
            objectives[tuple(fields[1:])] += 1
            continue
        require(fields[0] in ('TXT','HOLD'), 'unexpected snapshot record')
        key = int(fields[1]), int(fields[2])
        store = active if fields[0] == 'TXT' else held
        require(key not in store, 'duplicate record')
        store[key] = fields[3]
        if fields[0] == 'HOLD':
            require(fields[3] == fields[4], 'archive did not retain original bytes')
            reasons[fields[5]] += 1
    return active, held, reasons, objectives

def warnings(path):
    raw = path.read_bytes()
    return Counter((int(obj), int(lang)) for lang, obj in re.findall(
        rb'Quest Objective locale (\d+) has invalid Quest Objective (\d+)!', raw))

def main():
    p = argparse.ArgumentParser(description=__doc__)
    for key in ('before','after','before-log','after-log'):
        p.add_argument('--'+key, type=Path, required=True)
    a = p.parse_args()
    expected = warnings(a.before_log)
    require(len(expected) == sum(expected.values()) == 680, 'wrong 8.1 reference log')
    require(len({i for i,l in expected}) == 177, 'reference objective IDs')
    original, unused, _, old_goals = snapshot(a.before)
    active, held, reasons, new_goals = snapshot(a.after)
    require(not unused and set(expected) <= original.keys(), 'incomplete starting snapshot')
    require(len(original) == 48440 and sum(old_goals.values()) == 18163, 'reference rows')
    server = a.after_log.with_name('Server.log').read_bytes()
    require(b'World initialized in' in server and b'Halting process...' in server,
            'expected a real world startup and normal shutdown')
    require(b'Quest Objective 270827 has invalid type 14!' in a.after_log.read_bytes(),
            'missing independent log evidence, check the 8.1 database and logger')
    require(not warnings(a.after_log), 'quest objective locale warnings still present')
    require(set(held) == set(expected), 'archived keys differ from actual warnings')
    require(reasons == Counter(disabled=626, creature=40, gameobject=12, type14=2),
            'reason mismatch')
    require(held.keys().isdisjoint(active), 'locale present in both locations')
    require(active == {k:v for k,v in original.items() if k not in expected},
            'active rows changed unexpectedly')
    require({**active, **held} == original, 'translations lost or altered')
    require(old_goals == new_goals, 'quest objective definitions changed')
    print('PASS 680 warnings resolved, 177 IDs, original data recoverable.')
    print('PASS',len(active),'active locale rows +',len(held),'held,',
          sum(old_goals.values()),'unchanged objectives')
    require(len({l for i,l in held})==11 and sum(l==1 for i,l in held)==4,
            'unexpected affected locale counts')
    print('PASS 11 affected locale totals',sorted(Counter(loc for oid,loc in held).items()))

if __name__ == '__main__':
    main()
