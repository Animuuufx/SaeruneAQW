-- Saerune aura-system repair
-- Safe to run on an existing database. No tables are dropped or recreated.

UPDATE auras SET DamageTakenDecrease = -0.10 WHERE Name = 'Armor Shred';
UPDATE auras_effects SET Value = 10.00, Type = '-'
WHERE AuraID = (SELECT id FROM auras WHERE Name = 'Armor Shred' LIMIT 1) AND Stat = 'cai';

UPDATE auras_effects SET Stat = 'thi', Value = 10.00, Type = '*'
WHERE AuraID = (SELECT id FROM auras WHERE Name = 'Aggression' LIMIT 1) AND Stat = 'thi';

INSERT INTO auras_effects (id, AuraID, Stat, Value, Type)
SELECT (SELECT COALESCE(MAX(id), 0) + 1 FROM auras_effects), a.id, 'cao', 10.00, '+'
FROM auras a
WHERE a.Name = 'Aggression'
AND NOT EXISTS (SELECT 1 FROM auras_effects ae WHERE ae.AuraID = a.id AND ae.Stat = 'cao');

UPDATE auras_effects SET Stat = 'cai', Value = 10.00, Type = '+'
WHERE AuraID = (SELECT id FROM auras WHERE Name = 'Resolute' LIMIT 1) AND Stat = 'cao';

INSERT INTO auras (id, Name, Duration, Category, Chance, DamageIncrease, DamageTakenDecrease)
SELECT COALESCE(MAX(id), 0) + 1, 'Prepared Strike', 30, 'none', 1.00, 0.00, 0.00
FROM auras
WHERE NOT EXISTS (SELECT 1 FROM auras WHERE Name = 'Prepared Strike');

UPDATE auras SET Duration = 30, Category = 'none', Chance = 1.00,
DamageIncrease = 0.00, DamageTakenDecrease = 0.00
WHERE Name = 'Prepared Strike';

UPDATE skills SET Target = 's', Damage = 0.00 WHERE Name = 'Prepared Strike';

INSERT INTO skills_auras (id, SkillID, AuraID)
SELECT (SELECT COALESCE(MAX(id), 0) + 1 FROM skills_auras), s.id, a.id
FROM skills s JOIN auras a ON a.Name = 'Prepared Strike'
WHERE s.Name = 'Prepared Strike'
AND NOT EXISTS (SELECT 1 FROM skills_auras sa WHERE sa.SkillID = s.id AND sa.AuraID = a.id);

UPDATE auras_effects SET Stat = 'thi', Value = 30.00, Type = '+'
WHERE AuraID = (SELECT id FROM auras WHERE Name = 'Fortune' LIMIT 1) AND Stat = 'thi';
