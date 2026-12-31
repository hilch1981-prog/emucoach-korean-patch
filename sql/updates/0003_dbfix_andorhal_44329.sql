-- requires-launcher: 3.4.5
-- EmuCoach Premium 8.1 / 18414. Andorhal, quests 26922 and 27161.
-- The two original 44360 spawns call timed action lists on summoned 44329.
-- Restore the missing receiver only. No new spawns, spell edits or timer changes.
-- Compare all 28 behavior fields, excluding comments. Keep custom scripts untouched.
-- LIMIT 1 materializes the other template before the single-table update.
-- A customized, absent or previously fixed entry is a successful no-op.
-- verify: SELECT NOT EXISTS (SELECT 1 FROM world.creature_template WHERE entry = 44329 AND OCTET_LENGTH(AIName) = 0 AND OCTET_LENGTH(ScriptName) = 0 AND CAST(name AS BINARY) = 'Stickbone Berserker' AND faction_A = 974 AND faction_H = 974 AND type = 6 AND unit_flags = 32768 AND flags_extra = 64 AND EXISTS ( SELECT 1 FROM ( SELECT AIName, ScriptName FROM world.creature_template WHERE entry = 44360 LIMIT 1 ) AS animus WHERE CAST(AIName AS BINARY) = 'SmartAI' AND OCTET_LENGTH(ScriptName) = 0 ) AND ( SELECT COUNT(*) = 2 AND COUNT(DISTINCT guid) = 2 AND SUM(id = 44360 AND guid IN (9932678,9932679) AND map = 0 AND zoneId = 28 AND areaId = 193) = 2 FROM world.creature WHERE id IN (44329,44360) ) AND ( SELECT COUNT(*) = 4 AND COUNT(DISTINCT questId,objectId) = 4 AND SUM(type = 0 AND flags = 0 AND ((objectId = 44329 AND amount = 5) OR (objectId = 44360 AND amount = 1))) = 4 FROM world.quest_objective WHERE questId IN (26922,27161) ) AND ( SELECT COUNT(*) = 3 AND COUNT(DISTINCT SourceEntry,ConditionValue2) = 3 AND SUM(SourceTypeOrReferenceId = 13 AND SourceId = 0 AND ConditionTypeOrReference = 31 AND ConditionTarget = 0 AND ConditionValue1 = 3 AND ConditionValue3 = 0 AND NegativeCondition = 0 AND OCTET_LENGTH(ScriptName) = 0 AND (SourceEntry,SourceGroup,ElseGroup,ConditionValue2) IN ((83108,1,0,44329),(83108,1,1,44360),(83109,2,0,44329))) = 3 FROM world.conditions WHERE (SourceTypeOrReferenceId = 13 AND SourceEntry IN (83108,83109,82875,82861)) OR (SourceTypeOrReferenceId = 22 AND (SourceEntry IN (-9932678,-9932679,44329,44360) OR SourceEntry BETWEEN 4432900 AND 4432905)) ) AND ( SELECT COUNT(*) = 25 AND COUNT(DISTINCT entryorguid,source_type,id) = 25 AND SUM(CONCAT_WS(':', entryorguid,source_type,id,link,event_type,event_phase_mask,event_chance,event_flags, event_param1,event_param2,event_param3,event_param4,action_type,action_param1, action_param2,action_param3,action_param4,action_param5,action_param6,target_type, target_param1,target_param2,target_param3,target_param4,target_x,target_y,target_z,target_o ) IN ( '-9932679:0:0:0:1:0:100:0:1000:2000:1000:2000:11:82875:3:0:0:0:0:1:0:0:0:0:0:0:0:0', '-9932679:0:1:2:8:0:100:0:83108:0:0:0:11:83109:0:0:0:0:0:1:0:0:0:0:0:0:0:0', '-9932679:0:2:3:61:0:100:0:0:0:0:0:41:0:0:0:0:0:0:13:204966:0:15:0:0:0:0:0', '-9932679:0:3:0:61:0:100:0:0:0:0:0:41:0:0:0:0:0:0:1:0:0:0:0:0:0:0:0', '-9932679:0:4:0:17:0:100:0:44329:0:0:0:87:4432905:4432903:4432904:4432904:4432904:4432904:7:0:0:0:0:0:0:0:0', '-9932679:0:5:0:11:0:100:0:0:0:0:0:50:204966:0:0:0:0:0:1:0:0:0:0:0:0:0:0', '-9932678:0:0:0:1:0:100:0:1000:2000:1000:2000:11:82875:3:0:0:0:0:1:0:0:0:0:0:0:0:0', '-9932678:0:1:2:8:0:100:0:83108:0:0:0:11:83109:0:0:0:0:0:1:0:0:0:0:0:0:0:0', '-9932678:0:2:3:61:0:100:0:0:0:0:0:41:0:0:0:0:0:0:13:204966:0:15:0:0:0:0:0', '-9932678:0:3:0:61:0:100:0:0:0:0:0:41:0:0:0:0:0:0:1:0:0:0:0:0:0:0:0', '-9932678:0:4:0:17:0:100:0:44329:0:0:0:87:4432900:4432901:4432902:4432902:4432902:4432902:7:0:0:0:0:0:0:0:0', '-9932678:0:5:0:11:0:100:0:0:0:0:0:50:204966:0:0:0:0:0:1:0:0:0:0:0:0:0:0', '44329:0:0:0:54:0:100:0:0:0:0:0:89:10:0:0:0:0:0:1:0:0:0:0:0:0:0:0', '44329:0:1:0:1:0:100:0:30000:38000:30000:38000:51:0:0:0:0:0:0:1:0:0:0:0:0:0:0:0', '44360:0:0:0:1:0:100:0:3900:6500:6800:9300:11:82875:3:0:0:0:0:1:0:0:0:0:0:0:0:0', '44360:0:1:2:8:0:100:0:83108:0:0:0:11:83109:0:0:0:0:0:1:0:0:0:0:0:0:0:0', '44360:0:2:3:61:0:100:0:83108:0:0:0:41:0:0:0:0:0:0:13:204966:0:15:0:0:0:0:0', '44360:0:3:0:61:0:100:0:83108:0:0:0:41:0:0:0:0:0:0:1:0:0:0:0:0:0:0:0', '44360:0:4:0:11:0:100:0:0:0:0:0:32:0:0:0:0:0:0:13:204966:0:15:0:0:0:0:0', '4432900:9:0:0:0:0:100:0:0:0:0:0:101:0:0:0:0:0:0:1:0:0:0:0:0:0:0:0', '4432901:9:0:0:0:0:100:0:0:0:0:0:101:0:0:0:0:0:0:8:0:0:0:0:1466.01:-1402.54:67.0385:0', '4432902:9:0:0:0:0:100:0:0:0:0:0:101:0:0:0:0:0:0:8:0:0:0:0:1458.38:-1396.7:64.988:0', '4432903:9:0:0:0:0:100:0:0:0:0:0:101:0:0:0:0:0:0:8:0:0:0:0:1552.63:-1488.49:67.617:0', '4432904:9:0:0:0:0:100:0:0:0:0:0:101:0:0:0:0:0:0:8:0:0:0:0:1550.92:-1499.44:65.181:0', '4432905:9:0:0:0:0:100:0:0:0:0:0:101:0:0:0:0:0:0:1:0:0:0:0:0:0:0:0' )) = 25 FROM world.smart_scripts WHERE entryorguid IN (-9932678,-9932679,44329,44360) OR entryorguid BETWEEN 4432900 AND 4432905 ))

