"""8.1 / 18414. Compare real Andorhal snapshots on DISPOSABLE local servers.

Use --sql to print read-only SELECTs. Save their tab-separated --batch --raw
--skip-column-names output outside the repository before/after applying through
the launcher. Use --mode stock for an upgrade or a new installation, and
--mode preserve for a customized, already-fixed or second-pass installation.
For an instrumented test, supply --before-run old --after-run new. Each prefix
points to .Server.log, .DBErrors.log and .SAITrace.log from a complete startup
and shutdown. On QA only, trace entries 44329, 44360, -9932678, -9932679 and
4432900 through 4432905. Both towers have to be active during each test.
Do not capture a player's private data. No login or DB operation in this tool.
"""
import argparse
from collections import Counter
import re
from pathlib import Path

ROW_FIELDS = {"npc": 10, "spawn": 28, "action": 30, "goal": 7, "condition": 16}
SMART_AI = "SmartAI".encode("ascii").hex().upper()

SQL = """
SELECT 'npc',entry,HEX(AIName),HEX(ScriptName),HEX(name),faction_A,faction_H,type,unit_flags,flags_extra
  FROM world.creature_template WHERE entry IN (44329,44360) ORDER BY entry;
SELECT 'spawn',c.* FROM world.creature c WHERE id IN (44329,44360) ORDER BY guid;
SELECT 'action',s.* FROM world.smart_scripts s
  WHERE entryorguid IN (44329,44360,-9932678,-9932679,83701) OR entryorguid BETWEEN 4432900 AND 4432905
  ORDER BY entryorguid,source_type,id,link;
SELECT 'goal',id,questId,type,objectId,amount,flags FROM world.quest_objective
  WHERE questId IN (26922,27161,26925,27164) ORDER BY questId,id;
SELECT 'condition',c.* FROM world.conditions c
  WHERE (SourceTypeOrReferenceId=13 AND SourceEntry IN (83108,83109,82875,82861))
  OR (SourceTypeOrReferenceId=22 AND (SourceEntry IN (-9932678,-9932679,44360,44329) OR SourceEntry BETWEEN 4432900 AND 4432905))
  ORDER BY SourceTypeOrReferenceId,SourceEntry,SourceGroup,ElseGroup,ConditionValue2;
"""


def require(ok, message):
    if not ok:
        raise SystemExit("FAIL " + message)


def read(path):
    out = []
    for line in path.read_text(encoding="utf-8-sig").splitlines():
        parts = line.split("\t")
        require(ROW_FIELDS.get(parts[0]) == len(parts),
                "invalid or truncated snapshot row")
        out.append(parts)
    require(out and any(r[0] == "npc" for r in out), "empty or missing snapshot")
    return out


def stock_guard(rows):
    """Check the migration's actual guard against the reference DB, including the verifier."""
    sql = (Path(__file__).resolve().parents[1] / "sql" / "updates" /
           "0003_dbfix_andorhal_44329.sql").read_text(encoding="utf-8-sig")
    checks = [line[10:].strip() for line in sql.splitlines() if line.startswith("-- verify:")]
    dml = " ".join(" ".join(line.split()) for line in sql.splitlines()
                   if line.strip() and not line.startswith("--"))
    prefix = "UPDATE world.creature_template SET AIName = 'SmartAI' WHERE "
    require(dml.startswith(prefix) and dml.count(";") == 1 and dml.endswith(";"),
            "expected one guarded AI update")
    predicate = dml[len(prefix):-1]
    require(checks == ["SELECT NOT EXISTS (SELECT 1 FROM world.creature_template WHERE " +
                       predicate + ")"], "verification and data predicates disagree")
    # The 28 fields match the 8.1 numeric columns. Descriptive comments are excluded.
    expected = Counter(":".join(row[1:29]) for row in rows
                       if row[0] == "action" and row[1] != "83701")
    actual = Counter(re.findall(r"'([-0-9.:]+:[-0-9.:]+)'", predicate))
    require(len(actual) == 25 and actual == expected, "missing or changed behavior fields")
    require(sum(row[:3] == ["action", "83701", "6"] for row in rows) == 10,
            "missing Araj spell actions")
    require({(r[2], r[3], r[9]) for r in rows if r[0] == "condition"} ==
            {("1", "83108", "44329"), ("1", "83108", "44360"), ("2", "83109", "44329")},
            "missing spell conditions")


