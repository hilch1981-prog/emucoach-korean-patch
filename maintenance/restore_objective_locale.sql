-- Manual recovery for one verified objective/locale after the server data was repaired.
-- Not included in the automatic updates. Stop world/auth, back up the DB, keep MySQL local.
-- Replace the two NULLs with the reviewed numeric IDs, then review the SELECT first.
-- NULL defaults do nothing. Existing translations are never overwritten.
SET @objective_id = NULL;
SET @language_id = NULL;

SELECT objective_id, language_id, quest_ref, reason, content_sha256,
       OCTET_LENGTH(original_bytes) AS saved_bytes
FROM world.pandaria_ko_objective_0002
WHERE objective_id=@objective_id AND language_id=@language_id;

INSERT INTO world.locales_quest_objective (id, locale, description)
SELECT a.objective_id, a.language_id, CONVERT(a.original_bytes USING utf8mb4)
FROM world.pandaria_ko_objective_0002 a
JOIN world.quest_template q ON q.Id=a.quest_ref
JOIN world.quest_objective o ON o.id=a.objective_id AND o.questId=q.Id
LEFT JOIN world.locales_quest_objective l ON l.id=a.objective_id AND l.locale=a.language_id
WHERE a.objective_id=@objective_id AND a.language_id=@language_id AND l.id IS NULL
  AND (SELECT COUNT(*) FROM world.pandaria_ko_objective_0002
       WHERE objective_id=@objective_id AND language_id=@language_id)=1
  AND (SELECT COUNT(*) FROM world.quest_objective WHERE id=@objective_id)=1
  AND o.`index`=a.goal_index AND o.type=a.goal_type AND o.objectId=a.source_entry
  AND o.amount=a.needed_count AND o.flags=a.goal_flags
  AND SHA2(CAST(o.description AS BINARY),256)=a.goal_sha256
  AND SHA2(a.original_bytes,256)=a.content_sha256
  AND SHA2(CAST(CONVERT(a.original_bytes USING utf8mb4) AS BINARY),256)=a.content_sha256
  AND NOT EXISTS (SELECT 1 FROM world.disables WHERE sourceType=1 AND entry=a.quest_ref)
  AND a.reason IN ('disabled','creature','gameobject') AND o.type<>14
  AND (o.type<>0 OR EXISTS (SELECT 1 FROM world.creature_template WHERE entry=o.objectId))
  AND (o.type<>2 OR EXISTS (SELECT 1 FROM world.gameobject_template WHERE entry=o.objectId));

SELECT ROW_COUNT() AS restored_rows;
SELECT l.id, l.locale, SHA2(CAST(l.description AS BINARY),256)=a.content_sha256 AS same_as_archive
FROM world.locales_quest_objective l
JOIN world.pandaria_ko_objective_0002 a ON l.id=a.objective_id AND l.locale=a.language_id
WHERE l.id=@objective_id AND l.locale=@language_id;