UPDATE world.creature_template
SET AIName = 'SmartAI'
WHERE entry = 44329
  AND OCTET_LENGTH(AIName) = 0 AND OCTET_LENGTH(ScriptName) = 0
  AND CAST(name AS BINARY) = 'Stickbone Berserker'
  AND faction_A = 974 AND faction_H = 974 AND type = 6 AND unit_flags = 32768 AND flags_extra = 64
  AND EXISTS (
    SELECT 1 FROM (
      SELECT AIName, ScriptName FROM world.creature_template WHERE entry = 44360 LIMIT 1
    ) AS animus
    WHERE CAST(AIName AS BINARY) = 'SmartAI' AND OCTET_LENGTH(ScriptName) = 0
  )
  AND (
    SELECT COUNT(*) = 2 AND COUNT(DISTINCT guid) = 2
      AND SUM(id = 44360 AND guid IN (9932678,9932679) AND map = 0 AND zoneId = 28 AND areaId = 193) = 2
    FROM world.creature WHERE id IN (44329,44360)
  )
  AND (
    SELECT COUNT(*) = 4 AND COUNT(DISTINCT questId,objectId) = 4
      AND SUM(type = 0 AND flags = 0 AND ((objectId = 44329 AND amount = 5) OR (objectId = 44360 AND amount = 1))) = 4
    FROM world.quest_objective WHERE questId IN (26922,27161)
  )
  AND (
    SELECT COUNT(*) = 3 AND COUNT(DISTINCT SourceEntry,ConditionValue2) = 3
      AND SUM(SourceTypeOrReferenceId = 13 AND SourceId = 0 AND ConditionTypeOrReference = 31
        AND ConditionTarget = 0 AND ConditionValue1 = 3 AND ConditionValue3 = 0 AND NegativeCondition = 0
        AND OCTET_LENGTH(ScriptName) = 0
        AND (SourceEntry,SourceGroup,ElseGroup,ConditionValue2) IN
          ((83108,1,0,44329),(83108,1,1,44360),(83109,2,0,44329))) = 3
    FROM world.conditions
    WHERE (SourceTypeOrReferenceId = 13 AND SourceEntry IN (83108,83109,82875,82861))
       OR (SourceTypeOrReferenceId = 22 AND
          (SourceEntry IN (-9932678,-9932679,44329,44360) OR SourceEntry BETWEEN 4432900 AND 4432905))
  )
  AND (
    SELECT COUNT(*) = 25 AND COUNT(DISTINCT entryorguid,source_type,id) = 25
      AND SUM(CONCAT_WS(':',
        entryorguid,source_type,id,link,event_type,event_phase_mask,event_chance,event_flags,
        event_param1,event_param2,event_param3,event_param4,action_type,action_param1,
        action_param2,action_param3,action_param4,action_param5,action_param6,target_type,
        target_param1,target_param2,target_param3,target_param4,target_x,target_y,target_z,target_o
      ) IN (
       '-9932679:0:0:0:1:0:100:0:1000:2000:1000:2000:11:82875:3:0:0:0:0:1:0:0:0:0:0:0:0:0',
       '-9932679:0:1:2:8:0:100:0:83108:0:0:0:11:83109:0:0:0:0:0:1:0:0:0:0:0:0:0:0',
       '-9932679:0:2:3:61:0:100:0:0:0:0:0:41:0:0:0:0:0:0:13:204966:0:15:0:0:0:0:0',
       '-9932679:0:3:0:61:0:100:0:0:0:0:0:41:0:0:0:0:0:0:1:0:0:0:0:0:0:0:0',
       '-9932679:0:4:0:17:0:100:0:44329:0:0:0:87:4432905:4432903:4432904:4432904:4432904:4432904:7:0:0:0:0:0:0:0:0',
       '-9932679:0:5:0:11:0:100:0:0:0:0:0:50:204966:0:0:0:0:0:1:0:0:0:0:0:0:0:0',
       '-9932678:0:0:0:1:0:100:0:1000:2000:1000:2000:11:82875:3:0:0:0:0:1:0:0:0:0:0:0:0:0',
       '-9932678:0:1:2:8:0:100:0:83108:0:0:0:11:83109:0:0:0:0:0:1:0:0:0:0:0:0:0:0',
       '-9932678:0:2:3:61:0:100:0:0:0:0:0:41:0:0:0:0:0:0:13:204966:0:15:0:0:0:0:0',
       '-9932678:0:3:0:61:0:100:0:0:0:0:0:41:0:0:0:0:0:0:1:0:0:0:0:0:0:0:0',
       '-9932678:0:4:0:17:0:100:0:44329:0:0:0:87:4432900:4432901:4432902:4432902:4432902:4432902:7:0:0:0:0:0:0:0:0',
       '-9932678:0:5:0:11:0:100:0:0:0:0:0:50:204966:0:0:0:0:0:1:0:0:0:0:0:0:0:0',
       '44329:0:0:0:54:0:100:0:0:0:0:0:89:10:0:0:0:0:0:1:0:0:0:0:0:0:0:0',
       '44329:0:1:0:1:0:100:0:30000:38000:30000:38000:51:0:0:0:0:0:0:1:0:0:0:0:0:0:0:0',
       '44360:0:0:0:1:0:100:0:3900:6500:6800:9300:11:82875:3:0:0:0:0:1:0:0:0:0:0:0:0:0',
       '44360:0:1:2:8:0:100:0:83108:0:0:0:11:83109:0:0:0:0:0:1:0:0:0:0:0:0:0:0',
       '44360:0:2:3:61:0:100:0:83108:0:0:0:41:0:0:0:0:0:0:13:204966:0:15:0:0:0:0:0',
       '44360:0:3:0:61:0:100:0:83108:0:0:0:41:0:0:0:0:0:0:1:0:0:0:0:0:0:0:0',
       '44360:0:4:0:11:0:100:0:0:0:0:0:32:0:0:0:0:0:0:13:204966:0:15:0:0:0:0:0',
       '4432900:9:0:0:0:0:100:0:0:0:0:0:101:0:0:0:0:0:0:1:0:0:0:0:0:0:0:0',
       '4432901:9:0:0:0:0:100:0:0:0:0:0:101:0:0:0:0:0:0:8:0:0:0:0:1466.01:-1402.54:67.0385:0',
       '4432902:9:0:0:0:0:100:0:0:0:0:0:101:0:0:0:0:0:0:8:0:0:0:0:1458.38:-1396.7:64.988:0',
       '4432903:9:0:0:0:0:100:0:0:0:0:0:101:0:0:0:0:0:0:8:0:0:0:0:1552.63:-1488.49:67.617:0',
       '4432904:9:0:0:0:0:100:0:0:0:0:0:101:0:0:0:0:0:0:8:0:0:0:0:1550.92:-1499.44:65.181:0',
       '4432905:9:0:0:0:0:100:0:0:0:0:0:101:0:0:0:0:0:0:1:0:0:0:0:0:0:0:0'
      )) = 25
    FROM world.smart_scripts
    WHERE entryorguid IN (-9932678,-9932679,44329,44360) OR entryorguid BETWEEN 4432900 AND 4432905
  );