def compare(before, after, mode):
    a, b = read(before), read(after)
    if mode == "preserve":
        require(a == b, "custom or already-applied server was changed")
        print("PASS existing rows preserved")
        return
    stock_guard(a)
    targets = [r for r in a if r[:2] == ["npc", "44329"]]
    require(len(targets) == 1 and targets[0][2:4] == ["", ""], "unmodified 44329 required")
    require(any(r[:4] == ["npc", "44360", SMART_AI, ""] for r in a), "wrong bone animus AI")
    require([(r[1], r[2]) for r in a if r[0] == "spawn"] ==
            [("9932678", "44360"), ("9932679", "44360")], "unexpected static spawns")
    require({(r[2], r[3], r[4], r[5]) for r in a if r[0] == "goal" and r[2] in ("26922", "27161")} ==
            {("26922", "0", "44360", "1"), ("26922", "0", "44329", "5"),
             ("27161", "0", "44360", "1"), ("27161", "0", "44329", "5")}, "missing Horde/Alliance objectives")
    require({(r[5], r[13]) for r in a if r[:3] == ["action", "44329", "0"]} ==
            {("54", "89"), ("1", "51")}, "missing summoned movement or out-of-combat action")
    for owner in ("-9932678", "-9932679"):
        chain = {(r[5], r[9], r[13], r[14]) for r in a if r[:3] == ["action", owner, "0"]}
        require(("8", "83108", "11", "83109") in chain, "missing grenade credit")
        require(any(k[:3] == ("17", "44329", "87") for k in chain), "missing timed action request")
    require(any(r[:4] == ["npc", "44329", SMART_AI, ""] for r in b), "44329 still lacks SmartAI")
    targets[0][2] = SMART_AI  # SmartAI, preserving exact case
    require(a == b, "more than 44329.AIName changed in captured data")
    print("PASS enabled SmartAI on 44329 only, both summoners, 26922/27161 and spell conditions intact")


def trace(prefix, patched):
    """Require actual work at both towers, not just a quiet log."""
    def log(name):
        return Path(str(prefix) + "." + name + ".log").read_text(
            encoding="utf-8-sig", errors="replace")

    server = log("Server")
    require("World initialized in" in server and "Halting process..." in server,
            "incomplete world run")
    require("SmartAI trace ARMED" in server, "trace not armed")
    errors = log("DBErrors")
    load = errors.count("Creature entry 44329 has SmartAI scripts, but its AIName is not 'SmartAI'")
    skipped = errors.count("Entry: 44329) is not using SmartAI")
    sources, movement, home, cleanup = Counter(), set(), set(), set()
    # Each summoner chooses from its own three timed lists, all using action 101.
    lists = {"9932678": {"4432900", "4432901", "4432902"},
             "9932679": {"4432903", "4432904", "4432905"}}
    parents = {}
    home_lists = {}
    movers = {}
    with Path(str(prefix) + ".SAITrace.log").open(encoding="utf-8-sig", errors="replace") as stream:
        for line in stream:
            if "SAITRACE: action entry=" not in line:
                continue
            fields = dict(re.findall(r"(\w+)=(-?\d+)", line))
            key = fields["entry"], fields["action"]
            actor = fields.get("me")
            if key in (("-9932678", "87"), ("-9932679", "87")):
                sources[key[0]] += 1
                owner = key[0][1:]
                require(actor == owner, "wrong summoner GUID")
                child = fields["invoker"]
                require(child not in parents, "duplicate summon GUID")
                parents[child] = owner
            elif key == ("44329", "89"):
                movement.add(actor)
                movers[actor] = fields["invoker"]
            elif key == ("44329", "51"):
                cleanup.add(actor)
            elif key[1] == "101" and fields.get("src") == "9":
                home.add(actor)
                home_lists.setdefault(actor, set()).add(key[0])
    received = set(parents)
    require(len(sources) == 2 and "0" not in received, "need actual summons at both towers")
    calls = sum(sources.values())
    print(prefix.name, "AI load errors", load, "skipped", skipped, "calls", calls,
          "movement", len(received & movement), "home", len(received & home),
          "out-of-combat", len(received & cleanup))
    if patched:
        require(load == skipped == 0, "44329 still logged AI errors")
        require(received <= movement, "missing summoned movement for one or more targets")
        require(all(movers[g] == parents[g] for g in received), "wrong movement owner")
        require(all(home_lists[g] <= lists[parents[g]] for g in received & home),
                "wrong timed list for summon owner")
        for owner in lists:
            ids = {g for g in received if parents[g] == owner}
            require(ids & home & cleanup, "missing complete trace for tower " + owner)
            print("tower", owner, "summons", len(ids), "home", len(ids & home),
                  "out-of-combat", len(ids & cleanup))
    else:
        require(load == 2 and calls == skipped > 0, "missing failing 8.1 baseline")
        require(not (movement or cleanup or (received & home)), "already fixed baseline")


def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("--sql", action="store_true")
    p.add_argument("--mode", choices=("stock","preserve"), default="stock")
    p.add_argument("--before", type=Path)
    p.add_argument("--after", type=Path)
    p.add_argument("--before-run", type=Path)
    p.add_argument("--after-run", type=Path)
    a = p.parse_args()
    if a.sql:
        print(SQL.strip())
        return
    if not a.before or not a.after:
        p.error("supply --before and --after")
    compare(a.before, a.after, a.mode)
    if bool(a.before_run) != bool(a.after_run):
        p.error("supply both --before-run and --after-run")
    if a.before_run:
        trace(a.before_run, False)
        trace(a.after_run, True)
        print("PASS baseline reproduced and real summon actions observed after patch")

if __name__ == "__main__":
    main()
