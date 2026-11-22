-- 本地存量待审题审核、岗位补齐及无效内容下线快照，无DDL。主网通过同步接收更新，请勿重复直接执行到主网。
SET NAMES utf8mb4;
START TRANSACTION;
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '0b10d1a7-0434-40fc-8711-08cad3e14437' AS anon_1, '0033481f-f839-40e3-bf66-4f4bf3b3bb14' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:00.622749' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '0033481f-f839-40e3-bf66-4f4bf3b3bb14' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:01' WHERE question_items.id = '0033481f-f839-40e3-bf66-4f4bf3b3bb14' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '6f4bd4f9-c324-4d95-8a0d-ce36c319784d' AS anon_1, '007d76d7-9c31-41a9-96a0-316c240fd16c' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:00.660149' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '007d76d7-9c31-41a9-96a0-316c240fd16c' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:01' WHERE question_items.id = '007d76d7-9c31-41a9-96a0-316c240fd16c' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["AI"]', position_codes_json='["AI_APPLICATION"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:01' WHERE question_items.id = '00820c6d-03ed-42d3-93e9-4d48aa58b810' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["AI"]', position_codes_json='["AI_ALGORITHM"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:01' WHERE question_items.id = '00a1cb49-fd91-4080-9b5b-c229193db985' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'cf1c26e4-1f64-45c5-9b6c-b9f67877d7a3' AS anon_1, '00fb3a9f-9bfd-46ca-8f13-bf62a706fe66' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:00.699243' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '00fb3a9f-9bfd-46ca-8f13-bf62a706fe66' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:01' WHERE question_items.id = '00fb3a9f-9bfd-46ca-8f13-bf62a706fe66' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'f98781a1-95bc-4114-a3e6-8c1bb48834c0' AS anon_1, '012653d6-8dad-4dc5-b213-d3b6b7f66281' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:00.718838' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '012653d6-8dad-4dc5-b213-d3b6b7f66281' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:01' WHERE question_items.id = '012653d6-8dad-4dc5-b213-d3b6b7f66281' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:01' WHERE question_items.id = '0158682d-0314-4fa1-8d24-6a54f72faa76' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'c8c57edc-89cd-4cd4-878b-b6bf5ac3ff1a' AS anon_1, '016ac11e-96b8-46a3-960d-1711b04a453a' AS anon_2, '5c9b4112-90ed-5e5c-9b8b-4e4a209af670' AS anon_3, '2026-11-22 15:17:00.749272' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '016ac11e-96b8-46a3-960d-1711b04a453a' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["AI"]', position_codes_json='["AI_ALGORITHM"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:01' WHERE question_items.id = '016ac11e-96b8-46a3-960d-1711b04a453a' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["AI"]', position_codes_json='["AI_APPLICATION"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:01' WHERE question_items.id = '01a7c81b-2dd5-471f-8d8e-c4ff99987630' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='[]', position_codes_json='[]', status='RESTRICTED', review_status='REJECTED', updated_at='2026-11-22 15:17:01' WHERE question_items.id = '01b1354f-04c3-41ca-a6e9-1343a83927ca' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:01' WHERE question_items.id = '01dd91fa-47e8-48ae-a1d2-66aa1606fc36' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '7a032f60-8d4f-4b51-bb66-093c12fae596' AS anon_1, '0271c2f4-7ea0-4829-97c3-1f4cbb15d50c' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:00.793762' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '0271c2f4-7ea0-4829-97c3-1f4cbb15d50c' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:01' WHERE question_items.id = '0271c2f4-7ea0-4829-97c3-1f4cbb15d50c' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["AI"]', position_codes_json='["AI_ALGORITHM", "AI_APPLICATION"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:01' WHERE question_items.id = '028ff589-5c60-4816-a019-a3c2d431487f' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'eb29d2a5-f536-4a8f-ba09-c68e904d3eb7' AS anon_1, '02d84f60-f1d5-4c40-ab60-b1004a3fbc3f' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:00.820532' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '02d84f60-f1d5-4c40-ab60-b1004a3fbc3f' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:01' WHERE question_items.id = '02d84f60-f1d5-4c40-ab60-b1004a3fbc3f' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["AI"]', position_codes_json='["AI_APPLICATION"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:01' WHERE question_items.id = '037f18be-2d30-451d-b18e-75e215a5bcae' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='[]', position_codes_json='[]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:01' WHERE question_items.id = '03a890b6-652a-462c-9810-2dddbf8fbe09' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'ef6cc0a3-f672-4cab-9afb-38be7f44ab9e' AS anon_1, '03f61d43-76de-4124-bb57-0e01301a6b73' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:00.858071' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '03f61d43-76de-4124-bb57-0e01301a6b73' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:01' WHERE question_items.id = '03f61d43-76de-4124-bb57-0e01301a6b73' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='[]', position_codes_json='[]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:01' WHERE question_items.id = '04aad943-e99c-4ad3-a558-427b2c1e42b3' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '983767a8-51d9-4f4c-8ec1-37059ad936b2' AS anon_1, '05b68232-337b-4ea5-abcc-2ce4aa3b379b' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:00.888849' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '05b68232-337b-4ea5-abcc-2ce4aa3b379b' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:01' WHERE question_items.id = '05b68232-337b-4ea5-abcc-2ce4aa3b379b' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["AI", "BACKEND", "CPP", "FRONTEND"]', position_codes_json='["AI_ALGORITHM", "BACKEND_GENERAL", "CPP_ENGINEER", "FRONTEND", "GO_BACKEND", "JAVA_BACKEND", "PYTHON_BACKEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:01' WHERE question_items.id = '0617fcbd-f17d-4a2d-bab3-3d83b24f367f' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["AI"]', position_codes_json='["AI_APPLICATION"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:01' WHERE question_items.id = '0619e05a-aed5-4e67-ba2a-0e620d5399c9' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='[]', position_codes_json='[]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:01' WHERE question_items.id = '0726be31-f371-4a33-b107-2761d011dbed' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["AI"]', position_codes_json='["AI_ALGORITHM", "AI_APPLICATION"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:01' WHERE question_items.id = '07453b2f-6cbe-42fc-9928-58817818fd43' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '2229cc54-7017-4a56-a178-d3b17d60c83f' AS anon_1, '0772e15b-3fd9-47e6-bb39-17675f5ff4ea' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:00.951791' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '0772e15b-3fd9-47e6-bb39-17675f5ff4ea' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:01' WHERE question_items.id = '0772e15b-3fd9-47e6-bb39-17675f5ff4ea' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["BACKEND", "FRONTEND"]', position_codes_json='["BACKEND_GENERAL", "FRONTEND", "GO_BACKEND", "JAVA_BACKEND", "PYTHON_BACKEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:01' WHERE question_items.id = '09195b25-29ae-4732-9805-7e73503a9476' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'b1f3217a-1a45-4762-ba3d-0910dd9df3b4' AS anon_1, '09470108-2b61-4218-b38f-9f0271d3e0a9' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:00.976464' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '09470108-2b61-4218-b38f-9f0271d3e0a9' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:01' WHERE question_items.id = '09470108-2b61-4218-b38f-9f0271d3e0a9' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='[]', position_codes_json='[]', status='RESTRICTED', review_status='REJECTED', updated_at='2026-11-22 15:17:01' WHERE question_items.id = '096736e0-a8c0-4797-9c7c-54b0af99a7ea' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='[]', position_codes_json='[]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:01' WHERE question_items.id = '09c23021-5136-4bd7-8fdd-998a629f08ab' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'd22c1119-ccc8-4b47-9413-860eccc201ce' AS anon_1, '0a26f91a-50fd-4d60-a082-488c90e82f45' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:01.013072' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '0a26f91a-50fd-4d60-a082-488c90e82f45' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:01' WHERE question_items.id = '0a26f91a-50fd-4d60-a082-488c90e82f45' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '8a51f5c3-a9b2-4fdb-9fa4-481571fe5ba0' AS anon_1, '0a363b4b-dcd9-46bf-bc8d-d4f34bf3b2fd' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:01.028810' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '0a363b4b-dcd9-46bf-bc8d-d4f34bf3b2fd' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:01' WHERE question_items.id = '0a363b4b-dcd9-46bf-bc8d-d4f34bf3b2fd' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='[]', position_codes_json='[]', status='RESTRICTED', review_status='REJECTED', updated_at='2026-11-22 15:17:01' WHERE question_items.id = '0a5fdc62-20ca-41f5-9276-c3515e82d3be' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'bad79ac7-3944-4f94-8772-ef07e3b0cae4' AS anon_1, '0adbbd13-f814-4c15-bed5-067ba0151971' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:01.054175' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '0adbbd13-f814-4c15-bed5-067ba0151971' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:01' WHERE question_items.id = '0adbbd13-f814-4c15-bed5-067ba0151971' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:01' WHERE question_items.id = '0b6eaea3-1451-48c9-b3d2-b4f5726d7516' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["BACKEND"]', position_codes_json='["JAVA_BACKEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:01' WHERE question_items.id = '0b9d74a5-f7f6-4b42-98c1-ef2f4f4aa2fa' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'cde6b3de-2428-4108-8eea-ccaae2af2efb' AS anon_1, '0be1ce15-e378-4e7c-baf4-e0a400747b04' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:01.088283' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '0be1ce15-e378-4e7c-baf4-e0a400747b04' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:01' WHERE question_items.id = '0be1ce15-e378-4e7c-baf4-e0a400747b04' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["AI"]', position_codes_json='["AI_ALGORITHM"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:01' WHERE question_items.id = '0c3f8407-c7fb-474c-987c-195f3ffa9029' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'fae83825-a500-4a6c-b33d-dfb4dff88265' AS anon_1, '0ce1852b-0622-49c2-9b09-6c4b43eced6a' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:01.114347' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '0ce1852b-0622-49c2-9b09-6c4b43eced6a' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:01' WHERE question_items.id = '0ce1852b-0622-49c2-9b09-6c4b43eced6a' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '4fc8fc1e-16c1-4acf-9a4b-48402357fe91' AS anon_1, '0d044c18-e545-46ac-aeae-5fafaa4a10f5' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:01.130417' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '0d044c18-e545-46ac-aeae-5fafaa4a10f5' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:01' WHERE question_items.id = '0d044c18-e545-46ac-aeae-5fafaa4a10f5' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '27c4f1ab-4aae-4237-9eec-2a0cb439893f' AS anon_1, '0d6c7bbd-7d96-4a90-85dd-1c401685f17f' AS anon_2, 'cbe28a09-6d23-5d8a-934e-389d00e0a2fe' AS anon_3, '2026-11-22 15:17:01.150296' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '0d6c7bbd-7d96-4a90-85dd-1c401685f17f' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["TEST"]', position_codes_json='["TEST_ENGINEER"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:01' WHERE question_items.id = '0d6c7bbd-7d96-4a90-85dd-1c401685f17f' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'ac9f17d9-45be-4466-8638-d3b4443f4bb0' AS anon_1, '0dcbaef4-2df3-4059-ad41-0b1699dc6ed1' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:01.167403' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '0dcbaef4-2df3-4059-ad41-0b1699dc6ed1' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:01' WHERE question_items.id = '0dcbaef4-2df3-4059-ad41-0b1699dc6ed1' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'd8a0a557-8b49-4755-81f1-6d85536d50fd' AS anon_1, '0e425fa1-6457-4af3-9e65-05170daf2939' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:01.184216' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '0e425fa1-6457-4af3-9e65-05170daf2939' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:01' WHERE question_items.id = '0e425fa1-6457-4af3-9e65-05170daf2939' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '6b8b4f80-730f-4030-9c98-3e13898f44e4' AS anon_1, '0ec8f5ad-ec13-4a7f-b619-7241ced8a2bd' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:01.200737' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '0ec8f5ad-ec13-4a7f-b619-7241ced8a2bd' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:01' WHERE question_items.id = '0ec8f5ad-ec13-4a7f-b619-7241ced8a2bd' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:01' WHERE question_items.id = '0ef4eb81-608b-439d-b811-a8b6ffe84b7a' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '00027da7-fcc5-4993-92a1-631c746913d3' AS anon_1, '1037dc7a-9525-4e00-b3ba-115469651cc0' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:01.224492' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '1037dc7a-9525-4e00-b3ba-115469651cc0' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:01' WHERE question_items.id = '1037dc7a-9525-4e00-b3ba-115469651cc0' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'efc48bb1-1d2d-457d-97e4-9813953cde14' AS anon_1, '10754236-be4a-48ee-8dbf-d79765eaec79' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:01.241606' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '10754236-be4a-48ee-8dbf-d79765eaec79' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:01' WHERE question_items.id = '10754236-be4a-48ee-8dbf-d79765eaec79' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:01' WHERE question_items.id = '109b2c92-6774-4c05-936d-1dcddd3f49c6' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '76a25bbd-1e3d-4cc8-97b2-4471515e75fd' AS anon_1, '113353ee-2273-4e10-855e-4f7d46e5a9d0' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:01.267739' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '113353ee-2273-4e10-855e-4f7d46e5a9d0' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:01' WHERE question_items.id = '113353ee-2273-4e10-855e-4f7d46e5a9d0' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["AI"]', position_codes_json='["AI_ALGORITHM", "AI_APPLICATION"]', status='RESTRICTED', review_status='REJECTED', updated_at='2026-11-22 15:17:01' WHERE question_items.id = '124730dd-a6d1-414c-a5e9-6d55d7c7ce68' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='[]', position_codes_json='[]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:01' WHERE question_items.id = '124ad2f6-3e34-4bd9-a5d8-a2a5838084e3' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='[]', position_codes_json='[]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:01' WHERE question_items.id = '1284b872-c7a4-4723-8a3d-a3290adac77f' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '95209658-b9eb-4cb6-98fe-c54cb91aceb3' AS anon_1, '128fe9e9-9b73-4256-b8dc-f83bc79ab275' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:01.321181' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '128fe9e9-9b73-4256-b8dc-f83bc79ab275' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:01' WHERE question_items.id = '128fe9e9-9b73-4256-b8dc-f83bc79ab275' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='[]', position_codes_json='[]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:01' WHERE question_items.id = '13caa476-9e77-4710-9631-d1ade8f942aa' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'b248ac22-acbb-41c8-9199-7fec989af732' AS anon_1, '13d0301d-9078-4421-87c9-dfb8bce36019' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:01.350871' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '13d0301d-9078-4421-87c9-dfb8bce36019' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:01' WHERE question_items.id = '13d0301d-9078-4421-87c9-dfb8bce36019' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["BACKEND"]', position_codes_json='["BACKEND_GENERAL", "GO_BACKEND", "JAVA_BACKEND", "PYTHON_BACKEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:01' WHERE question_items.id = '1420c049-c6c3-44ac-b3ef-2c5229c087cd' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '06f584eb-c597-4b89-aac2-8184c75b3db3' AS anon_1, '1522e4e7-c7d4-4f2c-b3be-7849ba35047f' AS anon_2, '0e88af15-4e59-5aaa-84ef-558cf4d72734' AS anon_3, '2026-11-22 15:17:01.379596' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '1522e4e7-c7d4-4f2c-b3be-7849ba35047f' AND question_items.review_status = 'PENDING');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '1ed785dc-864c-4fa7-b66a-166d09290026' AS anon_1, '1522e4e7-c7d4-4f2c-b3be-7849ba35047f' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:01.381692' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '1522e4e7-c7d4-4f2c-b3be-7849ba35047f' AND question_items.review_status = 'PENDING');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'bfb55887-4c16-4e9b-bb14-01a04eca9d94' AS anon_1, '1522e4e7-c7d4-4f2c-b3be-7849ba35047f' AS anon_2, '7dec245e-91d0-5f74-8a12-db0379bda1d6' AS anon_3, '2026-11-22 15:17:01.383666' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '1522e4e7-c7d4-4f2c-b3be-7849ba35047f' AND question_items.review_status = 'PENDING');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '0f103037-cb4b-4785-9280-e429d2151ce5' AS anon_1, '1522e4e7-c7d4-4f2c-b3be-7849ba35047f' AS anon_2, '8dde78bf-424f-5074-9db7-cec505a44c4e' AS anon_3, '2026-11-22 15:17:01.385694' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '1522e4e7-c7d4-4f2c-b3be-7849ba35047f' AND question_items.review_status = 'PENDING');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'c22c83c2-88fb-4035-a931-67873235075d' AS anon_1, '1522e4e7-c7d4-4f2c-b3be-7849ba35047f' AS anon_2, 'b970aef4-1e72-5951-a001-b3d3c5f2be82' AS anon_3, '2026-11-22 15:17:01.388593' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '1522e4e7-c7d4-4f2c-b3be-7849ba35047f' AND question_items.review_status = 'PENDING');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'fe4a0eac-f734-4b1c-ac87-afbdf8121aff' AS anon_1, '1522e4e7-c7d4-4f2c-b3be-7849ba35047f' AS anon_2, 'df38f9b4-503f-5f1b-a715-8f5755730b3f' AS anon_3, '2026-11-22 15:17:01.390950' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '1522e4e7-c7d4-4f2c-b3be-7849ba35047f' AND question_items.review_status = 'PENDING');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '128fdaf1-8a5b-4420-8cc9-c9d3073ff6e1' AS anon_1, '1522e4e7-c7d4-4f2c-b3be-7849ba35047f' AS anon_2, 'f3fa9bba-ecc7-507a-81d5-540919153af6' AS anon_3, '2026-11-22 15:17:01.393031' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '1522e4e7-c7d4-4f2c-b3be-7849ba35047f' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["BACKEND", "CPP", "FRONTEND", "SRE"]', position_codes_json='["BACKEND_GENERAL", "CPP_ENGINEER", "FRONTEND", "GO_BACKEND", "JAVA_BACKEND", "PYTHON_BACKEND", "SRE"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:01' WHERE question_items.id = '1522e4e7-c7d4-4f2c-b3be-7849ba35047f' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["AI"]', position_codes_json='["AI_ALGORITHM", "AI_APPLICATION"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:01' WHERE question_items.id = '15c160a0-1be3-46cf-acf5-42c8234657e3' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='[]', position_codes_json='[]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:01' WHERE question_items.id = '15f2d1c2-e895-4420-8601-cef041fed7b5' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='[]', position_codes_json='[]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:01' WHERE question_items.id = '16ad8abf-4ef4-4cbf-b0b5-88779f14e8e8' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '71e5fbc6-cee5-4cec-8867-28b88a1e8339' AS anon_1, '16ea440f-4999-45e3-9564-59b543f8112d' AS anon_2, 'cbe28a09-6d23-5d8a-934e-389d00e0a2fe' AS anon_3, '2026-11-22 15:17:01.454283' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '16ea440f-4999-45e3-9564-59b543f8112d' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["TEST"]', position_codes_json='["TEST_ENGINEER"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:01' WHERE question_items.id = '16ea440f-4999-45e3-9564-59b543f8112d' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='[]', position_codes_json='[]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:01' WHERE question_items.id = '173e2935-702c-434c-b744-c682f1ec2de4' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='[]', position_codes_json='[]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:01' WHERE question_items.id = '18d621eb-c1ce-4eb4-be6a-50e1f9f6f589' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '7c400381-86e3-4746-8ef5-c44a7e975a70' AS anon_1, '19bd9692-b6ec-4154-8a6e-a56b4b8bc7d8' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:01.496390' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '19bd9692-b6ec-4154-8a6e-a56b4b8bc7d8' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:02' WHERE question_items.id = '19bd9692-b6ec-4154-8a6e-a56b4b8bc7d8' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='[]', position_codes_json='[]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:02' WHERE question_items.id = '19c562a5-b270-4e80-8e2f-285484957c77' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '616c9738-9d8e-4d34-b375-e637c4aae816' AS anon_1, '1a95a2a7-b630-4b68-8424-98e7f538ea55' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:01.525046' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '1a95a2a7-b630-4b68-8424-98e7f538ea55' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:02' WHERE question_items.id = '1a95a2a7-b630-4b68-8424-98e7f538ea55' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '04d24be5-aa0f-432d-8d8c-da091bf805bc' AS anon_1, '1b33226a-dc51-4c72-be57-8a377677bb17' AS anon_2, '8dde78bf-424f-5074-9db7-cec505a44c4e' AS anon_3, '2026-11-22 15:17:01.543063' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '1b33226a-dc51-4c72-be57-8a377677bb17' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["BACKEND"]', position_codes_json='["JAVA_BACKEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:02' WHERE question_items.id = '1b33226a-dc51-4c72-be57-8a377677bb17' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'c69056f2-6c2e-4cc3-a6b7-bf36667cf005' AS anon_1, '1be290f9-80fc-4b4f-8a40-aa5e870db4be' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:01.558701' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '1be290f9-80fc-4b4f-8a40-aa5e870db4be' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:02' WHERE question_items.id = '1be290f9-80fc-4b4f-8a40-aa5e870db4be' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:02' WHERE question_items.id = '1c88ac5e-a850-4b7f-99d9-17e8b1ace32a' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["AI"]', position_codes_json='["AI_ALGORITHM", "AI_APPLICATION"]', status='RESTRICTED', review_status='REJECTED', updated_at='2026-11-22 15:17:02' WHERE question_items.id = '1cc07fbb-30ca-4979-87ac-c344760b6de1' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'a16946e3-6df1-41e7-b258-921541d56bc2' AS anon_1, '1cddf7ef-54e6-4b23-bfe4-b580fbaf153f' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:01.591288' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '1cddf7ef-54e6-4b23-bfe4-b580fbaf153f' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:02' WHERE question_items.id = '1cddf7ef-54e6-4b23-bfe4-b580fbaf153f' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["BACKEND", "FRONTEND"]', position_codes_json='["BACKEND_GENERAL", "FRONTEND", "GO_BACKEND", "JAVA_BACKEND", "PYTHON_BACKEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:02' WHERE question_items.id = '1d0eea6f-4de6-4231-93e0-6e9d49f8c79e' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["BACKEND"]', position_codes_json='["JAVA_BACKEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:02' WHERE question_items.id = '1d53bd45-347b-4cee-be71-ed9d46cec09b' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '3a88f595-cd8a-451a-8b94-525a84c1ae83' AS anon_1, '1d5d69b8-a492-4ca4-b25d-460f39157ac4' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:01.627332' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '1d5d69b8-a492-4ca4-b25d-460f39157ac4' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:02' WHERE question_items.id = '1d5d69b8-a492-4ca4-b25d-460f39157ac4' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:02' WHERE question_items.id = '1da609ab-ee6b-47b6-8d55-44abc410bd68' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:02' WHERE question_items.id = '1e3217a1-1232-46ed-89b7-b0485fb358dc' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:02' WHERE question_items.id = '1f5c35ca-2299-42a3-b667-4f2c0fca8432' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:02' WHERE question_items.id = '1fa95a01-4d9e-4281-b745-28959fd528e9' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '4975afac-15ca-4b2f-b9ff-c4d74d575a2f' AS anon_1, '1fd45c70-cb01-4fba-8616-ef6625e1b062' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:01.678606' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '1fd45c70-cb01-4fba-8616-ef6625e1b062' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:02' WHERE question_items.id = '1fd45c70-cb01-4fba-8616-ef6625e1b062' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='[]', position_codes_json='[]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:02' WHERE question_items.id = '2001f677-78b7-407d-99d3-7cb4ff3ae190' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '8399c027-f5e9-4221-ac59-14f7b03497b8' AS anon_1, '2025ef49-ae03-4105-aacd-962428e85eb8' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:01.709106' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '2025ef49-ae03-4105-aacd-962428e85eb8' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:02' WHERE question_items.id = '2025ef49-ae03-4105-aacd-962428e85eb8' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'bcf8d633-68f0-45c2-867c-33078f0e881a' AS anon_1, '2047bcb8-25d1-4506-99b6-6bedf74169d4' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:01.726623' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '2047bcb8-25d1-4506-99b6-6bedf74169d4' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:02' WHERE question_items.id = '2047bcb8-25d1-4506-99b6-6bedf74169d4' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'ae143ac0-4d4c-4890-88aa-5d0fc1124852' AS anon_1, '20dafa73-fbab-444a-affe-96f07292a3ff' AS anon_2, '8dde78bf-424f-5074-9db7-cec505a44c4e' AS anon_3, '2026-11-22 15:17:01.746592' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '20dafa73-fbab-444a-affe-96f07292a3ff' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["BACKEND"]', position_codes_json='["JAVA_BACKEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:02' WHERE question_items.id = '20dafa73-fbab-444a-affe-96f07292a3ff' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["AI"]', position_codes_json='["AI_ALGORITHM", "AI_APPLICATION"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:02' WHERE question_items.id = '20ea7899-76af-4147-a6bf-b49a64bc281f' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'ba974af5-9887-4cee-897b-9c26507587b1' AS anon_1, '217e7048-e00d-43f4-8979-a966635d260e' AS anon_2, '8dde78bf-424f-5074-9db7-cec505a44c4e' AS anon_3, '2026-11-22 15:17:01.776271' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '217e7048-e00d-43f4-8979-a966635d260e' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["BACKEND"]', position_codes_json='["JAVA_BACKEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:02' WHERE question_items.id = '217e7048-e00d-43f4-8979-a966635d260e' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='[]', position_codes_json='[]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:02' WHERE question_items.id = '21bb9be6-524c-44cd-bdcd-9c7a7d5daffe' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'a643fd86-8fcd-4af9-964c-4b144bc8ddca' AS anon_1, '22d8f474-fd0a-4c69-9df6-e4da79c2c75a' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:01.805446' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '22d8f474-fd0a-4c69-9df6-e4da79c2c75a' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:02' WHERE question_items.id = '22d8f474-fd0a-4c69-9df6-e4da79c2c75a' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='[]', position_codes_json='[]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:02' WHERE question_items.id = '22fe0723-fe2b-4970-9279-6e9ed990bb09' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'a2dd4d01-5a02-4324-99cd-4049ccbcc5ed' AS anon_1, '234f541e-0d53-479f-aac3-1511bf2f1ab5' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:01.834847' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '234f541e-0d53-479f-aac3-1511bf2f1ab5' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:02' WHERE question_items.id = '234f541e-0d53-479f-aac3-1511bf2f1ab5' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["GENERAL"]', position_codes_json='["GENERAL"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:02' WHERE question_items.id = '2356ea7e-b2cf-45ef-968a-c07413f8232c' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '8b01a460-c7ac-43c7-9174-111dfbc5682c' AS anon_1, '235deb96-e24f-46f4-801d-12efca1bf3d0' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:01.859416' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '235deb96-e24f-46f4-801d-12efca1bf3d0' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:02' WHERE question_items.id = '235deb96-e24f-46f4-801d-12efca1bf3d0' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '340bcb84-5845-4ad1-b0ad-b91dbe97dda8' AS anon_1, '23c29243-1693-465c-a283-d6bd0280c2ca' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:01.875648' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '23c29243-1693-465c-a283-d6bd0280c2ca' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:02' WHERE question_items.id = '23c29243-1693-465c-a283-d6bd0280c2ca' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '0c3163e6-91ad-4372-b656-37d36194bb25' AS anon_1, '2415f727-f77e-4f58-963d-5797a3d403b9' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:01.893028' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '2415f727-f77e-4f58-963d-5797a3d403b9' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:02' WHERE question_items.id = '2415f727-f77e-4f58-963d-5797a3d403b9' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '50cd917a-aaec-4190-b79a-1ad070453dc0' AS anon_1, '24ad1170-9bb2-40e0-a166-21011e0196c9' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:01.909042' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '24ad1170-9bb2-40e0-a166-21011e0196c9' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:02' WHERE question_items.id = '24ad1170-9bb2-40e0-a166-21011e0196c9' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["AI", "BACKEND", "CPP", "FRONTEND"]', position_codes_json='["AI_ALGORITHM", "BACKEND_GENERAL", "CPP_ENGINEER", "FRONTEND", "GO_BACKEND", "JAVA_BACKEND", "PYTHON_BACKEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:02' WHERE question_items.id = '24adc20a-12a7-47fe-bc2a-293d86cc820b' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '0f9edab1-a2a6-4617-9a51-d3e8d34e3338' AS anon_1, '256bfcbb-442b-4408-a25a-f23c482e4677' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:01.935695' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '256bfcbb-442b-4408-a25a-f23c482e4677' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:02' WHERE question_items.id = '256bfcbb-442b-4408-a25a-f23c482e4677' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["AI", "BACKEND", "CPP", "FRONTEND"]', position_codes_json='["AI_ALGORITHM", "BACKEND_GENERAL", "CPP_ENGINEER", "FRONTEND", "GO_BACKEND", "JAVA_BACKEND", "PYTHON_BACKEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:02' WHERE question_items.id = '2578c06b-cce9-4f22-9e94-b8826ec31481' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:02' WHERE question_items.id = '261960b0-676a-4b80-8026-4e506b5d5400' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["GENERAL"]', position_codes_json='["GENERAL"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:02' WHERE question_items.id = '26f83bc0-61bf-472a-9690-aa047408faf6' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '5b9bc78c-851f-4b3e-a3b7-1bb390bb47a8' AS anon_1, '2758a54d-dd73-40ae-87a6-8f9ef798e102' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:01.978228' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '2758a54d-dd73-40ae-87a6-8f9ef798e102' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:02' WHERE question_items.id = '2758a54d-dd73-40ae-87a6-8f9ef798e102' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '65cabfce-590f-418a-a44b-b17b97766c30' AS anon_1, '2765e0e1-12be-4ae7-8736-93b5e08456ea' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:01.994678' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '2765e0e1-12be-4ae7-8736-93b5e08456ea' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:02' WHERE question_items.id = '2765e0e1-12be-4ae7-8736-93b5e08456ea' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'bc38f1ec-a949-41a7-aa80-0c4733d16ae7' AS anon_1, '2785783b-508d-45e1-b77c-ba3da390266e' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:02.010829' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '2785783b-508d-45e1-b77c-ba3da390266e' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:02' WHERE question_items.id = '2785783b-508d-45e1-b77c-ba3da390266e' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:02' WHERE question_items.id = '2a2cd186-1e58-42c0-ae40-e6a7708b0a78' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '5275cfb0-ac57-4a7e-8dc4-d6773c4649f6' AS anon_1, '2a52ab91-7dca-46d9-b2e8-38c0adbdfadd' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:02.035468' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '2a52ab91-7dca-46d9-b2e8-38c0adbdfadd' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:02' WHERE question_items.id = '2a52ab91-7dca-46d9-b2e8-38c0adbdfadd' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["GENERAL"]', position_codes_json='["GENERAL"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:02' WHERE question_items.id = '2b5d0f04-ff0b-44e2-a8d9-1dbff9a9ca9b' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='[]', position_codes_json='[]', status='RESTRICTED', review_status='REJECTED', updated_at='2026-11-22 15:17:02' WHERE question_items.id = '2b98f486-8bcd-4cb5-bd30-b536c6cf05d1' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '3e85901a-3f06-4dc5-85a0-08cdca4455b4' AS anon_1, '2ccc18c8-2d7d-4f1c-a14f-9a88e35270d6' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:02.071088' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '2ccc18c8-2d7d-4f1c-a14f-9a88e35270d6' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:02' WHERE question_items.id = '2ccc18c8-2d7d-4f1c-a14f-9a88e35270d6' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'd66c1f9a-94fe-4094-879e-3b960e882b11' AS anon_1, '2d4e745f-85cf-48e1-9b5f-a701c2ee6ce7' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:02.087903' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '2d4e745f-85cf-48e1-9b5f-a701c2ee6ce7' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:02' WHERE question_items.id = '2d4e745f-85cf-48e1-9b5f-a701c2ee6ce7' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '165a7c44-e92a-406b-bebf-8d1b2ef708ca' AS anon_1, '2d640df7-59c0-444e-9251-cb72280113a9' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:02.118106' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '2d640df7-59c0-444e-9251-cb72280113a9' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:02' WHERE question_items.id = '2d640df7-59c0-444e-9251-cb72280113a9' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:02' WHERE question_items.id = '2d8db2c5-e0a6-4faf-b7cf-e2911a79e7ec' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '7a00b52f-565f-478b-b57a-77ca7e082f55' AS anon_1, '2def05c1-ee78-4c29-a71c-72cbcfc2dec5' AS anon_2, '8dde78bf-424f-5074-9db7-cec505a44c4e' AS anon_3, '2026-11-22 15:17:02.143515' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '2def05c1-ee78-4c29-a71c-72cbcfc2dec5' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["BACKEND"]', position_codes_json='["JAVA_BACKEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:02' WHERE question_items.id = '2def05c1-ee78-4c29-a71c-72cbcfc2dec5' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["AI"]', position_codes_json='["AI_ALGORITHM", "AI_APPLICATION"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:02' WHERE question_items.id = '2e0a6e8d-6889-4e4b-a286-1a371a48cd3f' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:02' WHERE question_items.id = '2e412b0c-abc0-4ac5-9a90-118a4f738dbd' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["AI"]', position_codes_json='["AI_ALGORITHM", "AI_APPLICATION"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:02' WHERE question_items.id = '2ec37b3d-3636-4c2b-bfec-540d88f6cb59' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '57cbd0ff-2258-4f0f-bf51-16679610bea4' AS anon_1, '2f46c3d2-b612-4ba5-9a72-78ba5d2b4b43' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:02.182717' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '2f46c3d2-b612-4ba5-9a72-78ba5d2b4b43' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:02' WHERE question_items.id = '2f46c3d2-b612-4ba5-9a72-78ba5d2b4b43' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='[]', position_codes_json='[]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:02' WHERE question_items.id = '2f609071-0794-452f-a774-096015d1dc0f' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'a87fe660-970c-4b87-b000-bf878ca59deb' AS anon_1, '2fb7a8d4-7300-4072-a813-dd1e82daa65f' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:02.207868' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '2fb7a8d4-7300-4072-a813-dd1e82daa65f' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:02' WHERE question_items.id = '2fb7a8d4-7300-4072-a813-dd1e82daa65f' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='[]', position_codes_json='[]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:02' WHERE question_items.id = '3010d144-93ac-4eee-a139-d4a3beedcfeb' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='[]', position_codes_json='[]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:02' WHERE question_items.id = '301716cd-b181-4a3c-aa4a-93a10de8a1bd' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '930c16d1-2fdf-4f93-814b-39f981b0ad87' AS anon_1, '302e1e6b-906f-456b-b318-d89fc2f8d87a' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:02.245108' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '302e1e6b-906f-456b-b318-d89fc2f8d87a' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:02' WHERE question_items.id = '302e1e6b-906f-456b-b318-d89fc2f8d87a' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["AI"]', position_codes_json='["AI_ALGORITHM", "AI_APPLICATION"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:02' WHERE question_items.id = '3043c1a0-86e7-43b2-bf9b-5482a400609e' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '24316eb0-73c6-423f-ac9c-0232e9881011' AS anon_1, '306d0147-8561-4aab-a853-916822d12277' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:02.269694' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '306d0147-8561-4aab-a853-916822d12277' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:02' WHERE question_items.id = '306d0147-8561-4aab-a853-916822d12277' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='[]', position_codes_json='[]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:02' WHERE question_items.id = '3096c2a2-1c52-42f3-bdc8-6d1448af9bd8' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '6c50c497-eea9-4e93-b4bb-1562bcde8c9e' AS anon_1, '30bf9804-e8c6-4916-83e3-eda78fb7591f' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:02.299023' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '30bf9804-e8c6-4916-83e3-eda78fb7591f' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:02' WHERE question_items.id = '30bf9804-e8c6-4916-83e3-eda78fb7591f' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '968419c6-d701-4e58-93e7-5e774cf40646' AS anon_1, '30c20577-aa62-4fed-b5fe-bfadcfea29d3' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:02.315467' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '30c20577-aa62-4fed-b5fe-bfadcfea29d3' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:02' WHERE question_items.id = '30c20577-aa62-4fed-b5fe-bfadcfea29d3' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '19506551-8cd7-41e2-a205-669323bd4a29' AS anon_1, '30f1fcb8-ea90-43fb-beb6-a7ceaebb0580' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:02.331330' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '30f1fcb8-ea90-43fb-beb6-a7ceaebb0580' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:02' WHERE question_items.id = '30f1fcb8-ea90-43fb-beb6-a7ceaebb0580' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'c4c1a964-1526-443b-aa43-47f73e717551' AS anon_1, '32584fbd-5683-4e72-8afb-ecaab9790f2d' AS anon_2, '0e88af15-4e59-5aaa-84ef-558cf4d72734' AS anon_3, '2026-11-22 15:17:02.348731' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '32584fbd-5683-4e72-8afb-ecaab9790f2d' AND question_items.review_status = 'PENDING');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'ac99058a-704f-4995-a13b-0a23e6bfd4b8' AS anon_1, '32584fbd-5683-4e72-8afb-ecaab9790f2d' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:02.351119' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '32584fbd-5683-4e72-8afb-ecaab9790f2d' AND question_items.review_status = 'PENDING');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '8e24ccd2-660e-4d08-b1c7-e3b4ee192a0c' AS anon_1, '32584fbd-5683-4e72-8afb-ecaab9790f2d' AS anon_2, '7dec245e-91d0-5f74-8a12-db0379bda1d6' AS anon_3, '2026-11-22 15:17:02.353345' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '32584fbd-5683-4e72-8afb-ecaab9790f2d' AND question_items.review_status = 'PENDING');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '4f572875-081e-4bb1-b85c-b83c9f32a386' AS anon_1, '32584fbd-5683-4e72-8afb-ecaab9790f2d' AS anon_2, '8dde78bf-424f-5074-9db7-cec505a44c4e' AS anon_3, '2026-11-22 15:17:02.355684' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '32584fbd-5683-4e72-8afb-ecaab9790f2d' AND question_items.review_status = 'PENDING');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '8c16ea09-1978-4efb-987a-d65cba4d3418' AS anon_1, '32584fbd-5683-4e72-8afb-ecaab9790f2d' AS anon_2, 'b970aef4-1e72-5951-a001-b3d3c5f2be82' AS anon_3, '2026-11-22 15:17:02.360841' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '32584fbd-5683-4e72-8afb-ecaab9790f2d' AND question_items.review_status = 'PENDING');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '50e8435b-6214-4ba2-93f6-1d38d897acbe' AS anon_1, '32584fbd-5683-4e72-8afb-ecaab9790f2d' AS anon_2, 'df38f9b4-503f-5f1b-a715-8f5755730b3f' AS anon_3, '2026-11-22 15:17:02.363074' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '32584fbd-5683-4e72-8afb-ecaab9790f2d' AND question_items.review_status = 'PENDING');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '089aa7c4-27fa-47d7-b83b-a146b8f680da' AS anon_1, '32584fbd-5683-4e72-8afb-ecaab9790f2d' AS anon_2, 'f3fa9bba-ecc7-507a-81d5-540919153af6' AS anon_3, '2026-11-22 15:17:02.365195' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '32584fbd-5683-4e72-8afb-ecaab9790f2d' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["BACKEND", "CPP", "FRONTEND", "SRE"]', position_codes_json='["BACKEND_GENERAL", "CPP_ENGINEER", "FRONTEND", "GO_BACKEND", "JAVA_BACKEND", "PYTHON_BACKEND", "SRE"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:02' WHERE question_items.id = '32584fbd-5683-4e72-8afb-ecaab9790f2d' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '1bc28903-22e7-422a-837d-22b6efa27f51' AS anon_1, '32648b48-f782-4924-b1b2-98bf3f825392' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:02.392676' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '32648b48-f782-4924-b1b2-98bf3f825392' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:02' WHERE question_items.id = '32648b48-f782-4924-b1b2-98bf3f825392' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["AI"]', position_codes_json='["AI_ALGORITHM", "AI_APPLICATION"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:02' WHERE question_items.id = '32ea3dd8-c381-4163-aea8-ace7f6454364' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '420f63d0-dc04-40a3-b6a6-2e8a08ab34ed' AS anon_1, '3317ebea-255c-4963-b1af-13c4466ae573' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:02.414992' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '3317ebea-255c-4963-b1af-13c4466ae573' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:02' WHERE question_items.id = '3317ebea-255c-4963-b1af-13c4466ae573' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'fa1238d6-c360-4720-a04c-1f14102dace7' AS anon_1, '331d350b-6582-4e03-8cbd-c4cdc12fcb06' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:02.430483' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '331d350b-6582-4e03-8cbd-c4cdc12fcb06' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:02' WHERE question_items.id = '331d350b-6582-4e03-8cbd-c4cdc12fcb06' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:02' WHERE question_items.id = '33246eb1-76f1-4ccb-8e42-319adba721b8' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:02' WHERE question_items.id = '3369324d-127d-4fe6-8f7e-52dbd128eac4' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["AI"]', position_codes_json='["AI_ALGORITHM", "AI_APPLICATION"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:02' WHERE question_items.id = '33eb0f32-bbf2-40b6-bd13-5ab11b931ff1' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'a86d0063-4fba-4c45-8409-ca67b3db437d' AS anon_1, '34008503-89a5-4426-9558-9ce593007359' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:02.465284' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '34008503-89a5-4426-9558-9ce593007359' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:02' WHERE question_items.id = '34008503-89a5-4426-9558-9ce593007359' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '40a75414-bfb6-4287-9846-95f60bc5f832' AS anon_1, '340f2044-1e66-4dde-acf0-ed2e5641a8a6' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:02.480248' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '340f2044-1e66-4dde-acf0-ed2e5641a8a6' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:02' WHERE question_items.id = '340f2044-1e66-4dde-acf0-ed2e5641a8a6' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["AI"]', position_codes_json='["AI_APPLICATION"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:02' WHERE question_items.id = '34403f1c-f8e0-41f5-a8fc-16a14c8d7626' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='[]', position_codes_json='[]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:03' WHERE question_items.id = '34b64756-d100-451a-9e13-ee2b5c398f51' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'be304b7c-f3f5-43b5-927d-dfd6f7790c29' AS anon_1, '355ed807-8504-473d-9cca-ffdc67ab3839' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:02.511857' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '355ed807-8504-473d-9cca-ffdc67ab3839' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:03' WHERE question_items.id = '355ed807-8504-473d-9cca-ffdc67ab3839' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='[]', position_codes_json='[]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:03' WHERE question_items.id = '35e30dec-2d6e-481f-80bc-1a7aa7f34c21' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '11ba1b60-4323-429f-ac50-2aef824f21f7' AS anon_1, '364367f6-d3d4-4e55-9908-320393a848e9' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:02.537052' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '364367f6-d3d4-4e55-9908-320393a848e9' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:03' WHERE question_items.id = '364367f6-d3d4-4e55-9908-320393a848e9' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='[]', position_codes_json='[]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:03' WHERE question_items.id = '36864d7a-d295-49db-98f1-55b2b37afd18' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'bcaeb8b6-0a5a-450b-801b-b065c2daa40b' AS anon_1, '36a17622-ec5f-46ab-b2d7-8b04b78b7743' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:02.562613' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '36a17622-ec5f-46ab-b2d7-8b04b78b7743' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:03' WHERE question_items.id = '36a17622-ec5f-46ab-b2d7-8b04b78b7743' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:03' WHERE question_items.id = '36f41e84-f45c-4a30-bf44-fd71c9ba2597' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='[]', position_codes_json='[]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:03' WHERE question_items.id = '36f66bbb-c4d8-4414-b30a-57e5cf7ec059' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["CPP"]', position_codes_json='["CPP_ENGINEER"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:03' WHERE question_items.id = '373f2c33-30b5-44de-bb3f-d55c3130a237' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='[]', position_codes_json='[]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:03' WHERE question_items.id = '37e6d286-6fdf-4a4f-92f1-c1094e118c6b' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='[]', position_codes_json='[]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:03' WHERE question_items.id = '385aadb8-7e7c-4110-87ef-739d9bcb7e8b' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["BACKEND", "FRONTEND"]', position_codes_json='["BACKEND_GENERAL", "FRONTEND", "GO_BACKEND", "JAVA_BACKEND", "PYTHON_BACKEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:03' WHERE question_items.id = '392a4c88-362f-4312-9b1f-b3d404be90c9' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["CPP"]', position_codes_json='["CPP_ENGINEER"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:03' WHERE question_items.id = '39a1c3d7-2b2d-43d8-84dc-848302a2a61d' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:03' WHERE question_items.id = '39f17290-31c4-4c1c-8717-6340eb30ae60' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["AI"]', position_codes_json='["AI_ALGORITHM"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:03' WHERE question_items.id = '3a8711d1-b67c-471a-90fd-81855e054aef' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='[]', position_codes_json='[]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:03' WHERE question_items.id = '3b0a04fd-f259-4acd-938d-7f08994201fd' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["AI"]', position_codes_json='["AI_ALGORITHM", "AI_APPLICATION"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:03' WHERE question_items.id = '3b145be3-0378-473a-adba-1b61e2aa0c0d' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '280cae61-cdba-4901-8f44-8bb7f0dc103f' AS anon_1, '3b22e43e-20f0-4fa8-9314-bd4bc6e9c465' AS anon_2, '5c9b4112-90ed-5e5c-9b8b-4e4a209af670' AS anon_3, '2026-11-22 15:17:02.760440' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '3b22e43e-20f0-4fa8-9314-bd4bc6e9c465' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["AI"]', position_codes_json='["AI_ALGORITHM"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:03' WHERE question_items.id = '3b22e43e-20f0-4fa8-9314-bd4bc6e9c465' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'd628ff8a-775a-4f0c-9361-0acd976a8060' AS anon_1, '3b26c19e-28f2-49ea-b760-3d47af4db368' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:02.775003' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '3b26c19e-28f2-49ea-b760-3d47af4db368' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:03' WHERE question_items.id = '3b26c19e-28f2-49ea-b760-3d47af4db368' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'a34fca89-b4ca-4d87-a618-bfe4ad19bc0a' AS anon_1, '3b6b2d0d-7978-452a-a09a-e6c04c896e89' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:02.794713' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '3b6b2d0d-7978-452a-a09a-e6c04c896e89' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:03' WHERE question_items.id = '3b6b2d0d-7978-452a-a09a-e6c04c896e89' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='[]', position_codes_json='[]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:03' WHERE question_items.id = '3c0747bf-6d72-4cbf-9d01-52c8da799f02' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='[]', position_codes_json='[]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:03' WHERE question_items.id = '3c62400b-2441-4d80-bd9b-c463d7c4c719' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'b3d779af-2a4d-462a-a985-62db47ab128b' AS anon_1, '3c837436-6a79-4dd0-9adf-98faae43343e' AS anon_2, 'cbe28a09-6d23-5d8a-934e-389d00e0a2fe' AS anon_3, '2026-11-22 15:17:02.833023' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '3c837436-6a79-4dd0-9adf-98faae43343e' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["TEST"]', position_codes_json='["TEST_ENGINEER"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:03' WHERE question_items.id = '3c837436-6a79-4dd0-9adf-98faae43343e' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='[]', position_codes_json='[]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:03' WHERE question_items.id = '3ca2ed53-1460-4c77-b047-639169ac7413' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:03' WHERE question_items.id = '3caa5f77-12bd-4106-884b-7db3c7470d0e' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '7c2daf74-dd6b-45d1-be79-82062389d376' AS anon_1, '3d5cda15-514c-43f6-a5c8-bcced57272a5' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:02.867755' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '3d5cda15-514c-43f6-a5c8-bcced57272a5' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:03' WHERE question_items.id = '3d5cda15-514c-43f6-a5c8-bcced57272a5' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["AI"]', position_codes_json='["AI_ALGORITHM"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:03' WHERE question_items.id = '3d6eb1e5-011a-4169-94b3-59cd222c9a9e' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '2ea9b875-e9af-46c6-9b71-c30974536d70' AS anon_1, '3d94e411-fef6-4b77-9091-42b5786afb6d' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:02.893985' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '3d94e411-fef6-4b77-9091-42b5786afb6d' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:03' WHERE question_items.id = '3d94e411-fef6-4b77-9091-42b5786afb6d' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:03' WHERE question_items.id = '3dff5b0f-0110-4e40-80a2-35e9f8dd0498' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:03' WHERE question_items.id = '3dff827b-b999-4110-b31b-f398fcbdba19' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='[]', position_codes_json='[]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:03' WHERE question_items.id = '3e431c27-6cbe-4a68-a367-9e0fbbdf6bb3' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='[]', position_codes_json='[]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:03' WHERE question_items.id = '3e778cae-c0d2-4e4b-b720-048d4bb3e6de' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '2d31fadd-4e01-42a5-8769-580e25be2c77' AS anon_1, '3ef0dfe8-82eb-494b-89b1-051cfe1dc212' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:02.947173' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '3ef0dfe8-82eb-494b-89b1-051cfe1dc212' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:03' WHERE question_items.id = '3ef0dfe8-82eb-494b-89b1-051cfe1dc212' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='[]', position_codes_json='[]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:03' WHERE question_items.id = '3efd8819-a7e2-425d-9ba7-da6dce367084' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["AI"]', position_codes_json='["AI_ALGORITHM", "AI_APPLICATION"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:03' WHERE question_items.id = '3f9ded44-4591-46ba-a1d9-d83905fda2fc' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'b51eacaf-68dd-45f0-92ff-c8ec9cb78b09' AS anon_1, '3fa82373-18f3-41f3-ae53-baddfd6d94e5' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:02.982501' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '3fa82373-18f3-41f3-ae53-baddfd6d94e5' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:03' WHERE question_items.id = '3fa82373-18f3-41f3-ae53-baddfd6d94e5' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='[]', position_codes_json='[]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:03' WHERE question_items.id = '3fab9798-4d1d-4ab5-9585-e44a5df2692d' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["AI"]', position_codes_json='["AI_ALGORITHM"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:03' WHERE question_items.id = '3fe84401-7916-482d-8b90-8e33b50369e3' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'b887c965-2cee-4046-b94f-cdc51da757e6' AS anon_1, '4123c0cd-2f8a-4c69-a39f-1fd1525a2efd' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:03.022277' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '4123c0cd-2f8a-4c69-a39f-1fd1525a2efd' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:03' WHERE question_items.id = '4123c0cd-2f8a-4c69-a39f-1fd1525a2efd' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:03' WHERE question_items.id = '41a52fdc-b8cc-4bb1-a679-0cf5854c89c1' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'd0a0b143-81e3-4ef5-975a-de70e6a277b1' AS anon_1, '41d8feac-3132-44b5-852a-4a6efa1ccc08' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:03.044473' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '41d8feac-3132-44b5-852a-4a6efa1ccc08' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:03' WHERE question_items.id = '41d8feac-3132-44b5-852a-4a6efa1ccc08' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:03' WHERE question_items.id = '422e7a4c-1771-4b30-aed7-4adb97fdb268' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'f2efb431-944e-414b-8a41-990575a3d203' AS anon_1, '4246432c-ab96-4c21-a95a-8103874d807a' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:03.071313' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '4246432c-ab96-4c21-a95a-8103874d807a' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:03' WHERE question_items.id = '4246432c-ab96-4c21-a95a-8103874d807a' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='[]', position_codes_json='[]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:03' WHERE question_items.id = '446a06c6-510f-43ad-a21a-038224d14f2c' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:03' WHERE question_items.id = '44f1b1ff-689c-422c-9b6b-0ab7a6ad97a7' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '2c81ce06-438e-470d-ac61-19171e5da035' AS anon_1, '4580960d-47e2-4c61-8bbf-49d31465b9db' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:03.111169' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '4580960d-47e2-4c61-8bbf-49d31465b9db' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:03' WHERE question_items.id = '4580960d-47e2-4c61-8bbf-49d31465b9db' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '3ae1bb6f-b0d3-4d4b-a98a-a8b9b5f39382' AS anon_1, '461b6d03-6d8c-4163-83c9-1b25b560a93a' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:03.139540' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '461b6d03-6d8c-4163-83c9-1b25b560a93a' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:03' WHERE question_items.id = '461b6d03-6d8c-4163-83c9-1b25b560a93a' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["AI"]', position_codes_json='["AI_ALGORITHM", "AI_APPLICATION"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:03' WHERE question_items.id = '466fcaca-dc66-4df3-b5d0-2c668225be0b' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'd36e1a10-4908-404c-92af-17ff1fa2723e' AS anon_1, '467491c0-0ca8-4726-98bc-4ae287e9d831' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:03.161146' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '467491c0-0ca8-4726-98bc-4ae287e9d831' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:03' WHERE question_items.id = '467491c0-0ca8-4726-98bc-4ae287e9d831' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:03' WHERE question_items.id = '46d900cb-2115-4743-b875-053210412f54' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '06c3fc5d-9ac7-47d9-a45b-413d7558d508' AS anon_1, '478f0f8c-de70-4fef-bddd-83949cafb242' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:03.182910' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '478f0f8c-de70-4fef-bddd-83949cafb242' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:03' WHERE question_items.id = '478f0f8c-de70-4fef-bddd-83949cafb242' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '40a3fb1e-64d0-4869-9412-b1edcd6ac1c6' AS anon_1, '4800cac3-8590-4a6b-a414-35f162d18fce' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:03.197121' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '4800cac3-8590-4a6b-a414-35f162d18fce' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:03' WHERE question_items.id = '4800cac3-8590-4a6b-a414-35f162d18fce' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '4ebaaacf-4faf-43d3-8c26-016629fb0038' AS anon_1, '4816fd8a-f3f1-4ae5-ac67-54a463fe761d' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:03.211614' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '4816fd8a-f3f1-4ae5-ac67-54a463fe761d' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:03' WHERE question_items.id = '4816fd8a-f3f1-4ae5-ac67-54a463fe761d' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '1e5e545c-44ac-4c30-b9c7-334f530af54e' AS anon_1, '49405739-9818-4caa-8699-9c56a1d5093b' AS anon_2, 'cbe28a09-6d23-5d8a-934e-389d00e0a2fe' AS anon_3, '2026-11-22 15:17:03.226381' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '49405739-9818-4caa-8699-9c56a1d5093b' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["TEST"]', position_codes_json='["TEST_ENGINEER"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:03' WHERE question_items.id = '49405739-9818-4caa-8699-9c56a1d5093b' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '27dc61c4-ebcb-4a27-8370-599c9464f61f' AS anon_1, '4942f48f-caa8-40c9-a3be-06095b95efe2' AS anon_2, '8dde78bf-424f-5074-9db7-cec505a44c4e' AS anon_3, '2026-11-22 15:17:03.240564' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '4942f48f-caa8-40c9-a3be-06095b95efe2' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["BACKEND"]', position_codes_json='["JAVA_BACKEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:03' WHERE question_items.id = '4942f48f-caa8-40c9-a3be-06095b95efe2' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'bcb3a2a8-ffe3-4351-aa52-016a45e9cb58' AS anon_1, '4944224b-be6a-4e01-93e4-2749e6d77ee3' AS anon_2, 'cbe28a09-6d23-5d8a-934e-389d00e0a2fe' AS anon_3, '2026-11-22 15:17:03.255190' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '4944224b-be6a-4e01-93e4-2749e6d77ee3' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["TEST"]', position_codes_json='["TEST_ENGINEER"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:03' WHERE question_items.id = '4944224b-be6a-4e01-93e4-2749e6d77ee3' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='[]', position_codes_json='[]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:03' WHERE question_items.id = '49a64b20-72ab-4cf7-84fe-3379141d6f35' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["AI"]', position_codes_json='["AI_APPLICATION"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:03' WHERE question_items.id = '49ac6e04-5ec5-4ec8-a692-725fd04fe140' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '67fefc1c-f5aa-4c95-bac9-bc85c7432ab9' AS anon_1, '49d64b6a-ea23-413c-9ae2-24f872ca1087' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:03.290935' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '49d64b6a-ea23-413c-9ae2-24f872ca1087' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:03' WHERE question_items.id = '49d64b6a-ea23-413c-9ae2-24f872ca1087' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:03' WHERE question_items.id = '49e3c64a-7f83-49d0-b992-4f22c750d067' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '90abf118-779f-40bb-b8c3-09ffa1318040' AS anon_1, '4a4db463-4001-4170-b447-97c0a82abd63' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:03.315649' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '4a4db463-4001-4170-b447-97c0a82abd63' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:03' WHERE question_items.id = '4a4db463-4001-4170-b447-97c0a82abd63' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["AI"]', position_codes_json='["AI_APPLICATION"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:03' WHERE question_items.id = '4bce2aa1-47df-4a1b-b012-10361547dd2d' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["AI", "BACKEND", "CPP", "FRONTEND"]', position_codes_json='["AI_ALGORITHM", "BACKEND_GENERAL", "CPP_ENGINEER", "FRONTEND", "GO_BACKEND", "JAVA_BACKEND", "PYTHON_BACKEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:03' WHERE question_items.id = '4ca456e7-835c-4d27-b692-ae4a5555fa72' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:03' WHERE question_items.id = '4d625c5d-8620-44f8-a530-c199d8b702cd' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["AI"]', position_codes_json='["AI_APPLICATION"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:03' WHERE question_items.id = '4d6c1805-e0f0-475c-b92f-87e74a6f8322' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["BACKEND"]', position_codes_json='["JAVA_BACKEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:03' WHERE question_items.id = '4d7738cc-2eeb-4256-ad38-803345429bfb' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["AI"]', position_codes_json='["AI_APPLICATION"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:03' WHERE question_items.id = '4d807e82-ef0d-4675-86cc-2afb3a13f435' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '5daee6af-864d-47d9-9c5a-fa9b43f158d9' AS anon_1, '4dd16c80-b9e1-4e6a-a691-527f6e4401de' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:03.378750' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '4dd16c80-b9e1-4e6a-a691-527f6e4401de' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:03' WHERE question_items.id = '4dd16c80-b9e1-4e6a-a691-527f6e4401de' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '012a7c08-bcdd-473e-ae56-c7d49c69499d' AS anon_1, '4eb64f6d-9104-4afa-95a5-ecb7c3df39a1' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:03.394958' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '4eb64f6d-9104-4afa-95a5-ecb7c3df39a1' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:03' WHERE question_items.id = '4eb64f6d-9104-4afa-95a5-ecb7c3df39a1' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '14b1c079-3f81-430f-9653-a0e11c2236c3' AS anon_1, '4edce80f-209d-4c57-a0aa-b8881b4a9b16' AS anon_2, '648ec5b0-f733-5032-a263-6fd8b76c7638' AS anon_3, '2026-11-22 15:17:03.411133' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '4edce80f-209d-4c57-a0aa-b8881b4a9b16' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["AI"]', position_codes_json='["AI_APPLICATION"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:03' WHERE question_items.id = '4edce80f-209d-4c57-a0aa-b8881b4a9b16' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["AI"]', position_codes_json='["AI_ALGORITHM", "AI_APPLICATION"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:03' WHERE question_items.id = '4f57bd4c-3641-4354-9a20-1a38aee36342' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["BACKEND"]', position_codes_json='["GO_BACKEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:03' WHERE question_items.id = '5077f851-0e72-44b3-9022-d2f822cb627b' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='[]', position_codes_json='[]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:03' WHERE question_items.id = '50f4b8a5-fba4-488e-90b5-acf76c2f739d' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '102cb7a7-4fce-47b0-920f-6374250b0b0d' AS anon_1, '51127b7a-96fd-4066-927a-a782284f02c0' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:03.455151' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '51127b7a-96fd-4066-927a-a782284f02c0' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:03' WHERE question_items.id = '51127b7a-96fd-4066-927a-a782284f02c0' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '621c5a46-5059-4d41-a674-0e9a969f214f' AS anon_1, '51215375-0a70-4f7b-9550-72ba0710f602' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:03.470641' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '51215375-0a70-4f7b-9550-72ba0710f602' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:03' WHERE question_items.id = '51215375-0a70-4f7b-9550-72ba0710f602' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='[]', position_codes_json='[]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:03' WHERE question_items.id = '521cca63-1167-48ef-b38c-6572520c23c2' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:03' WHERE question_items.id = '52ea356b-1668-4a5a-873e-11c7f7ccfbd1' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='[]', position_codes_json='[]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:04' WHERE question_items.id = '551a8217-2aa5-462e-9996-80031fa8df3b' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["BACKEND"]', position_codes_json='["BACKEND_GENERAL", "GO_BACKEND", "JAVA_BACKEND", "PYTHON_BACKEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:04' WHERE question_items.id = '55969e89-144b-4171-adee-1d2f2200e998' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'f4c4ad3a-7d39-47ad-be86-6a12d83f7699' AS anon_1, '55e909df-ce30-4be1-9bcd-252d34347634' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:03.626920' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '55e909df-ce30-4be1-9bcd-252d34347634' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:04' WHERE question_items.id = '55e909df-ce30-4be1-9bcd-252d34347634' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '0b3977ab-d708-482f-a282-68334ac29763' AS anon_1, '56e04c79-88bc-41ba-afd1-df1ea1ffcc51' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:03.656410' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '56e04c79-88bc-41ba-afd1-df1ea1ffcc51' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:04' WHERE question_items.id = '56e04c79-88bc-41ba-afd1-df1ea1ffcc51' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'a8ea09fe-5b73-496e-83b1-7f69d17e3949' AS anon_1, '5711bf8a-4335-4315-99bd-cd883f08dac5' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:03.681055' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '5711bf8a-4335-4315-99bd-cd883f08dac5' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:04' WHERE question_items.id = '5711bf8a-4335-4315-99bd-cd883f08dac5' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='[]', position_codes_json='[]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:04' WHERE question_items.id = '577e58f3-5968-45c6-ab6d-f3e03414ff64' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='[]', position_codes_json='[]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:04' WHERE question_items.id = '5796f24d-3b2b-489e-a7ef-6be02423e5b5' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'c2fe3c94-1dc2-44a9-bedd-2a1f01f58e27' AS anon_1, '57b40eb0-028c-46c0-a8ee-01574290301e' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:03.732938' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '57b40eb0-028c-46c0-a8ee-01574290301e' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:04' WHERE question_items.id = '57b40eb0-028c-46c0-a8ee-01574290301e' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '2f97684f-d013-441a-93f5-17afe2bb3651' AS anon_1, '57c34fcb-f4bd-481e-aa4c-f76be4adbe76' AS anon_2, '0e88af15-4e59-5aaa-84ef-558cf4d72734' AS anon_3, '2026-11-22 15:17:03.753927' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '57c34fcb-f4bd-481e-aa4c-f76be4adbe76' AND question_items.review_status = 'PENDING');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'bfa9a3ec-d599-4333-a3f3-072b7986d6eb' AS anon_1, '57c34fcb-f4bd-481e-aa4c-f76be4adbe76' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:03.755835' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '57c34fcb-f4bd-481e-aa4c-f76be4adbe76' AND question_items.review_status = 'PENDING');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '2c22bd82-da64-46a9-bada-f28fc0acb5e7' AS anon_1, '57c34fcb-f4bd-481e-aa4c-f76be4adbe76' AS anon_2, '7dec245e-91d0-5f74-8a12-db0379bda1d6' AS anon_3, '2026-11-22 15:17:03.757959' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '57c34fcb-f4bd-481e-aa4c-f76be4adbe76' AND question_items.review_status = 'PENDING');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'e58ac65d-3d6b-41bc-899d-c1d373897b2b' AS anon_1, '57c34fcb-f4bd-481e-aa4c-f76be4adbe76' AS anon_2, '8dde78bf-424f-5074-9db7-cec505a44c4e' AS anon_3, '2026-11-22 15:17:03.760250' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '57c34fcb-f4bd-481e-aa4c-f76be4adbe76' AND question_items.review_status = 'PENDING');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '74b8eb54-3988-4520-a8eb-c542055cc3e0' AS anon_1, '57c34fcb-f4bd-481e-aa4c-f76be4adbe76' AS anon_2, 'b970aef4-1e72-5951-a001-b3d3c5f2be82' AS anon_3, '2026-11-22 15:17:03.762337' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '57c34fcb-f4bd-481e-aa4c-f76be4adbe76' AND question_items.review_status = 'PENDING');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'f51659b4-78cc-44f2-b14a-f1b2969a6e7c' AS anon_1, '57c34fcb-f4bd-481e-aa4c-f76be4adbe76' AS anon_2, 'df38f9b4-503f-5f1b-a715-8f5755730b3f' AS anon_3, '2026-11-22 15:17:03.764641' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '57c34fcb-f4bd-481e-aa4c-f76be4adbe76' AND question_items.review_status = 'PENDING');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '5da0cc05-22a5-45e9-a178-54d8764f6f83' AS anon_1, '57c34fcb-f4bd-481e-aa4c-f76be4adbe76' AS anon_2, 'f3fa9bba-ecc7-507a-81d5-540919153af6' AS anon_3, '2026-11-22 15:17:03.766560' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '57c34fcb-f4bd-481e-aa4c-f76be4adbe76' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["BACKEND", "CPP", "FRONTEND", "SRE"]', position_codes_json='["BACKEND_GENERAL", "CPP_ENGINEER", "FRONTEND", "GO_BACKEND", "JAVA_BACKEND", "PYTHON_BACKEND", "SRE"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:04' WHERE question_items.id = '57c34fcb-f4bd-481e-aa4c-f76be4adbe76' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["AI"]', position_codes_json='["AI_ALGORITHM"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:04' WHERE question_items.id = '584bc936-e6f9-4b6a-a706-23530b85ac8d' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'f0aa8d32-84b7-4fef-b1d5-8279889c5e5c' AS anon_1, '58a0d2e4-d709-4330-83ab-eb209c71908d' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:03.800760' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '58a0d2e4-d709-4330-83ab-eb209c71908d' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:04' WHERE question_items.id = '58a0d2e4-d709-4330-83ab-eb209c71908d' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["BACKEND", "FRONTEND"]', position_codes_json='["BACKEND_GENERAL", "FRONTEND", "GO_BACKEND", "JAVA_BACKEND", "PYTHON_BACKEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:04' WHERE question_items.id = '58b1224b-0f2e-49eb-96d9-03734d50b725' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '268cc33c-cde3-4c43-87dd-ab9fdc651e68' AS anon_1, '58d1c107-6b61-4481-bf92-8880fee8b743' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:03.825996' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '58d1c107-6b61-4481-bf92-8880fee8b743' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:04' WHERE question_items.id = '58d1c107-6b61-4481-bf92-8880fee8b743' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '27e6b7cb-82be-46f1-8d6f-397c1b2fc299' AS anon_1, '598b43b5-15b9-4bb2-aff0-07b5e5200758' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:03.842536' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '598b43b5-15b9-4bb2-aff0-07b5e5200758' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:04' WHERE question_items.id = '598b43b5-15b9-4bb2-aff0-07b5e5200758' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["AI"]', position_codes_json='["AI_APPLICATION"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:04' WHERE question_items.id = '59b36e2d-7de9-47f9-b2cd-c78fff03a44c' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:04' WHERE question_items.id = '59be2439-8a99-4308-9043-2124d2eb15c8' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'fe16c00a-032b-4931-8626-72a49d94afc7' AS anon_1, '5a012d24-026f-4a54-a393-735a03ce05c9' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:03.876168' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '5a012d24-026f-4a54-a393-735a03ce05c9' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:04' WHERE question_items.id = '5a012d24-026f-4a54-a393-735a03ce05c9' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:04' WHERE question_items.id = '5a037dba-336d-44b5-95c0-afad19631c36' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:04' WHERE question_items.id = '5a4964e5-f787-403a-a7c4-bc68bbdde3a7' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='[]', position_codes_json='[]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:04' WHERE question_items.id = '5a4f5a21-5b4e-4948-bb2b-7106f312ad3b' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["AI", "BACKEND", "CPP", "FRONTEND"]', position_codes_json='["AI_ALGORITHM", "BACKEND_GENERAL", "CPP_ENGINEER", "FRONTEND", "GO_BACKEND", "JAVA_BACKEND", "PYTHON_BACKEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:04' WHERE question_items.id = '5aab6c7d-00dd-46b8-83ed-1639ef893987' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:04' WHERE question_items.id = '5ac891d0-a94f-4e7d-b3fc-c764249a3f40' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '93afa2f3-2e1e-4dec-a63b-e0400b05988e' AS anon_1, '5ae6eba0-c106-4088-916c-bd6a9d472f8e' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:03.941099' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '5ae6eba0-c106-4088-916c-bd6a9d472f8e' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:04' WHERE question_items.id = '5ae6eba0-c106-4088-916c-bd6a9d472f8e' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='[]', position_codes_json='[]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:04' WHERE question_items.id = '5b8ae7e9-1eb0-46c4-8353-5b43f2347a67' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '0b325262-0196-44ac-9b65-0069c4f69876' AS anon_1, '5b8b0e49-3cf7-4721-9fdb-5dce2ec90293' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:03.970952' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '5b8b0e49-3cf7-4721-9fdb-5dce2ec90293' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:04' WHERE question_items.id = '5b8b0e49-3cf7-4721-9fdb-5dce2ec90293' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["AI"]', position_codes_json='["AI_ALGORITHM"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:04' WHERE question_items.id = '5bccedfb-cba0-4f17-8848-0e2dd9037a9c' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'c024c32e-1ecf-421d-829f-dabca68f16eb' AS anon_1, '5c3105cd-cb3d-467a-8eb9-030b3b01dc7b' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:03.998591' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '5c3105cd-cb3d-467a-8eb9-030b3b01dc7b' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:04' WHERE question_items.id = '5c3105cd-cb3d-467a-8eb9-030b3b01dc7b' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["BACKEND"]', position_codes_json='["PYTHON_BACKEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:04' WHERE question_items.id = '5cffb85b-4cd8-45f7-8ad2-c558363512c8' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='[]', position_codes_json='[]', status='RESTRICTED', review_status='REJECTED', updated_at='2026-11-22 15:17:04' WHERE question_items.id = '5d22dd0c-4f2a-4f34-8513-4492b9bba95e' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:04' WHERE question_items.id = '5d2bfcce-d661-4e0c-8f46-752a36904145' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '59cbffff-5fc5-477e-9cd9-1816cdcc62f6' AS anon_1, '5d3d9437-f1c0-48b8-a851-7e85f6dea1f5' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:04.053475' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '5d3d9437-f1c0-48b8-a851-7e85f6dea1f5' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:04' WHERE question_items.id = '5d3d9437-f1c0-48b8-a851-7e85f6dea1f5' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='[]', position_codes_json='[]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:04' WHERE question_items.id = '5d65d12a-7151-40ae-91a1-18ea04c9e428' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["AI", "BACKEND", "CPP", "FRONTEND"]', position_codes_json='["AI_ALGORITHM", "BACKEND_GENERAL", "CPP_ENGINEER", "FRONTEND", "GO_BACKEND", "JAVA_BACKEND", "PYTHON_BACKEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:04' WHERE question_items.id = '5d84ddea-734c-4225-a0d1-e01b9e2c9554' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["GENERAL"]', position_codes_json='["GENERAL"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:04' WHERE question_items.id = '5d8a3c95-7020-44a0-bce9-52ba4d2bda5b' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'bab84450-c672-45e9-b40d-e2c4b1ec0b94' AS anon_1, '5de4ae00-4911-4c48-bee9-c7fb87c3878d' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:04.102681' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '5de4ae00-4911-4c48-bee9-c7fb87c3878d' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:04' WHERE question_items.id = '5de4ae00-4911-4c48-bee9-c7fb87c3878d' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'bbf90cf8-2b35-448f-8bd0-6696d3e922a9' AS anon_1, '5ded2ef7-cd07-4fb7-aca2-e79fa6656463' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:04.118249' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '5ded2ef7-cd07-4fb7-aca2-e79fa6656463' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:04' WHERE question_items.id = '5ded2ef7-cd07-4fb7-aca2-e79fa6656463' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["CPP"]', position_codes_json='["CPP_ENGINEER"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:04' WHERE question_items.id = '5ded5601-847a-46e5-967a-9d86e09c9fb6' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["BACKEND", "FRONTEND"]', position_codes_json='["BACKEND_GENERAL", "FRONTEND", "GO_BACKEND", "JAVA_BACKEND", "PYTHON_BACKEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:04' WHERE question_items.id = '5ea689f7-0a31-4c4b-8ec6-c640c609ac11' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:04' WHERE question_items.id = '5eba6693-c69b-46d1-a9d4-685dc80dcc36' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:04' WHERE question_items.id = '5f445f58-653f-4b20-b279-1ee3d73d9809' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='[]', position_codes_json='[]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:04' WHERE question_items.id = '5f818485-5424-47fb-a0bc-c0a36132917d' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '084db682-8d7a-4b87-8937-cbe4da012345' AS anon_1, '60374ec7-08de-4652-a024-276b708859bc' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:04.178321' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '60374ec7-08de-4652-a024-276b708859bc' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:04' WHERE question_items.id = '60374ec7-08de-4652-a024-276b708859bc' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:04' WHERE question_items.id = '60686a1b-af67-48a2-afef-057388fc4eb5' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='[]', position_codes_json='[]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:04' WHERE question_items.id = '60a0cc10-5de5-41c2-a49c-3aa91da7fcae' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '00d95005-bd22-4547-9765-b40879245e17' AS anon_1, '60bf9d68-33a6-466e-b729-a0a43ad39dc5' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:04.216956' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '60bf9d68-33a6-466e-b729-a0a43ad39dc5' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:04' WHERE question_items.id = '60bf9d68-33a6-466e-b729-a0a43ad39dc5' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["AI"]', position_codes_json='["AI_ALGORITHM"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:04' WHERE question_items.id = '61694944-d7d6-4a39-b903-5b50b84bcc31' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["AI"]', position_codes_json='["AI_APPLICATION"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:04' WHERE question_items.id = '61d63cda-2f05-4545-88b7-f3abebde0600' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:04' WHERE question_items.id = '62b5177c-29cd-4dd4-9591-e262c9a48442' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '1593b32a-4edf-42d8-a958-23c095afad98' AS anon_1, '62e05cf1-9b3a-440d-8fb1-747d0ec6b11f' AS anon_2, 'cbe28a09-6d23-5d8a-934e-389d00e0a2fe' AS anon_3, '2026-11-22 15:17:04.259199' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '62e05cf1-9b3a-440d-8fb1-747d0ec6b11f' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["TEST"]', position_codes_json='["TEST_ENGINEER"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:04' WHERE question_items.id = '62e05cf1-9b3a-440d-8fb1-747d0ec6b11f' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '61ca87d1-05cc-466a-8945-a3f793bdaff8' AS anon_1, '62e76128-43a7-4de2-8cbe-926259f98e70' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:04.275469' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '62e76128-43a7-4de2-8cbe-926259f98e70' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:04' WHERE question_items.id = '62e76128-43a7-4de2-8cbe-926259f98e70' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["AI"]', position_codes_json='["AI_ALGORITHM", "AI_APPLICATION"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:04' WHERE question_items.id = '633c2df4-189c-47ad-b973-56b7ebc98ddc' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["BACKEND", "FRONTEND"]', position_codes_json='["BACKEND_GENERAL", "FRONTEND", "GO_BACKEND", "JAVA_BACKEND", "PYTHON_BACKEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:04' WHERE question_items.id = '63a3c0db-6271-4038-b597-b13177b3dd71' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'cdfbc120-3fdc-4629-8df1-7241f686a296' AS anon_1, '63c02554-db0e-4d64-92f9-4da9eeb2e7c2' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:04.308435' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '63c02554-db0e-4d64-92f9-4da9eeb2e7c2' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:04' WHERE question_items.id = '63c02554-db0e-4d64-92f9-4da9eeb2e7c2' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '774e0ab4-06d7-4db9-bd6c-2f4a4837fca9' AS anon_1, '648a8a66-67c5-459e-8daf-64124368d37a' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:04.324709' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '648a8a66-67c5-459e-8daf-64124368d37a' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:04' WHERE question_items.id = '648a8a66-67c5-459e-8daf-64124368d37a' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '9ba99f41-4eb8-43ac-9f58-61801fff9e91' AS anon_1, '6493a6cc-fc89-4454-8273-df0c9ae2dbf2' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:04.339951' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '6493a6cc-fc89-4454-8273-df0c9ae2dbf2' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:04' WHERE question_items.id = '6493a6cc-fc89-4454-8273-df0c9ae2dbf2' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='[]', position_codes_json='[]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:04' WHERE question_items.id = '655b4be0-0c27-44de-a30b-fde620a2920d' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["BACKEND", "FRONTEND"]', position_codes_json='["BACKEND_GENERAL", "FRONTEND", "GO_BACKEND", "JAVA_BACKEND", "PYTHON_BACKEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:04' WHERE question_items.id = '65a84168-3b35-42a4-825c-4e308363af7e' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'b01f3da4-c0d6-4f06-ae5d-8b90f6dff5ca' AS anon_1, '65c08b2a-2192-43b6-91c5-aac82bb698a6' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:04.376449' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '65c08b2a-2192-43b6-91c5-aac82bb698a6' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:04' WHERE question_items.id = '65c08b2a-2192-43b6-91c5-aac82bb698a6' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='[]', position_codes_json='[]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:04' WHERE question_items.id = '65ebb38f-0ed3-4869-8413-dc4d69587a1d' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '560ac124-83d8-44c7-803f-a8c50e0a0840' AS anon_1, '660b7288-4c0e-47cb-8e37-7c06dcbfc4e3' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:04.425401' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '660b7288-4c0e-47cb-8e37-7c06dcbfc4e3' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:04' WHERE question_items.id = '660b7288-4c0e-47cb-8e37-7c06dcbfc4e3' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["AI"]', position_codes_json='["AI_ALGORITHM"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:04' WHERE question_items.id = '66a71dbc-aad9-40fe-9fd5-3698b8f6c46c' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["AI"]', position_codes_json='["AI_APPLICATION"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:04' WHERE question_items.id = '66c14904-4f72-4180-a929-26ca8ebf255a' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["AI"]', position_codes_json='["AI_ALGORITHM", "AI_APPLICATION"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:04' WHERE question_items.id = '66c4f84e-4157-426c-b6b3-5da8d9b3312d' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'b4c03975-2872-420a-9f3c-a67fc88a3bf2' AS anon_1, '67060f55-d574-496f-8d7c-5866abb69cc4' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:04.509442' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '67060f55-d574-496f-8d7c-5866abb69cc4' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:05' WHERE question_items.id = '67060f55-d574-496f-8d7c-5866abb69cc4' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '26dd2b19-1ccd-44b1-b9af-633a1e50e3a9' AS anon_1, '671f4004-5c13-4f7d-8b72-4bf3d6111623' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:04.525957' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '671f4004-5c13-4f7d-8b72-4bf3d6111623' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:05' WHERE question_items.id = '671f4004-5c13-4f7d-8b72-4bf3d6111623' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '7ae10a5c-bc76-4271-b9b4-01daf9043a92' AS anon_1, '67498b31-2c4d-4cf1-aaaf-a121da645bb0' AS anon_2, 'cbe28a09-6d23-5d8a-934e-389d00e0a2fe' AS anon_3, '2026-11-22 15:17:04.541603' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '67498b31-2c4d-4cf1-aaaf-a121da645bb0' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["TEST"]', position_codes_json='["TEST_ENGINEER"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:05' WHERE question_items.id = '67498b31-2c4d-4cf1-aaaf-a121da645bb0' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["BACKEND"]', position_codes_json='["BACKEND_GENERAL", "GO_BACKEND", "JAVA_BACKEND", "PYTHON_BACKEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:05' WHERE question_items.id = '67e98162-9740-49c2-9a84-6b8b8d71f6bb' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '83eb1086-2d94-4836-bfff-be9b1894e9bf' AS anon_1, '680524d6-a6e1-406b-9def-b939f8173034' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:04.570978' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '680524d6-a6e1-406b-9def-b939f8173034' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:05' WHERE question_items.id = '680524d6-a6e1-406b-9def-b939f8173034' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["AI"]', position_codes_json='["AI_APPLICATION"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:05' WHERE question_items.id = '68cff74e-6819-42c8-a008-5c9bf8a234b7' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '98f01674-b476-4d45-856a-9764ccc92247' AS anon_1, '691bd810-5032-4fe3-aeed-ba0568e62f92' AS anon_2, 'cbe28a09-6d23-5d8a-934e-389d00e0a2fe' AS anon_3, '2026-11-22 15:17:04.606414' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '691bd810-5032-4fe3-aeed-ba0568e62f92' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["TEST"]', position_codes_json='["TEST_ENGINEER"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:05' WHERE question_items.id = '691bd810-5032-4fe3-aeed-ba0568e62f92' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:05' WHERE question_items.id = '69bc60c6-63bb-44e9-aaeb-87dcb42fbbdf' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'd8dcb64c-4a41-4f92-adba-43617d87ba5f' AS anon_1, '69eb29c4-14ac-4942-b38f-d2de09c1626d' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:04.653716' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '69eb29c4-14ac-4942-b38f-d2de09c1626d' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:05' WHERE question_items.id = '69eb29c4-14ac-4942-b38f-d2de09c1626d' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["BACKEND"]', position_codes_json='["BACKEND_GENERAL", "GO_BACKEND", "JAVA_BACKEND", "PYTHON_BACKEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:05' WHERE question_items.id = '6a2400d4-9aa2-4bb7-81d8-9968a615a76b' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'f91e92d5-2dfa-4b29-8ceb-a191830b24b3' AS anon_1, '6a3f68ad-baca-4be7-9695-812c05baddd8' AS anon_2, '0e88af15-4e59-5aaa-84ef-558cf4d72734' AS anon_3, '2026-11-22 15:17:04.680170' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '6a3f68ad-baca-4be7-9695-812c05baddd8' AND question_items.review_status = 'PENDING');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'd8b7ca93-e9b5-4bed-b1e3-be7fedbc8472' AS anon_1, '6a3f68ad-baca-4be7-9695-812c05baddd8' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:04.681939' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '6a3f68ad-baca-4be7-9695-812c05baddd8' AND question_items.review_status = 'PENDING');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'c4f2ddfa-7b70-4055-8732-c860a8e54bb0' AS anon_1, '6a3f68ad-baca-4be7-9695-812c05baddd8' AS anon_2, '7dec245e-91d0-5f74-8a12-db0379bda1d6' AS anon_3, '2026-11-22 15:17:04.683437' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '6a3f68ad-baca-4be7-9695-812c05baddd8' AND question_items.review_status = 'PENDING');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'e23828ef-c5ce-4e43-be8f-9e802c8a62ac' AS anon_1, '6a3f68ad-baca-4be7-9695-812c05baddd8' AS anon_2, '8dde78bf-424f-5074-9db7-cec505a44c4e' AS anon_3, '2026-11-22 15:17:04.685230' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '6a3f68ad-baca-4be7-9695-812c05baddd8' AND question_items.review_status = 'PENDING');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '635973a5-5084-4e1a-8546-96973d7c4566' AS anon_1, '6a3f68ad-baca-4be7-9695-812c05baddd8' AS anon_2, 'b970aef4-1e72-5951-a001-b3d3c5f2be82' AS anon_3, '2026-11-22 15:17:04.686767' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '6a3f68ad-baca-4be7-9695-812c05baddd8' AND question_items.review_status = 'PENDING');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'e786803b-ed93-4a00-9a1d-c4d0106a4f5e' AS anon_1, '6a3f68ad-baca-4be7-9695-812c05baddd8' AS anon_2, 'df38f9b4-503f-5f1b-a715-8f5755730b3f' AS anon_3, '2026-11-22 15:17:04.688614' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '6a3f68ad-baca-4be7-9695-812c05baddd8' AND question_items.review_status = 'PENDING');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '7c6c1215-43b4-4496-b36d-8d0688847171' AS anon_1, '6a3f68ad-baca-4be7-9695-812c05baddd8' AS anon_2, 'f3fa9bba-ecc7-507a-81d5-540919153af6' AS anon_3, '2026-11-22 15:17:04.690021' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '6a3f68ad-baca-4be7-9695-812c05baddd8' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["BACKEND", "CPP", "FRONTEND", "SRE"]', position_codes_json='["BACKEND_GENERAL", "CPP_ENGINEER", "FRONTEND", "GO_BACKEND", "JAVA_BACKEND", "PYTHON_BACKEND", "SRE"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:05' WHERE question_items.id = '6a3f68ad-baca-4be7-9695-812c05baddd8' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:05' WHERE question_items.id = '6a52ccf2-0994-4b4b-a0a3-0622635fb606' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='[]', position_codes_json='[]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:05' WHERE question_items.id = '6a57983b-0880-4012-9860-30ea8cc2cfd1' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["AI"]', position_codes_json='["AI_APPLICATION"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:05' WHERE question_items.id = '6acd1121-4883-43c5-8992-c6b1e534cff6' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["AI"]', position_codes_json='["AI_ALGORITHM", "AI_APPLICATION"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:05' WHERE question_items.id = '6b39193e-3a26-47f9-8641-7fb76aa34959' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["GENERAL"]', position_codes_json='["GENERAL"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:05' WHERE question_items.id = '6b70235c-e0ba-4693-9e38-2713a8dcabb6' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='[]', position_codes_json='[]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:05' WHERE question_items.id = '6b8a4c84-10c0-4e19-a849-c0a06df4d607' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '06e11e8a-1953-4c62-a892-e0846e746c66' AS anon_1, '6bd963b8-e411-4339-9369-34ce260c3063' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:04.814713' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '6bd963b8-e411-4339-9369-34ce260c3063' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:05' WHERE question_items.id = '6bd963b8-e411-4339-9369-34ce260c3063' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:05' WHERE question_items.id = '6beadf37-670a-4963-ae97-ddc06b85075c' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'e9a0db46-261c-4922-8ac5-cc93598ba2b8' AS anon_1, '6c6e84ce-6f10-4c7e-8820-44d64699c363' AS anon_2, 'cbe28a09-6d23-5d8a-934e-389d00e0a2fe' AS anon_3, '2026-11-22 15:17:04.850675' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '6c6e84ce-6f10-4c7e-8820-44d64699c363' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["TEST"]', position_codes_json='["TEST_ENGINEER"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:05' WHERE question_items.id = '6c6e84ce-6f10-4c7e-8820-44d64699c363' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'c5a8982d-8743-46f6-86c1-bf624dd39418' AS anon_1, '6c7539e1-3b5e-4be4-b7d2-bc08fd26d4cb' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:04.893047' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '6c7539e1-3b5e-4be4-b7d2-bc08fd26d4cb' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:05' WHERE question_items.id = '6c7539e1-3b5e-4be4-b7d2-bc08fd26d4cb' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '75e55511-d04d-4f5c-8586-735a6d97fcc4' AS anon_1, '6ce7cee4-8a00-460a-ac73-58e7b177e6fd' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:04.910975' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '6ce7cee4-8a00-460a-ac73-58e7b177e6fd' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:05' WHERE question_items.id = '6ce7cee4-8a00-460a-ac73-58e7b177e6fd' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["AI"]', position_codes_json='["AI_ALGORITHM", "AI_APPLICATION"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:05' WHERE question_items.id = '6d19dd08-4ca1-4138-a515-1a64d828d0f5' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["AI"]', position_codes_json='["AI_ALGORITHM"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:05' WHERE question_items.id = '6d67d8f7-f965-4c91-89a5-ccc5c813b7a0' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='[]', position_codes_json='[]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:05' WHERE question_items.id = '6e9e8686-b2c1-4cdc-a890-f2c491449d4b' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["AI"]', position_codes_json='["AI_ALGORITHM"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:05' WHERE question_items.id = '6f0fa7dc-04ab-4231-9ef0-7720dc3c13c5' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='[]', position_codes_json='[]', status='RESTRICTED', review_status='REJECTED', updated_at='2026-11-22 15:17:05' WHERE question_items.id = '6f90a06b-ba32-4f46-aa64-784bf423fde4' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='[]', position_codes_json='[]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:05' WHERE question_items.id = '703185fb-15fe-4277-9153-6d5bdac50da5' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:05' WHERE question_items.id = '70efc5f8-fcb1-4e54-bd31-7613f116a594' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["BACKEND"]', position_codes_json='["PYTHON_BACKEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:05' WHERE question_items.id = '7109a825-4b38-4cd7-903d-03d44f7f2d04' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["BACKEND"]', position_codes_json='["BACKEND_GENERAL"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:05' WHERE question_items.id = '71529740-69cf-4b15-9394-76bfc1d9024a' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["BACKEND"]', position_codes_json='["JAVA_BACKEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:05' WHERE question_items.id = '71ac5c95-421b-4d80-a167-42387610e46c' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='[]', position_codes_json='[]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:05' WHERE question_items.id = '71f5c929-d5f7-495f-afcb-0fb237a62ad8' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:05' WHERE question_items.id = '72beb306-5df8-4dcd-8cfd-ad01cc6010d9' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'cc651b50-5e8d-4c44-b6f3-16edb968c2aa' AS anon_1, '72d23a76-020f-4c15-879b-a9c4164649df' AS anon_2, 'cbe28a09-6d23-5d8a-934e-389d00e0a2fe' AS anon_3, '2026-11-22 15:17:05.071842' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '72d23a76-020f-4c15-879b-a9c4164649df' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["TEST"]', position_codes_json='["TEST_ENGINEER"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:05' WHERE question_items.id = '72d23a76-020f-4c15-879b-a9c4164649df' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["AI"]', position_codes_json='["AI_ALGORITHM", "AI_APPLICATION"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:05' WHERE question_items.id = '7328a816-8a4e-4626-9d41-24e819f9dd0e' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["BACKEND"]', position_codes_json='["BACKEND_GENERAL", "GO_BACKEND", "JAVA_BACKEND", "PYTHON_BACKEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:05' WHERE question_items.id = '736fcdad-d098-445e-8de6-d7bb09dc4b6a' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["AI", "BACKEND", "CPP", "FRONTEND"]', position_codes_json='["AI_ALGORITHM", "BACKEND_GENERAL", "CPP_ENGINEER", "FRONTEND", "GO_BACKEND", "JAVA_BACKEND", "PYTHON_BACKEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:05' WHERE question_items.id = '73841d8e-266b-46ef-9369-c74b2c5138b6' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'd5ea4428-301c-41e2-ae00-277993551a4c' AS anon_1, '73908eb9-fcd7-4ae3-bb81-0068cfffa51d' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:05.114130' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '73908eb9-fcd7-4ae3-bb81-0068cfffa51d' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:05' WHERE question_items.id = '73908eb9-fcd7-4ae3-bb81-0068cfffa51d' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'f785a54c-4c38-4e19-aa67-131c07b79e33' AS anon_1, '73e13ace-2ee6-426a-8a52-ce1ed496a5f7' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:05.131245' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '73e13ace-2ee6-426a-8a52-ce1ed496a5f7' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:05' WHERE question_items.id = '73e13ace-2ee6-426a-8a52-ce1ed496a5f7' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["BACKEND"]', position_codes_json='["BACKEND_GENERAL", "GO_BACKEND", "JAVA_BACKEND", "PYTHON_BACKEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:05' WHERE question_items.id = '74dbe0d2-82d9-4215-b5ec-99463a4e4d5f' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '4a89b598-ed0b-4352-9a39-dd47cbf6d241' AS anon_1, '753fbe5d-345c-4f1f-8ac5-5cb864d3c4d2' AS anon_2, '648ec5b0-f733-5032-a263-6fd8b76c7638' AS anon_3, '2026-11-22 15:17:05.157602' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '753fbe5d-345c-4f1f-8ac5-5cb864d3c4d2' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["AI"]', position_codes_json='["AI_APPLICATION"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:05' WHERE question_items.id = '753fbe5d-345c-4f1f-8ac5-5cb864d3c4d2' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["AI"]', position_codes_json='["AI_ALGORITHM", "AI_APPLICATION"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:05' WHERE question_items.id = '754039e0-63a7-4e16-a057-63d1867b62a8' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["GENERAL"]', position_codes_json='["GENERAL"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:05' WHERE question_items.id = '75616851-6ee5-4fee-ba1b-e3e711425b84' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'bfbaea90-1acd-4d9e-a57e-18465b2caa98' AS anon_1, '756ba533-4f2e-43a8-bd67-fd2e1b21ca56' AS anon_2, '0e88af15-4e59-5aaa-84ef-558cf4d72734' AS anon_3, '2026-11-22 15:17:05.198023' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '756ba533-4f2e-43a8-bd67-fd2e1b21ca56' AND question_items.review_status = 'PENDING');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'a150306a-1fcb-4fc3-8add-8140fc408b1e' AS anon_1, '756ba533-4f2e-43a8-bd67-fd2e1b21ca56' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:05.200444' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '756ba533-4f2e-43a8-bd67-fd2e1b21ca56' AND question_items.review_status = 'PENDING');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'cd7fa798-4235-49b2-960d-5595824b2d7a' AS anon_1, '756ba533-4f2e-43a8-bd67-fd2e1b21ca56' AS anon_2, '7dec245e-91d0-5f74-8a12-db0379bda1d6' AS anon_3, '2026-11-22 15:17:05.202900' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '756ba533-4f2e-43a8-bd67-fd2e1b21ca56' AND question_items.review_status = 'PENDING');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '3cc4de6a-1df4-4495-94bf-e7e5fe2c8fd4' AS anon_1, '756ba533-4f2e-43a8-bd67-fd2e1b21ca56' AS anon_2, '8dde78bf-424f-5074-9db7-cec505a44c4e' AS anon_3, '2026-11-22 15:17:05.204961' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '756ba533-4f2e-43a8-bd67-fd2e1b21ca56' AND question_items.review_status = 'PENDING');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '709c5dce-1dd2-4bc8-88ea-b565e4525ab4' AS anon_1, '756ba533-4f2e-43a8-bd67-fd2e1b21ca56' AS anon_2, 'b970aef4-1e72-5951-a001-b3d3c5f2be82' AS anon_3, '2026-11-22 15:17:05.206801' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '756ba533-4f2e-43a8-bd67-fd2e1b21ca56' AND question_items.review_status = 'PENDING');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'e2db72bc-c10a-4b02-af7b-f1819b75a8d4' AS anon_1, '756ba533-4f2e-43a8-bd67-fd2e1b21ca56' AS anon_2, 'df38f9b4-503f-5f1b-a715-8f5755730b3f' AS anon_3, '2026-11-22 15:17:05.209112' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '756ba533-4f2e-43a8-bd67-fd2e1b21ca56' AND question_items.review_status = 'PENDING');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '559ad190-8e11-4a56-bb64-b683965b6d95' AS anon_1, '756ba533-4f2e-43a8-bd67-fd2e1b21ca56' AS anon_2, 'f3fa9bba-ecc7-507a-81d5-540919153af6' AS anon_3, '2026-11-22 15:17:05.211293' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '756ba533-4f2e-43a8-bd67-fd2e1b21ca56' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["BACKEND", "CPP", "FRONTEND", "SRE"]', position_codes_json='["BACKEND_GENERAL", "CPP_ENGINEER", "FRONTEND", "GO_BACKEND", "JAVA_BACKEND", "PYTHON_BACKEND", "SRE"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:05' WHERE question_items.id = '756ba533-4f2e-43a8-bd67-fd2e1b21ca56' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='[]', position_codes_json='[]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:05' WHERE question_items.id = '75bac7b0-3c0e-4600-9041-5a49a9e1038f' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["AI", "BACKEND", "CPP", "FRONTEND"]', position_codes_json='["AI_ALGORITHM", "BACKEND_GENERAL", "CPP_ENGINEER", "FRONTEND", "GO_BACKEND", "JAVA_BACKEND", "PYTHON_BACKEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:05' WHERE question_items.id = '75c4d835-d3fa-472e-8102-892aae2aa790' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["GENERAL"]', position_codes_json='["GENERAL"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:05' WHERE question_items.id = '766c9209-6ff6-4189-ba15-5824cc5e82a6' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["AI"]', position_codes_json='["AI_ALGORITHM"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:05' WHERE question_items.id = '769556d1-4c10-48b3-950f-f3c4db0c3faf' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '411cff51-c769-4fde-8d6e-eb6acdbc6e89' AS anon_1, '770a1f5e-0235-48bf-9e83-1a2e86f80a80' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:05.283744' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '770a1f5e-0235-48bf-9e83-1a2e86f80a80' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:05' WHERE question_items.id = '770a1f5e-0235-48bf-9e83-1a2e86f80a80' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '3df6fb4f-cfd5-46e0-9099-df38be028fd1' AS anon_1, '771812fc-2c8d-470a-83e9-ee7940c361e6' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:05.300981' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '771812fc-2c8d-470a-83e9-ee7940c361e6' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:05' WHERE question_items.id = '771812fc-2c8d-470a-83e9-ee7940c361e6' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:05' WHERE question_items.id = '77186411-f031-4ecd-bfbd-c8371cbe8f50' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '326b598f-b822-4920-9003-a2e3a52621c7' AS anon_1, '77b5b9f7-fa85-42cf-b6df-fc246514ec80' AS anon_2, '8dde78bf-424f-5074-9db7-cec505a44c4e' AS anon_3, '2026-11-22 15:17:05.350142' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '77b5b9f7-fa85-42cf-b6df-fc246514ec80' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["BACKEND"]', position_codes_json='["JAVA_BACKEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:05' WHERE question_items.id = '77b5b9f7-fa85-42cf-b6df-fc246514ec80' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["GENERAL"]', position_codes_json='["GENERAL"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:05' WHERE question_items.id = '79039dca-9142-4b34-b6eb-6de7dc5bcfb4' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='[]', position_codes_json='[]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:05' WHERE question_items.id = '795f8789-cebb-4541-986c-4d3b9030864f' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'c8922629-e138-4e70-9545-9922cd43ce71' AS anon_1, '79a0188b-16c4-44f1-b6c9-5df1afc595d1' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:05.386733' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '79a0188b-16c4-44f1-b6c9-5df1afc595d1' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:05' WHERE question_items.id = '79a0188b-16c4-44f1-b6c9-5df1afc595d1' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'b5bb4f95-da55-44db-b28d-a62f7de80855' AS anon_1, '7a184916-4c4b-4aa8-a717-1117964fac4c' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:05.402867' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '7a184916-4c4b-4aa8-a717-1117964fac4c' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:05' WHERE question_items.id = '7a184916-4c4b-4aa8-a717-1117964fac4c' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'c7b7f95b-ac4b-4449-bb81-29309eabaf46' AS anon_1, '7a4faf29-1e3a-430a-8e36-a6687e00a7f2' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:05.418806' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '7a4faf29-1e3a-430a-8e36-a6687e00a7f2' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:05' WHERE question_items.id = '7a4faf29-1e3a-430a-8e36-a6687e00a7f2' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='[]', position_codes_json='[]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:05' WHERE question_items.id = '7a769cbd-a727-4bd0-b25c-0b2e8188c15b' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='[]', position_codes_json='[]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:05' WHERE question_items.id = '7a775737-01d6-4e65-93c9-d3f4d8385031' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["AI"]', position_codes_json='["AI_ALGORITHM", "AI_APPLICATION"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:05' WHERE question_items.id = '7aaad403-3170-40a9-bee5-984a1124edc4' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["BACKEND"]', position_codes_json='["JAVA_BACKEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:05' WHERE question_items.id = '7adf771a-7eb1-4bb3-b036-ecae322bc7f6' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='[]', position_codes_json='[]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:05' WHERE question_items.id = '7bc4cd7c-c6b1-4fac-97ae-03dcca99d583' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["BACKEND"]', position_codes_json='["JAVA_BACKEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:05' WHERE question_items.id = '7c2c94d1-3a45-4b64-9666-199c2fb81955' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'a08f920b-623f-43fb-9644-4560189d24eb' AS anon_1, '7c6cc44d-a87d-4762-9a38-e93455da3673' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:05.495431' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '7c6cc44d-a87d-4762-9a38-e93455da3673' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:05' WHERE question_items.id = '7c6cc44d-a87d-4762-9a38-e93455da3673' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'cb866ab1-bf6c-4cb2-add4-5a35adb124f5' AS anon_1, '7ced6651-69b6-4d93-91a1-813df80a63aa' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:05.510958' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '7ced6651-69b6-4d93-91a1-813df80a63aa' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:06' WHERE question_items.id = '7ced6651-69b6-4d93-91a1-813df80a63aa' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='[]', position_codes_json='[]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:06' WHERE question_items.id = '7cf16c34-99af-40c7-bf76-14705bf81eb7' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '99e09d97-fe56-4fe7-a029-ac262e480c23' AS anon_1, '7d484dbc-aad8-4925-a75b-0bce4a81a44c' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:05.537555' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '7d484dbc-aad8-4925-a75b-0bce4a81a44c' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:06' WHERE question_items.id = '7d484dbc-aad8-4925-a75b-0bce4a81a44c' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["GENERAL"]', position_codes_json='["GENERAL"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:06' WHERE question_items.id = '7d877bea-d30e-4561-a9df-be9c52e81587' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:06' WHERE question_items.id = '7df47073-d5d6-4432-8c83-f755db7dcfc0' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='[]', position_codes_json='[]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:06' WHERE question_items.id = '7e7dd5ed-1934-43d9-976b-d0f09dd0a961' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '67a1b019-3658-4bb8-8928-644c0bac0595' AS anon_1, '803255bc-36b6-46f9-847e-a182cefcd071' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:05.579475' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '803255bc-36b6-46f9-847e-a182cefcd071' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:06' WHERE question_items.id = '803255bc-36b6-46f9-847e-a182cefcd071' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["GENERAL"]', position_codes_json='["GENERAL"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:06' WHERE question_items.id = '81a9673a-dda3-4b50-a747-589d2652914a' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:06' WHERE question_items.id = '827edb4e-9e43-435f-a601-0ef6b26c83b8' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '08b74022-8e37-4cfd-9bca-7d5f6a25dd7b' AS anon_1, '828333e1-485b-43bc-b558-d666725a90e8' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:05.610487' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '828333e1-485b-43bc-b558-d666725a90e8' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:06' WHERE question_items.id = '828333e1-485b-43bc-b558-d666725a90e8' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:06' WHERE question_items.id = '829cf59d-dc69-4b47-bbd4-81d67c30cc21' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='[]', position_codes_json='[]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:06' WHERE question_items.id = '82fb72ff-891f-45f8-a40d-5e5b32dc48a5' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='[]', position_codes_json='[]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:06' WHERE question_items.id = '83301d79-7c58-4de4-ad4e-c98b592b2381' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["AI"]', position_codes_json='["AI_ALGORITHM"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:06' WHERE question_items.id = '837ce584-b5d0-48e7-879b-260838b5eb15' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='[]', position_codes_json='[]', status='RESTRICTED', review_status='REJECTED', updated_at='2026-11-22 15:17:06' WHERE question_items.id = '83effb4c-928d-4d38-821c-7c41f00f32f6' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["AI", "BACKEND", "CPP", "FRONTEND"]', position_codes_json='["AI_ALGORITHM", "BACKEND_GENERAL", "CPP_ENGINEER", "FRONTEND", "GO_BACKEND", "JAVA_BACKEND", "PYTHON_BACKEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:06' WHERE question_items.id = '841669ca-ab26-4348-a3cb-936bd2953131' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '0fc6f7c9-7e69-45c5-967d-af11d3f5296e' AS anon_1, '84df5a11-3888-4034-aa17-83f7275cc2af' AS anon_2, '8dde78bf-424f-5074-9db7-cec505a44c4e' AS anon_3, '2026-11-22 15:17:05.687906' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '84df5a11-3888-4034-aa17-83f7275cc2af' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["BACKEND"]', position_codes_json='["JAVA_BACKEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:06' WHERE question_items.id = '84df5a11-3888-4034-aa17-83f7275cc2af' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["AI"]', position_codes_json='["AI_ALGORITHM"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:06' WHERE question_items.id = '85577068-c52a-4348-90fe-f327a29a6566' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["GENERAL"]', position_codes_json='["GENERAL"]', status='RESTRICTED', review_status='REJECTED', updated_at='2026-11-22 15:17:06' WHERE question_items.id = '8560f65f-af96-442c-b519-acd351b516d2' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:06' WHERE question_items.id = '85d9ee12-2e40-4410-b0ff-4b940f8b8775' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["AI"]', position_codes_json='["AI_ALGORITHM"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:06' WHERE question_items.id = '864768d1-1b7f-4420-8157-a0c618d86515' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '0ddca65b-7090-4e8f-a56b-d1b6f722f2ce' AS anon_1, '8679c6e9-0ba3-4594-bf15-379deb561d41' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:05.737076' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '8679c6e9-0ba3-4594-bf15-379deb561d41' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:06' WHERE question_items.id = '8679c6e9-0ba3-4594-bf15-379deb561d41' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["BACKEND"]', position_codes_json='["BACKEND_GENERAL", "GO_BACKEND", "JAVA_BACKEND", "PYTHON_BACKEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:06' WHERE question_items.id = '87c4df39-5b5a-4e30-99b1-244f41ece7f4' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='[]', position_codes_json='[]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:06' WHERE question_items.id = '87c863b9-0b93-4a9e-a343-2a3c433e89ec' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["BACKEND"]', position_codes_json='["BACKEND_GENERAL"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:06' WHERE question_items.id = '87e01090-1150-4584-b22d-8c2169eafcba' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'd2a85a2a-0dc1-43a0-b6ff-9273939bda22' AS anon_1, '87e90193-778a-42f7-8bdb-917311c62b1a' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:05.779446' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '87e90193-778a-42f7-8bdb-917311c62b1a' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:06' WHERE question_items.id = '87e90193-778a-42f7-8bdb-917311c62b1a' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["AI", "BACKEND", "CPP", "FRONTEND"]', position_codes_json='["AI_ALGORITHM", "BACKEND_GENERAL", "CPP_ENGINEER", "FRONTEND", "GO_BACKEND", "JAVA_BACKEND", "PYTHON_BACKEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:06' WHERE question_items.id = '8888d59b-959e-42ab-af75-5f97a4e76c8c' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'df851562-591f-46ed-a230-bb07c7eed692' AS anon_1, '88a27c86-67c5-4c0d-bfc4-bff927b9678e' AS anon_2, '0e88af15-4e59-5aaa-84ef-558cf4d72734' AS anon_3, '2026-11-22 15:17:05.802476' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '88a27c86-67c5-4c0d-bfc4-bff927b9678e' AND question_items.review_status = 'PENDING');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '47be920c-ceb3-4d0a-84a6-d097176cd5ad' AS anon_1, '88a27c86-67c5-4c0d-bfc4-bff927b9678e' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:05.804153' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '88a27c86-67c5-4c0d-bfc4-bff927b9678e' AND question_items.review_status = 'PENDING');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '01cb0bd4-ea1f-48c3-b4a4-55bb6248549d' AS anon_1, '88a27c86-67c5-4c0d-bfc4-bff927b9678e' AS anon_2, '7dec245e-91d0-5f74-8a12-db0379bda1d6' AS anon_3, '2026-11-22 15:17:05.806406' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '88a27c86-67c5-4c0d-bfc4-bff927b9678e' AND question_items.review_status = 'PENDING');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '5ad60c88-dd34-461a-a369-15eec75448ab' AS anon_1, '88a27c86-67c5-4c0d-bfc4-bff927b9678e' AS anon_2, '8dde78bf-424f-5074-9db7-cec505a44c4e' AS anon_3, '2026-11-22 15:17:05.808588' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '88a27c86-67c5-4c0d-bfc4-bff927b9678e' AND question_items.review_status = 'PENDING');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '92dc1a80-3bbc-4880-b3f5-8d855b932bd2' AS anon_1, '88a27c86-67c5-4c0d-bfc4-bff927b9678e' AS anon_2, 'b970aef4-1e72-5951-a001-b3d3c5f2be82' AS anon_3, '2026-11-22 15:17:05.810546' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '88a27c86-67c5-4c0d-bfc4-bff927b9678e' AND question_items.review_status = 'PENDING');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'dc942f07-1200-433c-aeb3-23e4c7db55fb' AS anon_1, '88a27c86-67c5-4c0d-bfc4-bff927b9678e' AS anon_2, 'df38f9b4-503f-5f1b-a715-8f5755730b3f' AS anon_3, '2026-11-22 15:17:05.813757' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '88a27c86-67c5-4c0d-bfc4-bff927b9678e' AND question_items.review_status = 'PENDING');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '5e7a89b6-2450-48c2-801c-f07322ba8dc3' AS anon_1, '88a27c86-67c5-4c0d-bfc4-bff927b9678e' AS anon_2, 'f3fa9bba-ecc7-507a-81d5-540919153af6' AS anon_3, '2026-11-22 15:17:05.815831' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '88a27c86-67c5-4c0d-bfc4-bff927b9678e' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["BACKEND", "CPP", "FRONTEND", "SRE"]', position_codes_json='["BACKEND_GENERAL", "CPP_ENGINEER", "FRONTEND", "GO_BACKEND", "JAVA_BACKEND", "PYTHON_BACKEND", "SRE"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:06' WHERE question_items.id = '88a27c86-67c5-4c0d-bfc4-bff927b9678e' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["AI"]', position_codes_json='["AI_APPLICATION"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:06' WHERE question_items.id = '88ee3ecc-05bd-401b-aec6-f9b3050a6274' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '4be84160-e521-486a-affe-f576563f73f4' AS anon_1, '88ff23ac-1a29-4a97-bb16-baafa5c0c3ea' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:05.850671' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '88ff23ac-1a29-4a97-bb16-baafa5c0c3ea' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:06' WHERE question_items.id = '88ff23ac-1a29-4a97-bb16-baafa5c0c3ea' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["BACKEND"]', position_codes_json='["JAVA_BACKEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:06' WHERE question_items.id = '89199013-b816-43fd-b65f-70afa733143d' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["BACKEND"]', position_codes_json='["JAVA_BACKEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:06' WHERE question_items.id = '89f7bc02-3bff-46c3-8131-4e6de0e987a4' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["AI"]', position_codes_json='["AI_APPLICATION"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:06' WHERE question_items.id = '8a6f5e22-2dc3-43cb-9c02-b927fb572c97' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '10dec143-043d-41d0-a627-d0149dcaf0e6' AS anon_1, '8ae26dea-62a5-4739-a9da-4f56c64fce6b' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:05.887084' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '8ae26dea-62a5-4739-a9da-4f56c64fce6b' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:06' WHERE question_items.id = '8ae26dea-62a5-4739-a9da-4f56c64fce6b' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'ff708eca-490d-49b1-8f9b-86974bac6dca' AS anon_1, '8af9fa19-c5f1-4e94-876a-4cbf9e7795fe' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:05.903408' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '8af9fa19-c5f1-4e94-876a-4cbf9e7795fe' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:06' WHERE question_items.id = '8af9fa19-c5f1-4e94-876a-4cbf9e7795fe' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '30721f2e-be1d-42d3-8565-36cab0cb24d0' AS anon_1, '8b45d76a-0644-4da2-83ad-3d86532db859' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:05.918637' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '8b45d76a-0644-4da2-83ad-3d86532db859' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:06' WHERE question_items.id = '8b45d76a-0644-4da2-83ad-3d86532db859' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='[]', position_codes_json='[]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:06' WHERE question_items.id = '8bb3dd27-373e-432e-b47a-4aa2ce5ce9f7' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["AI"]', position_codes_json='["AI_APPLICATION"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:06' WHERE question_items.id = '8c0cb567-1135-4cad-845f-bbaacfbaba4d' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'f8482ace-a447-4ff9-a776-edf865149d37' AS anon_1, '8c1b6cb5-deb1-44d4-a146-cc8d0c41807a' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:05.954719' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '8c1b6cb5-deb1-44d4-a146-cc8d0c41807a' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:06' WHERE question_items.id = '8c1b6cb5-deb1-44d4-a146-cc8d0c41807a' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='[]', position_codes_json='[]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:06' WHERE question_items.id = '8ccadaad-811d-4201-ad42-b5d3f4a57629' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '2ce90525-79de-45ef-9c61-dfd73b421b49' AS anon_1, '8ce971cb-3588-4883-bb76-ee092efdf80b' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:05.983414' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '8ce971cb-3588-4883-bb76-ee092efdf80b' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:06' WHERE question_items.id = '8ce971cb-3588-4883-bb76-ee092efdf80b' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '69014bff-ea53-4aa5-9c84-cb072257c7e9' AS anon_1, '8d344069-9e52-484f-8b3f-b548df141dcd' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:05.999457' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '8d344069-9e52-484f-8b3f-b548df141dcd' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:06' WHERE question_items.id = '8d344069-9e52-484f-8b3f-b548df141dcd' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '6ba2da28-f8d0-400c-a898-67780e652f35' AS anon_1, '8db99f90-f286-49e8-81fd-5de983cdb4a6' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:06.016592' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '8db99f90-f286-49e8-81fd-5de983cdb4a6' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:06' WHERE question_items.id = '8db99f90-f286-49e8-81fd-5de983cdb4a6' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '0de7117a-87e3-4719-a1b2-24fcffc50321' AS anon_1, '8e46168b-9399-469f-85f5-12f628a34f51' AS anon_2, 'cbe28a09-6d23-5d8a-934e-389d00e0a2fe' AS anon_3, '2026-11-22 15:17:06.036325' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '8e46168b-9399-469f-85f5-12f628a34f51' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["TEST"]', position_codes_json='["TEST_ENGINEER"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:06' WHERE question_items.id = '8e46168b-9399-469f-85f5-12f628a34f51' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["AI"]', position_codes_json='["AI_APPLICATION"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:06' WHERE question_items.id = '8ec3717a-319a-4432-8656-d5a0d674f71c' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '86697482-16d4-44f8-ab02-806b21109cf4' AS anon_1, '8f095935-c967-4633-8605-2cb9198978e2' AS anon_2, '8dde78bf-424f-5074-9db7-cec505a44c4e' AS anon_3, '2026-11-22 15:17:06.063258' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '8f095935-c967-4633-8605-2cb9198978e2' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["BACKEND"]', position_codes_json='["JAVA_BACKEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:06' WHERE question_items.id = '8f095935-c967-4633-8605-2cb9198978e2' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["AI"]', position_codes_json='["AI_ALGORITHM"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:06' WHERE question_items.id = '8f3659b8-7692-415b-a48d-82e7a07c6ab8' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '431ebc30-4a4a-4eb2-aaff-b53f6a3cb6b5' AS anon_1, '8fd0ab11-732a-40c1-a641-ca5489341fa6' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:06.088354' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '8fd0ab11-732a-40c1-a641-ca5489341fa6' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:06' WHERE question_items.id = '8fd0ab11-732a-40c1-a641-ca5489341fa6' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '182eadfe-4faf-4db3-bce2-4bdac6a916c8' AS anon_1, '8fedaeab-e772-49a7-a7d1-46e2c982443f' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:06.113162' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '8fedaeab-e772-49a7-a7d1-46e2c982443f' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:06' WHERE question_items.id = '8fedaeab-e772-49a7-a7d1-46e2c982443f' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["AI"]', position_codes_json='["AI_ALGORITHM", "AI_APPLICATION"]', status='RESTRICTED', review_status='REJECTED', updated_at='2026-11-22 15:17:06' WHERE question_items.id = '8ff72341-e72e-447a-9d33-d93db7d1496e' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:06' WHERE question_items.id = '9009fad6-5004-4266-bf2d-af43d265e708' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["AI"]', position_codes_json='["AI_ALGORITHM"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:06' WHERE question_items.id = '90540d28-cb1a-4c15-a879-f3281d74293d' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='[]', position_codes_json='[]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:06' WHERE question_items.id = '90bde7b5-ea9d-41c0-856e-569965cbe3a3' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='[]', position_codes_json='[]', status='RESTRICTED', review_status='REJECTED', updated_at='2026-11-22 15:17:06' WHERE question_items.id = '91b8b5ce-0e1f-453b-a79a-a4f10e4e47ac' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["AI"]', position_codes_json='["AI_ALGORITHM", "AI_APPLICATION"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:06' WHERE question_items.id = '92005a37-8365-41ab-ab7d-7decbc80bde9' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["AI"]', position_codes_json='["AI_ALGORITHM", "AI_APPLICATION"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:06' WHERE question_items.id = '92b7bc2f-c4af-487a-a43a-f69b76cd7dfc' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '36d56a8a-900b-497a-857b-f25263498fd7' AS anon_1, '936e79b2-0e1d-4067-81ec-41e6a9f4d57e' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:06.190385' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '936e79b2-0e1d-4067-81ec-41e6a9f4d57e' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:06' WHERE question_items.id = '936e79b2-0e1d-4067-81ec-41e6a9f4d57e' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='[]', position_codes_json='[]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:06' WHERE question_items.id = '93b56e51-73d0-47a1-b938-ee069f4beaf9' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'cd19aef5-b647-4939-80d5-07f6f030bad5' AS anon_1, '941e8f3e-c2bd-47ce-8dec-653743a2d6bf' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:06.220468' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '941e8f3e-c2bd-47ce-8dec-653743a2d6bf' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:06' WHERE question_items.id = '941e8f3e-c2bd-47ce-8dec-653743a2d6bf' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["AI"]', position_codes_json='["AI_APPLICATION"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:06' WHERE question_items.id = '9430ba53-026f-49cf-a591-4287a7b7b2d3' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["AI"]', position_codes_json='["AI_ALGORITHM", "AI_APPLICATION"]', status='RESTRICTED', review_status='REJECTED', updated_at='2026-11-22 15:17:06' WHERE question_items.id = '94b20992-73a6-46ab-b488-bad263d8d510' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'e0b70b6c-ccf3-443a-b861-0f0456dc3060' AS anon_1, '94e3d4e3-c52b-409e-98d3-100af5b03e57' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:06.253705' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '94e3d4e3-c52b-409e-98d3-100af5b03e57' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:06' WHERE question_items.id = '94e3d4e3-c52b-409e-98d3-100af5b03e57' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'db27b4c0-f03a-4a5d-90aa-bb4d01b49608' AS anon_1, '956076ce-0f69-43f2-bfa4-d066d25712ff' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:06.269980' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '956076ce-0f69-43f2-bfa4-d066d25712ff' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:06' WHERE question_items.id = '956076ce-0f69-43f2-bfa4-d066d25712ff' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'fb075939-e780-4442-a266-bb1da502bd0c' AS anon_1, '956dd909-3120-4446-b65d-42f66102cc2c' AS anon_2, 'cbe28a09-6d23-5d8a-934e-389d00e0a2fe' AS anon_3, '2026-11-22 15:17:06.285786' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '956dd909-3120-4446-b65d-42f66102cc2c' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["TEST"]', position_codes_json='["TEST_ENGINEER"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:06' WHERE question_items.id = '956dd909-3120-4446-b65d-42f66102cc2c' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='[]', position_codes_json='[]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:06' WHERE question_items.id = '958698c4-5968-4e5a-9170-b34902665195' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '9a9e165e-ee86-4e9d-a99e-f7451093dd64' AS anon_1, '959c5947-98f4-497a-9312-88fef2446d50' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:06.315200' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '959c5947-98f4-497a-9312-88fef2446d50' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:06' WHERE question_items.id = '959c5947-98f4-497a-9312-88fef2446d50' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '087df2bc-8a48-4fdc-9c91-7f8067b2d4a3' AS anon_1, '95d7bbdc-0b41-4232-ab79-f0cf9c24f7fe' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:06.332199' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '95d7bbdc-0b41-4232-ab79-f0cf9c24f7fe' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:06' WHERE question_items.id = '95d7bbdc-0b41-4232-ab79-f0cf9c24f7fe' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'f00cc1b8-fb56-4fb4-b951-c546ff568be3' AS anon_1, '9712019d-5690-49a3-8dd7-b21bb9d14658' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:06.347971' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '9712019d-5690-49a3-8dd7-b21bb9d14658' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:06' WHERE question_items.id = '9712019d-5690-49a3-8dd7-b21bb9d14658' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '0b65e266-e763-44d7-8205-dedb7427362b' AS anon_1, '971a1b53-46f8-4e8c-9283-519fd830eebd' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:06.374986' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '971a1b53-46f8-4e8c-9283-519fd830eebd' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:06' WHERE question_items.id = '971a1b53-46f8-4e8c-9283-519fd830eebd' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '6f6c010f-7362-4d8c-a579-da94400e3785' AS anon_1, '9720241d-213c-4aa1-891d-20c914b211a8' AS anon_2, '0e88af15-4e59-5aaa-84ef-558cf4d72734' AS anon_3, '2026-11-22 15:17:06.391249' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '9720241d-213c-4aa1-891d-20c914b211a8' AND question_items.review_status = 'PENDING');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '360803e1-1913-41ac-9a3e-46c2cb6c4b5b' AS anon_1, '9720241d-213c-4aa1-891d-20c914b211a8' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:06.393855' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '9720241d-213c-4aa1-891d-20c914b211a8' AND question_items.review_status = 'PENDING');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '9075f868-bc2d-4f1f-88b3-f704ab5da543' AS anon_1, '9720241d-213c-4aa1-891d-20c914b211a8' AS anon_2, '7dec245e-91d0-5f74-8a12-db0379bda1d6' AS anon_3, '2026-11-22 15:17:06.395757' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '9720241d-213c-4aa1-891d-20c914b211a8' AND question_items.review_status = 'PENDING');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '3531c029-e2d1-477e-ac43-04da12763f6d' AS anon_1, '9720241d-213c-4aa1-891d-20c914b211a8' AS anon_2, '8dde78bf-424f-5074-9db7-cec505a44c4e' AS anon_3, '2026-11-22 15:17:06.398109' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '9720241d-213c-4aa1-891d-20c914b211a8' AND question_items.review_status = 'PENDING');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'fadb1925-2683-4287-abcb-5cd535c5a05d' AS anon_1, '9720241d-213c-4aa1-891d-20c914b211a8' AS anon_2, 'b970aef4-1e72-5951-a001-b3d3c5f2be82' AS anon_3, '2026-11-22 15:17:06.399931' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '9720241d-213c-4aa1-891d-20c914b211a8' AND question_items.review_status = 'PENDING');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'd3067feb-9301-4cac-bac8-2468eab6edbb' AS anon_1, '9720241d-213c-4aa1-891d-20c914b211a8' AS anon_2, 'df38f9b4-503f-5f1b-a715-8f5755730b3f' AS anon_3, '2026-11-22 15:17:06.401633' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '9720241d-213c-4aa1-891d-20c914b211a8' AND question_items.review_status = 'PENDING');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'e72a5fc8-0f9f-4bdb-88dc-840594d48764' AS anon_1, '9720241d-213c-4aa1-891d-20c914b211a8' AS anon_2, 'f3fa9bba-ecc7-507a-81d5-540919153af6' AS anon_3, '2026-11-22 15:17:06.403849' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '9720241d-213c-4aa1-891d-20c914b211a8' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["BACKEND", "CPP", "FRONTEND", "SRE"]', position_codes_json='["BACKEND_GENERAL", "CPP_ENGINEER", "FRONTEND", "GO_BACKEND", "JAVA_BACKEND", "PYTHON_BACKEND", "SRE"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:06' WHERE question_items.id = '9720241d-213c-4aa1-891d-20c914b211a8' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["AI", "BACKEND", "CPP", "FRONTEND"]', position_codes_json='["AI_ALGORITHM", "BACKEND_GENERAL", "CPP_ENGINEER", "FRONTEND", "GO_BACKEND", "JAVA_BACKEND", "PYTHON_BACKEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:06' WHERE question_items.id = '97dc0bd7-b4ac-42e3-8960-daaf757747aa' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["AI"]', position_codes_json='["AI_APPLICATION"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:06' WHERE question_items.id = '98087685-aaef-40dd-ba47-dd1e14a2c164' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '91af3973-77b6-4c4f-86ca-27a56e7623f8' AS anon_1, '9837d234-dbd1-4c1c-931a-273d0a31b9e0' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:06.446605' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '9837d234-dbd1-4c1c-931a-273d0a31b9e0' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:06' WHERE question_items.id = '9837d234-dbd1-4c1c-931a-273d0a31b9e0' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '83c4bd06-dc30-4e89-b6e8-549f32352d2d' AS anon_1, '987d09ec-53a8-4f2c-8147-77396c57f487' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:06.462952' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '987d09ec-53a8-4f2c-8147-77396c57f487' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:06' WHERE question_items.id = '987d09ec-53a8-4f2c-8147-77396c57f487' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:06' WHERE question_items.id = '9a59d8e3-ceaa-4b70-a990-9503a599cccf' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:06' WHERE question_items.id = '9ab0db3e-e7e9-4947-9a20-0c4210da877b' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '57b51bfc-0c12-420b-b4a1-fbda997db21d' AS anon_1, '9ae000c5-4020-4c92-96d7-073050ea8570' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:06.497505' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '9ae000c5-4020-4c92-96d7-073050ea8570' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:07' WHERE question_items.id = '9ae000c5-4020-4c92-96d7-073050ea8570' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'a6b03de5-e69f-47e4-878b-c08e45c30e3a' AS anon_1, '9b94ee3e-db35-419e-93bc-007476ab4cce' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:06.513615' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '9b94ee3e-db35-419e-93bc-007476ab4cce' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:07' WHERE question_items.id = '9b94ee3e-db35-419e-93bc-007476ab4cce' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["AI"]', position_codes_json='["AI_ALGORITHM"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:07' WHERE question_items.id = '9d0bbbd8-4a88-4f4f-a25f-254b43d47e1e' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='[]', position_codes_json='[]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:07' WHERE question_items.id = '9d1a99fc-506d-4c28-9663-150f13ccb133' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'e73080e6-765d-468e-95c4-024e52b286b8' AS anon_1, '9de7afdb-42e5-4706-94ec-72aa2c29d810' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:06.551059' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '9de7afdb-42e5-4706-94ec-72aa2c29d810' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:07' WHERE question_items.id = '9de7afdb-42e5-4706-94ec-72aa2c29d810' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["BACKEND"]', position_codes_json='["BACKEND_GENERAL"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:07' WHERE question_items.id = '9e04d3b1-078c-411b-bf2d-bbf686f42e9c' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'ac6cdaec-1660-4ef5-8c7d-7c7c35647e21' AS anon_1, '9e5b3e77-95e2-4842-a51e-55b837803834' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:06.575485' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '9e5b3e77-95e2-4842-a51e-55b837803834' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:07' WHERE question_items.id = '9e5b3e77-95e2-4842-a51e-55b837803834' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='[]', position_codes_json='[]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:07' WHERE question_items.id = '9ee4f89b-a6e8-484e-b89d-b579227baaa2' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["AI"]', position_codes_json='["AI_ALGORITHM", "AI_APPLICATION"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:07' WHERE question_items.id = '9f5037ce-3992-41a3-a4a7-7f68eeebdbd4' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["BACKEND"]', position_codes_json='["BACKEND_GENERAL", "GO_BACKEND", "JAVA_BACKEND", "PYTHON_BACKEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:07' WHERE question_items.id = '9f66f096-8320-4b02-9a2e-0c8b97770ae3' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["CPP"]', position_codes_json='["CPP_ENGINEER"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:07' WHERE question_items.id = '9fb3b35a-b4ae-4af1-ae38-a01275e1c077' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '34f1f5b4-512c-4cce-9bcb-384e0d1fa7de' AS anon_1, 'a0239c53-e3ad-48c2-a008-842ad0d9dced' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:06.630175' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'a0239c53-e3ad-48c2-a008-842ad0d9dced' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:07' WHERE question_items.id = 'a0239c53-e3ad-48c2-a008-842ad0d9dced' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '8b69c4a7-5ce3-4c8f-b2a1-77d4079ecc10' AS anon_1, 'a06c8d14-c877-40a0-90d6-872ef65e341d' AS anon_2, 'cbe28a09-6d23-5d8a-934e-389d00e0a2fe' AS anon_3, '2026-11-22 15:17:06.650356' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'a06c8d14-c877-40a0-90d6-872ef65e341d' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["TEST"]', position_codes_json='["TEST_ENGINEER"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:07' WHERE question_items.id = 'a06c8d14-c877-40a0-90d6-872ef65e341d' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '478e3278-7320-4649-b96d-eb0b7d7a9a7c' AS anon_1, 'a088997f-1c04-4c51-964f-174e055f1f57' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:06.667655' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'a088997f-1c04-4c51-964f-174e055f1f57' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:07' WHERE question_items.id = 'a088997f-1c04-4c51-964f-174e055f1f57' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'db1de17a-2b36-47bd-a8d4-4a78886361b7' AS anon_1, 'a239bf6e-9ba7-4fc7-a1b8-3e1757c3a7f6' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:06.684464' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'a239bf6e-9ba7-4fc7-a1b8-3e1757c3a7f6' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:07' WHERE question_items.id = 'a239bf6e-9ba7-4fc7-a1b8-3e1757c3a7f6' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["AI"]', position_codes_json='["AI_APPLICATION"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:07' WHERE question_items.id = 'a272efb6-29a6-4bd8-8421-f2045caf2042' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:07' WHERE question_items.id = 'a2b979cb-29dd-4bcc-a415-53c26b2a5b95' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["AI", "BACKEND", "CPP", "FRONTEND"]', position_codes_json='["AI_ALGORITHM", "BACKEND_GENERAL", "CPP_ENGINEER", "FRONTEND", "GO_BACKEND", "JAVA_BACKEND", "PYTHON_BACKEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:07' WHERE question_items.id = 'a2e8d33b-adae-453f-b148-c9fe2553a624' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["AI"]', position_codes_json='["AI_APPLICATION"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:07' WHERE question_items.id = 'a2eabf5f-1450-4a22-badb-02767c77d38a' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'cc66b84d-863f-4a27-b526-edf8cacfabfd' AS anon_1, 'a39570b3-23b9-4a55-91c5-fb517e815eee' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:06.731699' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'a39570b3-23b9-4a55-91c5-fb517e815eee' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:07' WHERE question_items.id = 'a39570b3-23b9-4a55-91c5-fb517e815eee' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'ef6e9170-14c7-41d1-8661-22afaf109618' AS anon_1, 'a4f02aa9-66ab-4d99-bc49-d12a3b08a28d' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:06.747546' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'a4f02aa9-66ab-4d99-bc49-d12a3b08a28d' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:07' WHERE question_items.id = 'a4f02aa9-66ab-4d99-bc49-d12a3b08a28d' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'cd5031f5-61d2-4da7-a154-4c9b23e09bb9' AS anon_1, 'a592f4a2-71c8-4385-a109-51cb0d03c6b0' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:06.763633' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'a592f4a2-71c8-4385-a109-51cb0d03c6b0' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:07' WHERE question_items.id = 'a592f4a2-71c8-4385-a109-51cb0d03c6b0' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["AI"]', position_codes_json='["AI_ALGORITHM", "AI_APPLICATION"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:07' WHERE question_items.id = 'a65e0617-ff7d-412b-959a-f9ca45b28fc7' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["GENERAL"]', position_codes_json='["GENERAL"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:07' WHERE question_items.id = 'a681572c-7a60-458c-9752-7f47da2238ff' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='[]', position_codes_json='[]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:07' WHERE question_items.id = 'a68fc892-49da-4486-b4db-36212f8a675e' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '930f6e55-83fa-4caa-9655-16181e2ea254' AS anon_1, 'a6f26419-678c-4a72-b452-6111bfda9c74' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:06.805460' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'a6f26419-678c-4a72-b452-6111bfda9c74' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:07' WHERE question_items.id = 'a6f26419-678c-4a72-b452-6111bfda9c74' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='[]', position_codes_json='[]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:07' WHERE question_items.id = 'a75347a1-e929-4ee2-8467-d1929361e3b4' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'dd8c97bb-f270-4d20-b763-1f85dd306c71' AS anon_1, 'a7b2f939-3047-4e2f-9418-82f45514971d' AS anon_2, '0e88af15-4e59-5aaa-84ef-558cf4d72734' AS anon_3, '2026-11-22 15:17:06.833811' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'a7b2f939-3047-4e2f-9418-82f45514971d' AND question_items.review_status = 'PENDING');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '475e8623-3735-4ddc-a865-8d29c48b736d' AS anon_1, 'a7b2f939-3047-4e2f-9418-82f45514971d' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:06.836031' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'a7b2f939-3047-4e2f-9418-82f45514971d' AND question_items.review_status = 'PENDING');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '4f57202a-64b3-408a-953b-a93524ed4571' AS anon_1, 'a7b2f939-3047-4e2f-9418-82f45514971d' AS anon_2, '7dec245e-91d0-5f74-8a12-db0379bda1d6' AS anon_3, '2026-11-22 15:17:06.837569' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'a7b2f939-3047-4e2f-9418-82f45514971d' AND question_items.review_status = 'PENDING');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '3cc06a49-f9d6-4aaa-8ac3-6f5d7aed90ba' AS anon_1, 'a7b2f939-3047-4e2f-9418-82f45514971d' AS anon_2, '8dde78bf-424f-5074-9db7-cec505a44c4e' AS anon_3, '2026-11-22 15:17:06.838979' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'a7b2f939-3047-4e2f-9418-82f45514971d' AND question_items.review_status = 'PENDING');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '202bf0de-e21d-4c9c-8027-c8d922977b68' AS anon_1, 'a7b2f939-3047-4e2f-9418-82f45514971d' AS anon_2, 'b970aef4-1e72-5951-a001-b3d3c5f2be82' AS anon_3, '2026-11-22 15:17:06.840883' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'a7b2f939-3047-4e2f-9418-82f45514971d' AND question_items.review_status = 'PENDING');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'fd297dde-8ee7-484e-a9a6-6507fddd98d6' AS anon_1, 'a7b2f939-3047-4e2f-9418-82f45514971d' AS anon_2, 'df38f9b4-503f-5f1b-a715-8f5755730b3f' AS anon_3, '2026-11-22 15:17:06.842690' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'a7b2f939-3047-4e2f-9418-82f45514971d' AND question_items.review_status = 'PENDING');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '1ea8a186-e3ae-41be-aa24-f7a2edf35556' AS anon_1, 'a7b2f939-3047-4e2f-9418-82f45514971d' AS anon_2, 'f3fa9bba-ecc7-507a-81d5-540919153af6' AS anon_3, '2026-11-22 15:17:06.844179' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'a7b2f939-3047-4e2f-9418-82f45514971d' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["BACKEND", "CPP", "FRONTEND", "SRE"]', position_codes_json='["BACKEND_GENERAL", "CPP_ENGINEER", "FRONTEND", "GO_BACKEND", "JAVA_BACKEND", "PYTHON_BACKEND", "SRE"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:07' WHERE question_items.id = 'a7b2f939-3047-4e2f-9418-82f45514971d' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='[]', position_codes_json='[]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:07' WHERE question_items.id = 'a7bdade4-6123-4251-9c1f-3d0f6b445ca1' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'c4abc7ea-16ef-40b3-88f6-b6da8ec0980f' AS anon_1, 'a8023d4c-abaf-41cf-a402-ce49143f873b' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:06.878562' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'a8023d4c-abaf-41cf-a402-ce49143f873b' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:07' WHERE question_items.id = 'a8023d4c-abaf-41cf-a402-ce49143f873b' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["AI"]', position_codes_json='["AI_ALGORITHM", "AI_APPLICATION"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:07' WHERE question_items.id = 'a947afde-f12d-468f-ac28-a30c887bedaf' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='[]', position_codes_json='[]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:07' WHERE question_items.id = 'a96d6637-d298-4804-8105-a8fa4b8bf9a6' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'f05b4c22-77fe-4329-8b06-f176d87459d3' AS anon_1, 'a97633cf-045f-4c81-8620-c7150c1609d9' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:06.912140' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'a97633cf-045f-4c81-8620-c7150c1609d9' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:07' WHERE question_items.id = 'a97633cf-045f-4c81-8620-c7150c1609d9' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:07' WHERE question_items.id = 'aa03ffa4-73b3-4154-93e8-853c5ec5170d' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '86f05df7-d378-4214-a40f-3c8081048ea1' AS anon_1, 'aa176d85-1e2d-4a5b-8ae1-86e225ba3408' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:06.934820' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'aa176d85-1e2d-4a5b-8ae1-86e225ba3408' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:07' WHERE question_items.id = 'aa176d85-1e2d-4a5b-8ae1-86e225ba3408' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='[]', position_codes_json='[]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:07' WHERE question_items.id = 'ab316a0f-af6c-48aa-92d8-d62ea594a493' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'ad2a6e33-a4e1-4f4f-8206-cf10c52bc13d' AS anon_1, 'abec6654-258a-4970-9b3d-739ee06ef5ce' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:06.963687' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'abec6654-258a-4970-9b3d-739ee06ef5ce' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:07' WHERE question_items.id = 'abec6654-258a-4970-9b3d-739ee06ef5ce' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'd70d2fc0-2cad-47ca-9485-85cad81510d7' AS anon_1, 'ac0f842e-8358-41af-881e-5fb8033d53ab' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:06.979737' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'ac0f842e-8358-41af-881e-5fb8033d53ab' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:07' WHERE question_items.id = 'ac0f842e-8358-41af-881e-5fb8033d53ab' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='[]', position_codes_json='[]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:07' WHERE question_items.id = 'ad26fc5b-50d4-4644-8953-42b4afae94a0' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["AI"]', position_codes_json='["AI_ALGORITHM", "AI_APPLICATION"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:07' WHERE question_items.id = 'ad35c28b-4a39-4875-8a55-e49ff4a7ed31' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '6a879367-d339-4bce-86e2-2ccae9603526' AS anon_1, 'ad91fb24-7a21-42ff-9825-048dd3dc9060' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:07.020649' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'ad91fb24-7a21-42ff-9825-048dd3dc9060' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:07' WHERE question_items.id = 'ad91fb24-7a21-42ff-9825-048dd3dc9060' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '81b9245a-9160-4bee-a8bb-b9f2b9a22869' AS anon_1, 'adaaea5e-c141-469a-9ea4-a5908c4880d2' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:07.035995' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'adaaea5e-c141-469a-9ea4-a5908c4880d2' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:07' WHERE question_items.id = 'adaaea5e-c141-469a-9ea4-a5908c4880d2' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='[]', position_codes_json='[]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:07' WHERE question_items.id = 'ae00faa4-027a-45f5-8622-0a312377fa87' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '6580d06d-029e-438c-a60b-ed442bc13a8b' AS anon_1, 'ae128357-9e61-4f31-9764-cf91af3154aa' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:07.065131' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'ae128357-9e61-4f31-9764-cf91af3154aa' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:07' WHERE question_items.id = 'ae128357-9e61-4f31-9764-cf91af3154aa' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'b21b2d22-6c2c-4743-bc74-765c78317297' AS anon_1, 'ae54c2da-295e-4eb1-ab28-c049de376800' AS anon_2, '648ec5b0-f733-5032-a263-6fd8b76c7638' AS anon_3, '2026-11-22 15:17:07.080625' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'ae54c2da-295e-4eb1-ab28-c049de376800' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["AI"]', position_codes_json='["AI_APPLICATION"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:07' WHERE question_items.id = 'ae54c2da-295e-4eb1-ab28-c049de376800' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'e4ebec2b-9b5a-4ce6-9350-c24b0947a21c' AS anon_1, 'ae864d75-85a5-427d-8449-db7d01efdebd' AS anon_2, 'cbe28a09-6d23-5d8a-934e-389d00e0a2fe' AS anon_3, '2026-11-22 15:17:07.098270' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'ae864d75-85a5-427d-8449-db7d01efdebd' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["TEST"]', position_codes_json='["TEST_ENGINEER"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:07' WHERE question_items.id = 'ae864d75-85a5-427d-8449-db7d01efdebd' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '05b086ab-a377-4aaa-831e-63c4decdde8c' AS anon_1, 'aec19706-7362-446b-9ef6-9c88aaf08c37' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:07.115185' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'aec19706-7362-446b-9ef6-9c88aaf08c37' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:07' WHERE question_items.id = 'aec19706-7362-446b-9ef6-9c88aaf08c37' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'ee824945-34d6-4c56-ab18-a2835a8dd3c9' AS anon_1, 'afac54be-65bd-4ecf-b6a0-df82a9c46ac5' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:07.133816' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'afac54be-65bd-4ecf-b6a0-df82a9c46ac5' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:07' WHERE question_items.id = 'afac54be-65bd-4ecf-b6a0-df82a9c46ac5' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["AI", "BACKEND", "CPP", "FRONTEND"]', position_codes_json='["AI_ALGORITHM", "BACKEND_GENERAL", "CPP_ENGINEER", "FRONTEND", "GO_BACKEND", "JAVA_BACKEND", "PYTHON_BACKEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:07' WHERE question_items.id = 'b01bcfa7-f059-41c4-a0f5-f2d9ec6f33c9' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='[]', position_codes_json='[]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:07' WHERE question_items.id = 'b0347962-2867-4945-9bbb-0da6fbcda402' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '5c749712-f3c3-4d62-bd5e-22e3f865ca3d' AS anon_1, 'b0731cc9-c0ef-4894-ba35-50b6c9695c12' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:07.167836' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'b0731cc9-c0ef-4894-ba35-50b6c9695c12' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:07' WHERE question_items.id = 'b0731cc9-c0ef-4894-ba35-50b6c9695c12' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["BACKEND", "FRONTEND"]', position_codes_json='["BACKEND_GENERAL", "FRONTEND", "GO_BACKEND", "JAVA_BACKEND", "PYTHON_BACKEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:07' WHERE question_items.id = 'b0ae6936-e9d6-4822-98ca-ef9803e559f7' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='[]', position_codes_json='[]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:07' WHERE question_items.id = 'b0d0152f-77fa-44fc-9f5f-500d662f1136' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["AI"]', position_codes_json='["AI_ALGORITHM", "AI_APPLICATION"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:07' WHERE question_items.id = 'b1010b44-3b4b-46c0-9d60-7cdc2907d2e2' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='[]', position_codes_json='[]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:07' WHERE question_items.id = 'b1c7c425-df4f-4b2f-929e-f3a1ba399bf4' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='[]', position_codes_json='[]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:07' WHERE question_items.id = 'b2aa2b41-8e96-4e12-887d-bed601226dc2' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:07' WHERE question_items.id = 'b322311c-24ca-43c1-8d5c-67baf7f1de37' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '184806cf-f09a-45ab-8368-7aeb1af5bb08' AS anon_1, 'b3866d76-cac2-48b0-b4d2-307216658b92' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:07.245433' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'b3866d76-cac2-48b0-b4d2-307216658b92' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:07' WHERE question_items.id = 'b3866d76-cac2-48b0-b4d2-307216658b92' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '09de3d1c-3a6f-4e67-8dbb-001c3af000f0' AS anon_1, 'b3b8b812-2593-4b69-8201-d48760f3d45b' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:07.260801' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'b3b8b812-2593-4b69-8201-d48760f3d45b' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:07' WHERE question_items.id = 'b3b8b812-2593-4b69-8201-d48760f3d45b' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:07' WHERE question_items.id = 'b4245449-9239-4f1d-a7cc-e758346810a2' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["AI"]', position_codes_json='["AI_APPLICATION"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:07' WHERE question_items.id = 'b4adcad4-9a8d-410c-9dfd-6e9490497d2a' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["AI", "BACKEND", "CPP", "FRONTEND"]', position_codes_json='["AI_ALGORITHM", "BACKEND_GENERAL", "CPP_ENGINEER", "FRONTEND", "GO_BACKEND", "JAVA_BACKEND", "PYTHON_BACKEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:07' WHERE question_items.id = 'b54a1281-2923-4efa-bc49-62573351eb9e' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["BACKEND", "SRE"]', position_codes_json='["BACKEND_GENERAL", "SRE"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:07' WHERE question_items.id = 'b57162fe-0b6a-4b12-a6e2-b8487b306679' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:07' WHERE question_items.id = 'b5d4aa0d-7495-4d60-a67b-c44d558157bf' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'd01ffe6e-c6a4-4585-ae53-b6c7040a85fa' AS anon_1, 'b5e1e3ed-5111-4f70-8139-0484090bf6e9' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:07.318581' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'b5e1e3ed-5111-4f70-8139-0484090bf6e9' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:07' WHERE question_items.id = 'b5e1e3ed-5111-4f70-8139-0484090bf6e9' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='[]', position_codes_json='[]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:07' WHERE question_items.id = 'b5f02e74-d693-4557-9759-5b2b00f41d60' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["AI", "BACKEND", "CPP", "FRONTEND"]', position_codes_json='["AI_ALGORITHM", "BACKEND_GENERAL", "CPP_ENGINEER", "FRONTEND", "GO_BACKEND", "JAVA_BACKEND", "PYTHON_BACKEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:07' WHERE question_items.id = 'b603c704-d647-458a-89c7-d69ed222d16e' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["AI"]', position_codes_json='["AI_ALGORITHM", "AI_APPLICATION"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:07' WHERE question_items.id = 'b6f1adea-01bb-47c0-82ae-39e4a6081494' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'a8adea2d-6aa6-484a-8f1b-59ae447f1f42' AS anon_1, 'b7dbfb75-14cc-46ee-aa07-95c8c4eb56d7' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:07.365325' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'b7dbfb75-14cc-46ee-aa07-95c8c4eb56d7' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:07' WHERE question_items.id = 'b7dbfb75-14cc-46ee-aa07-95c8c4eb56d7' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='[]', position_codes_json='[]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:07' WHERE question_items.id = 'b8ed877f-c9c6-4e50-8ae7-02f38046f991' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["AI"]', position_codes_json='["AI_APPLICATION"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:07' WHERE question_items.id = 'b9a68702-775d-49d5-abd8-b2a425f87422' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["AI", "BACKEND", "CPP", "FRONTEND"]', position_codes_json='["AI_ALGORITHM", "BACKEND_GENERAL", "CPP_ENGINEER", "FRONTEND", "GO_BACKEND", "JAVA_BACKEND", "PYTHON_BACKEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:07' WHERE question_items.id = 'b9dd31e7-e22b-40dc-a784-04b927a836d3' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '47b993ea-13dc-4100-8eaa-315de498d189' AS anon_1, 'b9fa6973-64fa-4fa6-91ec-ee0007fd0d41' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:07.410192' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'b9fa6973-64fa-4fa6-91ec-ee0007fd0d41' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:07' WHERE question_items.id = 'b9fa6973-64fa-4fa6-91ec-ee0007fd0d41' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '597c1585-a2cb-4296-bc7e-cfbcb62e26e0' AS anon_1, 'baf118d0-c58a-4985-abf5-b3f604d8b05d' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:07.426254' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'baf118d0-c58a-4985-abf5-b3f604d8b05d' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:07' WHERE question_items.id = 'baf118d0-c58a-4985-abf5-b3f604d8b05d' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["BACKEND"]', position_codes_json='["JAVA_BACKEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:07' WHERE question_items.id = 'bbc5ce16-573e-49af-b31f-8c333270449d' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'b0cb60b4-143e-42da-b166-51f72cad67a3' AS anon_1, 'bc854a68-2103-4988-98ad-6b5161b94b6a' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:07.450320' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'bc854a68-2103-4988-98ad-6b5161b94b6a' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:07' WHERE question_items.id = 'bc854a68-2103-4988-98ad-6b5161b94b6a' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:07' WHERE question_items.id = 'bc8fb641-d285-47f6-97be-671cc44afe00' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'fd710c0e-166d-42b2-88a4-05d029b4d3ac' AS anon_1, 'bdd5ec64-ecc6-4272-b534-cb7a52024304' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:07.475326' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'bdd5ec64-ecc6-4272-b534-cb7a52024304' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:07' WHERE question_items.id = 'bdd5ec64-ecc6-4272-b534-cb7a52024304' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["BACKEND"]', position_codes_json='["BACKEND_GENERAL", "GO_BACKEND", "JAVA_BACKEND", "PYTHON_BACKEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:07' WHERE question_items.id = 'be121a43-62c3-47d3-ade4-a88465942b0b' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '134a86f3-353d-4baa-922a-88029ef4983b' AS anon_1, 'be2c5787-efe5-409c-8655-3cdec3e2d27c' AS anon_2, '0e88af15-4e59-5aaa-84ef-558cf4d72734' AS anon_3, '2026-11-22 15:17:07.498775' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'be2c5787-efe5-409c-8655-3cdec3e2d27c' AND question_items.review_status = 'PENDING');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '79a06169-8c38-4fa0-89af-54276bb640c5' AS anon_1, 'be2c5787-efe5-409c-8655-3cdec3e2d27c' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:07.500659' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'be2c5787-efe5-409c-8655-3cdec3e2d27c' AND question_items.review_status = 'PENDING');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '60793865-d295-4c58-a5b4-7859bcba3c23' AS anon_1, 'be2c5787-efe5-409c-8655-3cdec3e2d27c' AS anon_2, '7dec245e-91d0-5f74-8a12-db0379bda1d6' AS anon_3, '2026-11-22 15:17:07.502572' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'be2c5787-efe5-409c-8655-3cdec3e2d27c' AND question_items.review_status = 'PENDING');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '48743a51-0f2c-4cbe-a769-048948a64ed1' AS anon_1, 'be2c5787-efe5-409c-8655-3cdec3e2d27c' AS anon_2, '8dde78bf-424f-5074-9db7-cec505a44c4e' AS anon_3, '2026-11-22 15:17:07.504329' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'be2c5787-efe5-409c-8655-3cdec3e2d27c' AND question_items.review_status = 'PENDING');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'd0c54ba5-986a-49cc-99a4-c4572151a662' AS anon_1, 'be2c5787-efe5-409c-8655-3cdec3e2d27c' AS anon_2, 'b970aef4-1e72-5951-a001-b3d3c5f2be82' AS anon_3, '2026-11-22 15:17:07.506654' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'be2c5787-efe5-409c-8655-3cdec3e2d27c' AND question_items.review_status = 'PENDING');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '53b5bfd1-5239-465b-b27c-10af3a6f43bc' AS anon_1, 'be2c5787-efe5-409c-8655-3cdec3e2d27c' AS anon_2, 'df38f9b4-503f-5f1b-a715-8f5755730b3f' AS anon_3, '2026-11-22 15:17:07.508596' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'be2c5787-efe5-409c-8655-3cdec3e2d27c' AND question_items.review_status = 'PENDING');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'd417ea48-3bf3-441d-b686-06314d4bf84c' AS anon_1, 'be2c5787-efe5-409c-8655-3cdec3e2d27c' AS anon_2, 'f3fa9bba-ecc7-507a-81d5-540919153af6' AS anon_3, '2026-11-22 15:17:07.510475' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'be2c5787-efe5-409c-8655-3cdec3e2d27c' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["BACKEND", "CPP", "FRONTEND", "SRE"]', position_codes_json='["BACKEND_GENERAL", "CPP_ENGINEER", "FRONTEND", "GO_BACKEND", "JAVA_BACKEND", "PYTHON_BACKEND", "SRE"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:08' WHERE question_items.id = 'be2c5787-efe5-409c-8655-3cdec3e2d27c' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '2f15620b-c728-4ed4-8a60-c8fbf182a30a' AS anon_1, 'be93b843-550a-46e5-82a5-ac2dd2c94705' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:07.537621' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'be93b843-550a-46e5-82a5-ac2dd2c94705' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:08' WHERE question_items.id = 'be93b843-550a-46e5-82a5-ac2dd2c94705' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["BACKEND", "FRONTEND"]', position_codes_json='["BACKEND_GENERAL", "FRONTEND", "GO_BACKEND", "JAVA_BACKEND", "PYTHON_BACKEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:08' WHERE question_items.id = 'bed1a3fb-c3d1-4e73-b209-34f2ec1bba7b' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='[]', position_codes_json='[]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:08' WHERE question_items.id = 'bef7b816-b08c-42bf-9bbf-b8f14795515a' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["AI"]', position_codes_json='["AI_ALGORITHM", "AI_APPLICATION"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:08' WHERE question_items.id = 'bf0ba084-4491-4153-8967-8b35c981b83d' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '692179dc-0e43-41fd-9ce6-94ae145aa23e' AS anon_1, 'bf176028-d725-40c5-b66c-6b0a50034ee7' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:07.581549' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'bf176028-d725-40c5-b66c-6b0a50034ee7' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:08' WHERE question_items.id = 'bf176028-d725-40c5-b66c-6b0a50034ee7' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='[]', position_codes_json='[]', status='RESTRICTED', review_status='REJECTED', updated_at='2026-11-22 15:17:08' WHERE question_items.id = 'bf2f9348-d5a4-4c57-ad0a-7decde138f60' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["AI"]', position_codes_json='["AI_APPLICATION"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:08' WHERE question_items.id = 'bf5b5df6-fd71-43ad-aa97-74357cca85b3' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'f8508acf-1d33-4811-bd37-bee628f15226' AS anon_1, 'c03222c3-515c-4ac1-a96f-444d58341351' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:07.612971' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'c03222c3-515c-4ac1-a96f-444d58341351' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:08' WHERE question_items.id = 'c03222c3-515c-4ac1-a96f-444d58341351' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["AI"]', position_codes_json='["AI_ALGORITHM"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:08' WHERE question_items.id = 'c07f270e-2872-4807-b100-ad7a2f7bd73a' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["BACKEND", "FRONTEND"]', position_codes_json='["BACKEND_GENERAL", "FRONTEND", "GO_BACKEND", "JAVA_BACKEND", "PYTHON_BACKEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:08' WHERE question_items.id = 'c09e933c-4182-4817-b12e-3c8d5ea5f1fb' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '2f7dbdc1-1d79-4510-9958-05b8c3dd8003' AS anon_1, 'c1374b06-cf30-4eff-9df9-bd61e48eb6df' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:07.651203' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'c1374b06-cf30-4eff-9df9-bd61e48eb6df' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:08' WHERE question_items.id = 'c1374b06-cf30-4eff-9df9-bd61e48eb6df' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'd1092c5b-2757-4feb-8f34-ed03ef3ba9bd' AS anon_1, 'c1c9b67d-078e-42e3-8cc3-2d1cf190012e' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:07.668277' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'c1c9b67d-078e-42e3-8cc3-2d1cf190012e' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:08' WHERE question_items.id = 'c1c9b67d-078e-42e3-8cc3-2d1cf190012e' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:08' WHERE question_items.id = 'c2d3b400-a80b-45a3-9fbc-77d9e5bd6358' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '79910a0b-18fa-47b6-b6c2-9071ec8c5d4e' AS anon_1, 'c2ff2074-618e-45ad-ad32-cbc3810f2d12' AS anon_2, 'cbe28a09-6d23-5d8a-934e-389d00e0a2fe' AS anon_3, '2026-11-22 15:17:07.694587' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'c2ff2074-618e-45ad-ad32-cbc3810f2d12' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["TEST"]', position_codes_json='["TEST_ENGINEER"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:08' WHERE question_items.id = 'c2ff2074-618e-45ad-ad32-cbc3810f2d12' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:08' WHERE question_items.id = 'c53d6f96-c1c4-4e49-a35a-69116da143e8' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["BACKEND"]', position_codes_json='["BACKEND_GENERAL", "GO_BACKEND", "JAVA_BACKEND", "PYTHON_BACKEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:08' WHERE question_items.id = 'c54d21bd-8390-4ceb-a619-ea681ebf608c' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '0e56dde0-5165-42b2-92f6-2f3576dfc516' AS anon_1, 'c58e976a-c53a-48fe-950e-31010fa9caca' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:07.726691' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'c58e976a-c53a-48fe-950e-31010fa9caca' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:08' WHERE question_items.id = 'c58e976a-c53a-48fe-950e-31010fa9caca' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '65ebedbd-7e7a-46d4-ad8d-46efb3f8a197' AS anon_1, 'c60aa7ea-9998-40da-9180-a0312922771a' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:07.744676' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'c60aa7ea-9998-40da-9180-a0312922771a' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:08' WHERE question_items.id = 'c60aa7ea-9998-40da-9180-a0312922771a' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:08' WHERE question_items.id = 'c6702aea-190a-48b3-9f09-7142b1c6c3ef' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'b8b79863-7af2-41c6-9f64-a280277842a2' AS anon_1, 'c723076c-1c29-4c84-b2ed-685a2b9e862e' AS anon_2, 'cbe28a09-6d23-5d8a-934e-389d00e0a2fe' AS anon_3, '2026-11-22 15:17:07.770432' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'c723076c-1c29-4c84-b2ed-685a2b9e862e' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["TEST"]', position_codes_json='["TEST_ENGINEER"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:08' WHERE question_items.id = 'c723076c-1c29-4c84-b2ed-685a2b9e862e' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='[]', position_codes_json='[]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:08' WHERE question_items.id = 'c7ae9b00-a1df-4fb7-9295-225af9251a0a' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["AI"]', position_codes_json='["AI_APPLICATION"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:08' WHERE question_items.id = 'c81ecec8-c884-48c8-9ca5-499204d306ca' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["AI"]', position_codes_json='["AI_ALGORITHM"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:08' WHERE question_items.id = 'c83589a2-f066-4943-886a-d30b799b63a0' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["BACKEND"]', position_codes_json='["JAVA_BACKEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:08' WHERE question_items.id = 'c8f37cc2-1f8b-484f-8bb3-bef10007da0d' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["BACKEND", "FRONTEND"]', position_codes_json='["BACKEND_GENERAL", "FRONTEND", "GO_BACKEND", "JAVA_BACKEND", "PYTHON_BACKEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:08' WHERE question_items.id = 'c8f9b61c-16d0-4d18-a816-02875353dc23' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["AI"]', position_codes_json='["AI_APPLICATION"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:08' WHERE question_items.id = 'ca4eaf58-1509-46c1-a274-6d36ab6d7fa1' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '6a7765f6-b02a-4172-a2d8-0ca25b907bf8' AS anon_1, 'cb69b828-1cb5-4fcc-aeee-b5a921ea23b7' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:07.837748' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'cb69b828-1cb5-4fcc-aeee-b5a921ea23b7' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:08' WHERE question_items.id = 'cb69b828-1cb5-4fcc-aeee-b5a921ea23b7' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["AI"]', position_codes_json='["AI_APPLICATION"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:08' WHERE question_items.id = 'cb73c224-68c8-4448-b490-b4a61292fa13' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["AI"]', position_codes_json='["AI_ALGORITHM"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:08' WHERE question_items.id = 'cc2b0ac8-de86-4b29-9748-8606ccd4e121' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '1dfb7ab7-6b1b-4990-9c4e-acb111ac6f10' AS anon_1, 'cc48e15d-ed07-4aaa-968a-5fd8415314ea' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:07.871251' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'cc48e15d-ed07-4aaa-968a-5fd8415314ea' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:08' WHERE question_items.id = 'cc48e15d-ed07-4aaa-968a-5fd8415314ea' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '9010222f-6eae-408a-ba87-4397d0c400fc' AS anon_1, 'cc4fc724-175f-4500-8c1a-d43bbdbf6780' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:07.887787' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'cc4fc724-175f-4500-8c1a-d43bbdbf6780' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:08' WHERE question_items.id = 'cc4fc724-175f-4500-8c1a-d43bbdbf6780' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '6fd11ef1-8db7-4841-81ac-2118125ff432' AS anon_1, 'cc5be531-ee5e-494c-b1ab-cf85635ec7f0' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:07.903760' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'cc5be531-ee5e-494c-b1ab-cf85635ec7f0' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:08' WHERE question_items.id = 'cc5be531-ee5e-494c-b1ab-cf85635ec7f0' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '294011eb-3a5c-46c9-abcc-6d6adff08747' AS anon_1, 'cd36232f-6e97-43d7-96c7-6884c7338966' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:07.920363' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'cd36232f-6e97-43d7-96c7-6884c7338966' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:08' WHERE question_items.id = 'cd36232f-6e97-43d7-96c7-6884c7338966' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["AI"]', position_codes_json='["AI_ALGORITHM", "AI_APPLICATION"]', status='RESTRICTED', review_status='REJECTED', updated_at='2026-11-22 15:17:08' WHERE question_items.id = 'cd4f561f-14d2-4836-9e9c-f5bd74260fba' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:08' WHERE question_items.id = 'cd8c3434-b346-4284-9e8b-a0158fa7e055' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='[]', position_codes_json='[]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:08' WHERE question_items.id = 'cdc24c90-6a58-4c40-9895-5953316f1853' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:08' WHERE question_items.id = 'ce7f28e0-4131-40d0-8c8f-1f1f909b7155' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'aa424622-90ee-455c-950e-61c65c67b6d2' AS anon_1, 'ce94e59b-c9ad-40f0-8607-8b1bf0702cb9' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:07.971524' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'ce94e59b-c9ad-40f0-8607-8b1bf0702cb9' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:08' WHERE question_items.id = 'ce94e59b-c9ad-40f0-8607-8b1bf0702cb9' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '4922778b-9196-4f1d-ab78-85d1b8323a70' AS anon_1, 'ceaff715-93a7-46a3-a747-16181441e27e' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:07.989415' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'ceaff715-93a7-46a3-a747-16181441e27e' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:08' WHERE question_items.id = 'ceaff715-93a7-46a3-a747-16181441e27e' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["AI"]', position_codes_json='["AI_APPLICATION"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:08' WHERE question_items.id = 'cf047518-0c47-4849-89c1-436e535e3b7d' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='[]', position_codes_json='[]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:08' WHERE question_items.id = 'cf0db767-b209-4ef0-a99c-93855f948b3d' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["AI"]', position_codes_json='["AI_ALGORITHM", "AI_APPLICATION"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:08' WHERE question_items.id = 'cf32ae65-2e6f-446a-b346-5764f9df1353' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '25db8f8a-0750-42b6-ab21-33a360888e5e' AS anon_1, 'd14e8651-f096-4a5c-9550-284ea2a43c90' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:08.036713' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'd14e8651-f096-4a5c-9550-284ea2a43c90' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:08' WHERE question_items.id = 'd14e8651-f096-4a5c-9550-284ea2a43c90' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '02200e47-869c-48f4-b0ac-f904def64ba3' AS anon_1, 'd19960f1-25a9-47e1-83f8-7fdada7561a2' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:08.055192' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'd19960f1-25a9-47e1-83f8-7fdada7561a2' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:08' WHERE question_items.id = 'd19960f1-25a9-47e1-83f8-7fdada7561a2' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'daaff1de-fab9-481d-bd95-f3145b8fb9d9' AS anon_1, 'd1f5dcd4-ee49-4713-9014-5379cc647faf' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:08.071267' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'd1f5dcd4-ee49-4713-9014-5379cc647faf' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:08' WHERE question_items.id = 'd1f5dcd4-ee49-4713-9014-5379cc647faf' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'a36b62bc-e63b-493a-ba50-7f948b185cf2' AS anon_1, 'd204c6c4-ab8d-4a8e-b752-f0394b1f3e76' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:08.085624' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'd204c6c4-ab8d-4a8e-b752-f0394b1f3e76' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:08' WHERE question_items.id = 'd204c6c4-ab8d-4a8e-b752-f0394b1f3e76' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '50a22d5b-0c35-4f9a-9eb5-d06504794286' AS anon_1, 'd215e797-4c4e-4297-ac86-31f445d6e1f9' AS anon_2, '0e88af15-4e59-5aaa-84ef-558cf4d72734' AS anon_3, '2026-11-22 15:17:08.102367' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'd215e797-4c4e-4297-ac86-31f445d6e1f9' AND question_items.review_status = 'PENDING');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '560ca7f5-ae44-4212-8e5e-1e8402abd353' AS anon_1, 'd215e797-4c4e-4297-ac86-31f445d6e1f9' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:08.104567' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'd215e797-4c4e-4297-ac86-31f445d6e1f9' AND question_items.review_status = 'PENDING');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '2ccbb076-509d-4482-a708-b8f99d640114' AS anon_1, 'd215e797-4c4e-4297-ac86-31f445d6e1f9' AS anon_2, '7dec245e-91d0-5f74-8a12-db0379bda1d6' AS anon_3, '2026-11-22 15:17:08.106522' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'd215e797-4c4e-4297-ac86-31f445d6e1f9' AND question_items.review_status = 'PENDING');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '5a65518e-d292-470e-a11b-1653c60ecb8e' AS anon_1, 'd215e797-4c4e-4297-ac86-31f445d6e1f9' AS anon_2, '8dde78bf-424f-5074-9db7-cec505a44c4e' AS anon_3, '2026-11-22 15:17:08.108618' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'd215e797-4c4e-4297-ac86-31f445d6e1f9' AND question_items.review_status = 'PENDING');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '62d93b1f-c2b2-4c07-93e8-518a69c25f53' AS anon_1, 'd215e797-4c4e-4297-ac86-31f445d6e1f9' AS anon_2, 'b970aef4-1e72-5951-a001-b3d3c5f2be82' AS anon_3, '2026-11-22 15:17:08.111032' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'd215e797-4c4e-4297-ac86-31f445d6e1f9' AND question_items.review_status = 'PENDING');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'fac0c1ca-2b14-40ba-841a-553a443394b8' AS anon_1, 'd215e797-4c4e-4297-ac86-31f445d6e1f9' AS anon_2, 'df38f9b4-503f-5f1b-a715-8f5755730b3f' AS anon_3, '2026-11-22 15:17:08.113384' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'd215e797-4c4e-4297-ac86-31f445d6e1f9' AND question_items.review_status = 'PENDING');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '71394aa0-7042-420c-b512-962355bee8c3' AS anon_1, 'd215e797-4c4e-4297-ac86-31f445d6e1f9' AS anon_2, 'f3fa9bba-ecc7-507a-81d5-540919153af6' AS anon_3, '2026-11-22 15:17:08.116617' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'd215e797-4c4e-4297-ac86-31f445d6e1f9' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["BACKEND", "CPP", "FRONTEND", "SRE"]', position_codes_json='["BACKEND_GENERAL", "CPP_ENGINEER", "FRONTEND", "GO_BACKEND", "JAVA_BACKEND", "PYTHON_BACKEND", "SRE"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:08' WHERE question_items.id = 'd215e797-4c4e-4297-ac86-31f445d6e1f9' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='[]', position_codes_json='[]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:08' WHERE question_items.id = 'd216f61b-54fa-4071-8f3e-5c6147fffe02' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["AI"]', position_codes_json='["AI_ALGORITHM"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:08' WHERE question_items.id = 'd27d679c-9780-45fa-8c2a-11c22da510ed' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '32d4e06c-1efb-4c51-9d6d-11100f67fc16' AS anon_1, 'd2b4b00a-6e97-4072-afc4-4680b7f5efe6' AS anon_2, '0e88af15-4e59-5aaa-84ef-558cf4d72734' AS anon_3, '2026-11-22 15:17:08.169553' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'd2b4b00a-6e97-4072-afc4-4680b7f5efe6' AND question_items.review_status = 'PENDING');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '488fcd24-5c96-4b37-8aec-ecb228e87461' AS anon_1, 'd2b4b00a-6e97-4072-afc4-4680b7f5efe6' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:08.171782' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'd2b4b00a-6e97-4072-afc4-4680b7f5efe6' AND question_items.review_status = 'PENDING');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '3fbd45b0-d5fe-4a99-b2e0-cc1fed8ecfdb' AS anon_1, 'd2b4b00a-6e97-4072-afc4-4680b7f5efe6' AS anon_2, '7dec245e-91d0-5f74-8a12-db0379bda1d6' AS anon_3, '2026-11-22 15:17:08.173430' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'd2b4b00a-6e97-4072-afc4-4680b7f5efe6' AND question_items.review_status = 'PENDING');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '853cb9c4-5634-47db-ae0b-66fe41af139a' AS anon_1, 'd2b4b00a-6e97-4072-afc4-4680b7f5efe6' AS anon_2, '8dde78bf-424f-5074-9db7-cec505a44c4e' AS anon_3, '2026-11-22 15:17:08.175168' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'd2b4b00a-6e97-4072-afc4-4680b7f5efe6' AND question_items.review_status = 'PENDING');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '91212e12-eb3d-41d0-be62-5b8c3d45d97c' AS anon_1, 'd2b4b00a-6e97-4072-afc4-4680b7f5efe6' AS anon_2, 'b970aef4-1e72-5951-a001-b3d3c5f2be82' AS anon_3, '2026-11-22 15:17:08.177444' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'd2b4b00a-6e97-4072-afc4-4680b7f5efe6' AND question_items.review_status = 'PENDING');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'ce1011a9-f7c1-497b-b67e-4cc7e97107bb' AS anon_1, 'd2b4b00a-6e97-4072-afc4-4680b7f5efe6' AS anon_2, 'df38f9b4-503f-5f1b-a715-8f5755730b3f' AS anon_3, '2026-11-22 15:17:08.179473' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'd2b4b00a-6e97-4072-afc4-4680b7f5efe6' AND question_items.review_status = 'PENDING');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'c2881e6f-cb62-437b-a3da-fd286c16ab71' AS anon_1, 'd2b4b00a-6e97-4072-afc4-4680b7f5efe6' AS anon_2, 'f3fa9bba-ecc7-507a-81d5-540919153af6' AS anon_3, '2026-11-22 15:17:08.181180' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'd2b4b00a-6e97-4072-afc4-4680b7f5efe6' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["BACKEND", "CPP", "FRONTEND", "SRE"]', position_codes_json='["BACKEND_GENERAL", "CPP_ENGINEER", "FRONTEND", "GO_BACKEND", "JAVA_BACKEND", "PYTHON_BACKEND", "SRE"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:08' WHERE question_items.id = 'd2b4b00a-6e97-4072-afc4-4680b7f5efe6' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["BACKEND"]', position_codes_json='["BACKEND_GENERAL", "GO_BACKEND", "JAVA_BACKEND", "PYTHON_BACKEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:08' WHERE question_items.id = 'd3830d2d-816d-4f9a-9fe9-29677bedf1eb' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='[]', position_codes_json='[]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:08' WHERE question_items.id = 'd3f39bad-9ade-4a49-b512-2436dbaef7c7' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '13e3a91b-7d4d-4bbf-92b6-c185db933762' AS anon_1, 'd3fbfdd2-6800-4d96-a3b3-aef412a8b94c' AS anon_2, '648ec5b0-f733-5032-a263-6fd8b76c7638' AS anon_3, '2026-11-22 15:17:08.226231' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'd3fbfdd2-6800-4d96-a3b3-aef412a8b94c' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["AI"]', position_codes_json='["AI_APPLICATION"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:08' WHERE question_items.id = 'd3fbfdd2-6800-4d96-a3b3-aef412a8b94c' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'ea0fb9fe-e377-4d59-be0b-f69ae6bd60a2' AS anon_1, 'd4926830-feb8-4db5-93d6-518a22065b3d' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:08.242595' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'd4926830-feb8-4db5-93d6-518a22065b3d' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:08' WHERE question_items.id = 'd4926830-feb8-4db5-93d6-518a22065b3d' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["AI"]', position_codes_json='["AI_ALGORITHM", "AI_APPLICATION"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:08' WHERE question_items.id = 'd4bacccd-d1e3-432e-be38-c81116e5d084' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["BACKEND"]', position_codes_json='["BACKEND_GENERAL", "GO_BACKEND", "JAVA_BACKEND", "PYTHON_BACKEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:08' WHERE question_items.id = 'd4be2020-f93a-4c17-b171-c1a33692052c' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='[]', position_codes_json='[]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:08' WHERE question_items.id = 'd4fd301b-fb4b-4d0a-8ec6-fb199f289559' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='[]', position_codes_json='[]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:08' WHERE question_items.id = 'd50cdfac-c2b6-4af3-bc10-ca9f29ee684d' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'a79205bb-399f-4a08-a66d-36945879d828' AS anon_1, 'd538e12f-db3b-49c9-a8e9-1818625bd8e1' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:08.330280' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'd538e12f-db3b-49c9-a8e9-1818625bd8e1' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:08' WHERE question_items.id = 'd538e12f-db3b-49c9-a8e9-1818625bd8e1' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '36f81dca-740b-43ab-abfd-0ce0586e8d75' AS anon_1, 'd53c7a9e-609d-4f4d-8a48-fb2fe5162560' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:08.347444' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'd53c7a9e-609d-4f4d-8a48-fb2fe5162560' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:08' WHERE question_items.id = 'd53c7a9e-609d-4f4d-8a48-fb2fe5162560' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:08' WHERE question_items.id = 'd5d6add4-9d81-42a6-9383-f957670865fb' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["AI"]', position_codes_json='["AI_APPLICATION"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:08' WHERE question_items.id = 'd67ec454-df88-4a33-907f-eb2358af6fdf' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["GENERAL"]', position_codes_json='["GENERAL"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:08' WHERE question_items.id = 'd688fda5-5db2-4d26-b059-8e973eb4f013' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '8fd4bb26-5c06-47c1-9c1b-3634f49fe0d3' AS anon_1, 'd69877e8-a1f3-45f0-8ece-ad78bd8e7dbe' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:08.389827' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'd69877e8-a1f3-45f0-8ece-ad78bd8e7dbe' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:08' WHERE question_items.id = 'd69877e8-a1f3-45f0-8ece-ad78bd8e7dbe' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'c6243fc0-f9cf-437e-b2ec-8eaf29555e29' AS anon_1, 'd6af99f4-57f7-4cc9-9e0e-a4a69916854e' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:08.405872' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'd6af99f4-57f7-4cc9-9e0e-a4a69916854e' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:08' WHERE question_items.id = 'd6af99f4-57f7-4cc9-9e0e-a4a69916854e' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["AI"]', position_codes_json='["AI_ALGORITHM", "AI_APPLICATION"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:08' WHERE question_items.id = 'd6c26635-d826-4d11-ba80-c4277a76e286' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='[]', position_codes_json='[]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:08' WHERE question_items.id = 'd7f25a20-31ff-445f-8bad-9051d1651c3e' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='[]', position_codes_json='[]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:08' WHERE question_items.id = 'da2fbcda-ef81-4e96-973d-457280b218ca' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:08' WHERE question_items.id = 'da4e5dd0-5547-49d2-8cc1-393508a78173' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:08' WHERE question_items.id = 'daf2d412-fe1d-4eb0-91a7-4577d6770fe6' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='[]', position_codes_json='[]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:08' WHERE question_items.id = 'daf34392-7049-4aa2-a004-20bdb677f6af' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='[]', position_codes_json='[]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:08' WHERE question_items.id = 'db0f1fa8-2f63-4d78-a782-b649519486fd' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '6ae46c30-c1e2-477c-b340-aac92c415537' AS anon_1, 'db71af4a-aaf1-432f-bc55-178d38bd8ae2' AS anon_2, '0e88af15-4e59-5aaa-84ef-558cf4d72734' AS anon_3, '2026-11-22 15:17:08.495222' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'db71af4a-aaf1-432f-bc55-178d38bd8ae2' AND question_items.review_status = 'PENDING');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '0de7c6b9-c614-4283-a1ed-210c769cff86' AS anon_1, 'db71af4a-aaf1-432f-bc55-178d38bd8ae2' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:08.497337' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'db71af4a-aaf1-432f-bc55-178d38bd8ae2' AND question_items.review_status = 'PENDING');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '77d2b27d-9d6c-4cae-80b2-f4b3d0564256' AS anon_1, 'db71af4a-aaf1-432f-bc55-178d38bd8ae2' AS anon_2, '7dec245e-91d0-5f74-8a12-db0379bda1d6' AS anon_3, '2026-11-22 15:17:08.499457' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'db71af4a-aaf1-432f-bc55-178d38bd8ae2' AND question_items.review_status = 'PENDING');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '04ca939b-7859-47ef-8ec2-337d9e320618' AS anon_1, 'db71af4a-aaf1-432f-bc55-178d38bd8ae2' AS anon_2, '8dde78bf-424f-5074-9db7-cec505a44c4e' AS anon_3, '2026-11-22 15:17:08.501361' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'db71af4a-aaf1-432f-bc55-178d38bd8ae2' AND question_items.review_status = 'PENDING');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '98ad284d-d898-46e0-a4ee-ce35d03d92a2' AS anon_1, 'db71af4a-aaf1-432f-bc55-178d38bd8ae2' AS anon_2, 'b970aef4-1e72-5951-a001-b3d3c5f2be82' AS anon_3, '2026-11-22 15:17:08.503581' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'db71af4a-aaf1-432f-bc55-178d38bd8ae2' AND question_items.review_status = 'PENDING');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'fa56b7bf-c872-45ec-bc9b-ce9206b3462e' AS anon_1, 'db71af4a-aaf1-432f-bc55-178d38bd8ae2' AS anon_2, 'df38f9b4-503f-5f1b-a715-8f5755730b3f' AS anon_3, '2026-11-22 15:17:08.505687' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'db71af4a-aaf1-432f-bc55-178d38bd8ae2' AND question_items.review_status = 'PENDING');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'dd1e1ae0-b039-4b4f-959d-a28cade7ef85' AS anon_1, 'db71af4a-aaf1-432f-bc55-178d38bd8ae2' AS anon_2, 'f3fa9bba-ecc7-507a-81d5-540919153af6' AS anon_3, '2026-11-22 15:17:08.507892' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'db71af4a-aaf1-432f-bc55-178d38bd8ae2' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["BACKEND", "CPP", "FRONTEND", "SRE"]', position_codes_json='["BACKEND_GENERAL", "CPP_ENGINEER", "FRONTEND", "GO_BACKEND", "JAVA_BACKEND", "PYTHON_BACKEND", "SRE"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:09' WHERE question_items.id = 'db71af4a-aaf1-432f-bc55-178d38bd8ae2' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='[]', position_codes_json='[]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:09' WHERE question_items.id = 'dbe56969-15b1-4a90-b747-c08ad5410e09' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='[]', position_codes_json='[]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:09' WHERE question_items.id = 'dbf19572-5d22-475c-b3b0-845e42f37ff3' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'a16c2660-6b5c-4725-baeb-586708748526' AS anon_1, 'dc33cb45-51a3-409b-aef8-4cdf393a9725' AS anon_2, 'cbe28a09-6d23-5d8a-934e-389d00e0a2fe' AS anon_3, '2026-11-22 15:17:08.559218' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'dc33cb45-51a3-409b-aef8-4cdf393a9725' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["TEST"]', position_codes_json='["TEST_ENGINEER"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:09' WHERE question_items.id = 'dc33cb45-51a3-409b-aef8-4cdf393a9725' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '05449d21-5a61-4fab-aa5b-c9312f72c1bd' AS anon_1, 'ddad3b76-3202-49dd-8d87-ae7b056d6cf2' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:08.574942' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'ddad3b76-3202-49dd-8d87-ae7b056d6cf2' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:09' WHERE question_items.id = 'ddad3b76-3202-49dd-8d87-ae7b056d6cf2' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '113e91cd-2f62-42ca-a222-840f9edbe5cc' AS anon_1, 'de623429-7313-4a3f-9701-914bae6a4bc6' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:08.592719' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'de623429-7313-4a3f-9701-914bae6a4bc6' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:09' WHERE question_items.id = 'de623429-7313-4a3f-9701-914bae6a4bc6' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'b214e7ad-ee66-4ad8-9864-1876913bc472' AS anon_1, 'df7de726-4d05-4d7a-8a3e-a1274c4738f5' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:08.609764' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'df7de726-4d05-4d7a-8a3e-a1274c4738f5' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:09' WHERE question_items.id = 'df7de726-4d05-4d7a-8a3e-a1274c4738f5' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["BACKEND", "FRONTEND"]', position_codes_json='["BACKEND_GENERAL", "FRONTEND", "GO_BACKEND", "JAVA_BACKEND", "PYTHON_BACKEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:09' WHERE question_items.id = 'e06ba1ab-4462-492e-b1c2-a59ecb95bdb6' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'f33f8c35-2501-460e-a895-82067009622c' AS anon_1, 'e126e5a4-5aa3-48bd-91a1-3f43487505d8' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:08.637876' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'e126e5a4-5aa3-48bd-91a1-3f43487505d8' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:09' WHERE question_items.id = 'e126e5a4-5aa3-48bd-91a1-3f43487505d8' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='[]', position_codes_json='[]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:09' WHERE question_items.id = 'e136dc9b-587a-4dae-a84b-89f182e91997' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '657a63fc-58f6-4073-ab1e-f0440d4da1bb' AS anon_1, 'e17bb8a5-32bd-496c-bc97-f7e6fdfc1a98' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:08.669016' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'e17bb8a5-32bd-496c-bc97-f7e6fdfc1a98' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:09' WHERE question_items.id = 'e17bb8a5-32bd-496c-bc97-f7e6fdfc1a98' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:09' WHERE question_items.id = 'e1af1005-12a1-4dc1-b9c8-18301100a353' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='[]', position_codes_json='[]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:09' WHERE question_items.id = 'e1c601e4-4fc4-41bd-8f38-107bb579406d' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='[]', position_codes_json='[]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:09' WHERE question_items.id = 'e30f2b35-d8b5-4e2d-a588-f5c68064dfaa' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '9f77990a-8c85-42dd-9982-865df48d983d' AS anon_1, 'e3577811-c4e8-4115-a5db-139ee9430d83' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:08.715009' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'e3577811-c4e8-4115-a5db-139ee9430d83' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:09' WHERE question_items.id = 'e3577811-c4e8-4115-a5db-139ee9430d83' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '3006e7de-6af7-40b6-8e88-dc13db3f990c' AS anon_1, 'e363ff1a-7bf3-4cba-9d70-efe9aedf84db' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:08.731916' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'e363ff1a-7bf3-4cba-9d70-efe9aedf84db' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:09' WHERE question_items.id = 'e363ff1a-7bf3-4cba-9d70-efe9aedf84db' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '65270807-e172-49a7-993c-fe97ed0c82b6' AS anon_1, 'e3851d93-10f3-4e4e-9e07-6855efcd0fc0' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:08.748370' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'e3851d93-10f3-4e4e-9e07-6855efcd0fc0' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:09' WHERE question_items.id = 'e3851d93-10f3-4e4e-9e07-6855efcd0fc0' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '4ac86839-c191-4504-b99d-24484f973935' AS anon_1, 'e3b1a383-8409-441c-b24a-5ac5ff4bc969' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:08.765308' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'e3b1a383-8409-441c-b24a-5ac5ff4bc969' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:09' WHERE question_items.id = 'e3b1a383-8409-441c-b24a-5ac5ff4bc969' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:09' WHERE question_items.id = 'e3e33eae-a324-4546-a78e-b48b75fa3270' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '59ba5114-26f8-4c05-af0b-21bfbcf990de' AS anon_1, 'e448d7a1-797b-44c2-88fb-c87e6619dcca' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:08.787817' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'e448d7a1-797b-44c2-88fb-c87e6619dcca' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:09' WHERE question_items.id = 'e448d7a1-797b-44c2-88fb-c87e6619dcca' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:09' WHERE question_items.id = 'e44d74e7-8f3d-4daa-ae1c-3fd35678c341' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '6d7f88fd-5e9c-46f8-9027-23c0e35fa0ec' AS anon_1, 'e5b035ee-546b-4e56-a56c-708c8c48a589' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:08.811053' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'e5b035ee-546b-4e56-a56c-708c8c48a589' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:09' WHERE question_items.id = 'e5b035ee-546b-4e56-a56c-708c8c48a589' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["AI"]', position_codes_json='["AI_APPLICATION"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:09' WHERE question_items.id = 'e6a99cae-9278-47c0-a745-2431af55b93d' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '8b414502-45a8-4446-82d8-7aa1748b88cf' AS anon_1, 'e6d31d47-6d90-4f0b-ac02-c0aacd1e5606' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:08.832765' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'e6d31d47-6d90-4f0b-ac02-c0aacd1e5606' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:09' WHERE question_items.id = 'e6d31d47-6d90-4f0b-ac02-c0aacd1e5606' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:09' WHERE question_items.id = 'e7d44d33-d33d-4d41-8fe0-7e1d124e3914' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='[]', position_codes_json='[]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:09' WHERE question_items.id = 'e7f25292-6440-42c8-a292-a86ddd9163d0' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:09' WHERE question_items.id = 'e873849c-cb6c-497b-a168-9f1d4289d029' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["AI"]', position_codes_json='["AI_APPLICATION"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:09' WHERE question_items.id = 'e88aea57-f463-487d-a7eb-b25016d25d3a' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'c7e56e08-b7d5-471e-ab12-15e49cce924a' AS anon_1, 'e8d89400-2332-47aa-81cf-dd6ad7d05c40' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:08.880615' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'e8d89400-2332-47aa-81cf-dd6ad7d05c40' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:09' WHERE question_items.id = 'e8d89400-2332-47aa-81cf-dd6ad7d05c40' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["CPP"]', position_codes_json='["CPP_ENGINEER"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:09' WHERE question_items.id = 'e91e4611-32b3-43f8-b432-a2717cb701f6' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '59c9f808-f34d-4f56-ade3-6f5501ca6d15' AS anon_1, 'e929164e-b66d-415c-9855-fa5af2aac131' AS anon_2, 'cbe28a09-6d23-5d8a-934e-389d00e0a2fe' AS anon_3, '2026-11-22 15:17:08.905299' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'e929164e-b66d-415c-9855-fa5af2aac131' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["TEST"]', position_codes_json='["TEST_ENGINEER"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:09' WHERE question_items.id = 'e929164e-b66d-415c-9855-fa5af2aac131' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["AI"]', position_codes_json='["AI_APPLICATION"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:09' WHERE question_items.id = 'e9617cf7-4cfd-448e-883e-480dbf603abb' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='[]', position_codes_json='[]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:09' WHERE question_items.id = 'e9e300ac-283e-4372-8922-5eb90a55acf8' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='[]', position_codes_json='[]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:09' WHERE question_items.id = 'ea3c87ef-9f3d-401b-99a7-1df5c6485fd5' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='[]', position_codes_json='[]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:09' WHERE question_items.id = 'ea661d7a-271d-4d0b-a1fc-b533fc0c8002' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["AI"]', position_codes_json='["AI_APPLICATION"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:09' WHERE question_items.id = 'eb7670c6-1492-4829-ad02-89dc7c3778ff' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'b38e1a8c-83e9-4a0e-96ef-59cc2014f251' AS anon_1, 'ec2a6f65-6c72-4afd-b306-7974b8346539' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:08.975260' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'ec2a6f65-6c72-4afd-b306-7974b8346539' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:09' WHERE question_items.id = 'ec2a6f65-6c72-4afd-b306-7974b8346539' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:09' WHERE question_items.id = 'ecf9ae2d-6e4f-4876-8491-29de0ce2a255' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '949ee0fb-a134-4dfb-8cdf-d3ac9c1573ad' AS anon_1, 'ed124888-9ea2-45da-acb3-7f6b368b0e1d' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:09.001587' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'ed124888-9ea2-45da-acb3-7f6b368b0e1d' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:09' WHERE question_items.id = 'ed124888-9ea2-45da-acb3-7f6b368b0e1d' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:09' WHERE question_items.id = 'ed2f8bcf-33f5-4eec-adb0-71f76b01fdc1' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["AI"]', position_codes_json='["AI_APPLICATION"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:09' WHERE question_items.id = 'ed7fb026-0827-4567-bc4f-50a03cf6a267' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='[]', position_codes_json='[]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:09' WHERE question_items.id = 'edb84968-43b2-4d68-98be-38aed56102e8' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '3c364a79-a12e-4365-9298-fc314a1881e1' AS anon_1, 'ee77e4ea-d94d-44fb-9117-2911f631d256' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:09.047146' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'ee77e4ea-d94d-44fb-9117-2911f631d256' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:09' WHERE question_items.id = 'ee77e4ea-d94d-44fb-9117-2911f631d256' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '95616060-c189-4e1d-b35c-d1feb778a5bc' AS anon_1, 'ef747d39-92ec-4fb4-8ff9-3cd1637d811b' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:09.063818' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'ef747d39-92ec-4fb4-8ff9-3cd1637d811b' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:09' WHERE question_items.id = 'ef747d39-92ec-4fb4-8ff9-3cd1637d811b' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'c5930ca5-065e-4c64-9c87-62500c89643f' AS anon_1, 'efa7a04c-085d-4b8a-809c-19e05e1e0bf0' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:09.081038' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'efa7a04c-085d-4b8a-809c-19e05e1e0bf0' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:09' WHERE question_items.id = 'efa7a04c-085d-4b8a-809c-19e05e1e0bf0' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["BACKEND", "FRONTEND"]', position_codes_json='["BACKEND_GENERAL", "FRONTEND", "GO_BACKEND", "JAVA_BACKEND", "PYTHON_BACKEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:09' WHERE question_items.id = 'f014c7e6-bbbd-4795-83a9-2d3ef5b9aad4' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '819e2271-51cf-4921-ba1a-94f99a185b9d' AS anon_1, 'f02119ef-e076-42a9-8048-bd50a0d24bc0' AS anon_2, '0e88af15-4e59-5aaa-84ef-558cf4d72734' AS anon_3, '2026-11-22 15:17:09.106378' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'f02119ef-e076-42a9-8048-bd50a0d24bc0' AND question_items.review_status = 'PENDING');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '816644a7-c341-47aa-bd7c-d46618f743a9' AS anon_1, 'f02119ef-e076-42a9-8048-bd50a0d24bc0' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:09.108264' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'f02119ef-e076-42a9-8048-bd50a0d24bc0' AND question_items.review_status = 'PENDING');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'e1f8e866-0447-4688-95c4-c0259fdece9d' AS anon_1, 'f02119ef-e076-42a9-8048-bd50a0d24bc0' AS anon_2, '7dec245e-91d0-5f74-8a12-db0379bda1d6' AS anon_3, '2026-11-22 15:17:09.110718' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'f02119ef-e076-42a9-8048-bd50a0d24bc0' AND question_items.review_status = 'PENDING');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '513eacbc-1a9b-4528-a7ec-47c55d6c778b' AS anon_1, 'f02119ef-e076-42a9-8048-bd50a0d24bc0' AS anon_2, '8dde78bf-424f-5074-9db7-cec505a44c4e' AS anon_3, '2026-11-22 15:17:09.112632' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'f02119ef-e076-42a9-8048-bd50a0d24bc0' AND question_items.review_status = 'PENDING');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'a2b2d83f-2a75-4dda-9df7-4bcd87c73d62' AS anon_1, 'f02119ef-e076-42a9-8048-bd50a0d24bc0' AS anon_2, 'b970aef4-1e72-5951-a001-b3d3c5f2be82' AS anon_3, '2026-11-22 15:17:09.114755' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'f02119ef-e076-42a9-8048-bd50a0d24bc0' AND question_items.review_status = 'PENDING');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '85ade15c-8da1-445c-bbbb-de33372ffa48' AS anon_1, 'f02119ef-e076-42a9-8048-bd50a0d24bc0' AS anon_2, 'df38f9b4-503f-5f1b-a715-8f5755730b3f' AS anon_3, '2026-11-22 15:17:09.116442' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'f02119ef-e076-42a9-8048-bd50a0d24bc0' AND question_items.review_status = 'PENDING');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '1ba526e9-9adb-4f14-892e-b65f2057885b' AS anon_1, 'f02119ef-e076-42a9-8048-bd50a0d24bc0' AS anon_2, 'f3fa9bba-ecc7-507a-81d5-540919153af6' AS anon_3, '2026-11-22 15:17:09.117899' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'f02119ef-e076-42a9-8048-bd50a0d24bc0' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["BACKEND", "CPP", "FRONTEND", "SRE"]', position_codes_json='["BACKEND_GENERAL", "CPP_ENGINEER", "FRONTEND", "GO_BACKEND", "JAVA_BACKEND", "PYTHON_BACKEND", "SRE"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:09' WHERE question_items.id = 'f02119ef-e076-42a9-8048-bd50a0d24bc0' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '918a79b6-5097-41f2-8c78-09aa43933e8b' AS anon_1, 'f0508f73-d28f-481e-92c5-b99cbd8f2964' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:09.142211' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'f0508f73-d28f-481e-92c5-b99cbd8f2964' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:09' WHERE question_items.id = 'f0508f73-d28f-481e-92c5-b99cbd8f2964' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:09' WHERE question_items.id = 'f06f71c9-05d2-4b88-afc4-7c94f44140f7' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'ff21ffa2-bb16-4a57-8535-582d81d68df0' AS anon_1, 'f0cd75a5-8129-4127-9a3f-3e656a625e85' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:09.166079' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'f0cd75a5-8129-4127-9a3f-3e656a625e85' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:09' WHERE question_items.id = 'f0cd75a5-8129-4127-9a3f-3e656a625e85' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["BACKEND", "FRONTEND"]', position_codes_json='["BACKEND_GENERAL", "FRONTEND", "GO_BACKEND", "JAVA_BACKEND", "PYTHON_BACKEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:09' WHERE question_items.id = 'f0d53bc7-7547-462e-980b-3841536873cf' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:09' WHERE question_items.id = 'f13e905f-df12-4a69-ae24-044655e65892' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='[]', position_codes_json='[]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:09' WHERE question_items.id = 'f17884b0-85c8-45c2-b606-a72ae3029b64' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '66386f22-b1ee-4e13-9ae2-96d5a6884ce1' AS anon_1, 'f1a3e27d-f083-4fea-9070-cc527fbae467' AS anon_2, '648ec5b0-f733-5032-a263-6fd8b76c7638' AS anon_3, '2026-11-22 15:17:09.212015' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'f1a3e27d-f083-4fea-9070-cc527fbae467' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["AI"]', position_codes_json='["AI_APPLICATION"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:09' WHERE question_items.id = 'f1a3e27d-f083-4fea-9070-cc527fbae467' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='[]', position_codes_json='[]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:09' WHERE question_items.id = 'f2a0c324-3ff4-4d37-8bb2-656ffbe60658' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='[]', position_codes_json='[]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:09' WHERE question_items.id = 'f2b16fb9-df63-4a03-bed6-f012c4f4cc4a' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["AI", "BACKEND", "CPP", "FRONTEND"]', position_codes_json='["AI_ALGORITHM", "BACKEND_GENERAL", "CPP_ENGINEER", "FRONTEND", "GO_BACKEND", "JAVA_BACKEND", "PYTHON_BACKEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:09' WHERE question_items.id = 'f2be4f65-a36f-4bc8-a924-c9207bce7a9c' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:09' WHERE question_items.id = 'f327ac71-b679-4a35-bbb2-14c1dab5afbc' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '64d27f84-68b2-42e8-96d3-370a56cd8294' AS anon_1, 'f35793f3-186a-438a-897c-e10834d820f5' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:09.275690' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'f35793f3-186a-438a-897c-e10834d820f5' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:09' WHERE question_items.id = 'f35793f3-186a-438a-897c-e10834d820f5' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["AI"]', position_codes_json='["AI_ALGORITHM", "AI_APPLICATION"]', status='RESTRICTED', review_status='REJECTED', updated_at='2026-11-22 15:17:09' WHERE question_items.id = 'f3de87c3-2e31-48a0-a511-9839fde56c0c' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '4e632c9b-42e9-4364-9875-a6fbe70eefc5' AS anon_1, 'f4145334-bca5-4c55-af04-4609c1ce403b' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:09.299857' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'f4145334-bca5-4c55-af04-4609c1ce403b' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:09' WHERE question_items.id = 'f4145334-bca5-4c55-af04-4609c1ce403b' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["GENERAL"]', position_codes_json='["GENERAL"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:09' WHERE question_items.id = 'f421e7bf-da2d-4e1b-abaa-bca07c415f41' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["AI", "BACKEND", "CPP", "FRONTEND"]', position_codes_json='["AI_ALGORITHM", "BACKEND_GENERAL", "CPP_ENGINEER", "FRONTEND", "GO_BACKEND", "JAVA_BACKEND", "PYTHON_BACKEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:09' WHERE question_items.id = 'f452da08-6285-46b1-8aea-e9a10963984f' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["BACKEND"]', position_codes_json='["JAVA_BACKEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:09' WHERE question_items.id = 'f4696a9d-5c1b-40f5-bab6-cc5334b5cda1' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='[]', position_codes_json='[]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:09' WHERE question_items.id = 'f4e3ffdb-3e26-48d1-9762-69604f12be27' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'c47ad459-2e1b-49c1-9b46-defbf0d1ef24' AS anon_1, 'f4f4393f-a89b-44a7-b651-172a5d2635cf' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:09.353583' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'f4f4393f-a89b-44a7-b651-172a5d2635cf' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:09' WHERE question_items.id = 'f4f4393f-a89b-44a7-b651-172a5d2635cf' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '1af1405d-5dc8-4189-8630-06871eb47be4' AS anon_1, 'f542ce25-baba-4162-a123-db4e440ceabc' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:09.370485' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'f542ce25-baba-4162-a123-db4e440ceabc' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:09' WHERE question_items.id = 'f542ce25-baba-4162-a123-db4e440ceabc' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'cc246006-1d7d-42cd-a629-f3c64cb59c51' AS anon_1, 'f5cda311-7465-4fa8-8b04-a884647ed741' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:09.386695' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'f5cda311-7465-4fa8-8b04-a884647ed741' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:09' WHERE question_items.id = 'f5cda311-7465-4fa8-8b04-a884647ed741' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["AI"]', position_codes_json='["AI_APPLICATION"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:09' WHERE question_items.id = 'f6b56a70-0374-46b7-afab-b9d691ff5892' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["AI"]', position_codes_json='["AI_ALGORITHM"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:09' WHERE question_items.id = 'f6f6b0ee-5921-4f03-a4e3-4f0a637dd041' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'f3e430db-bc30-43a3-bb79-057239fa91f8' AS anon_1, 'f7188143-0a5c-4d6a-9a11-d923a9ee043f' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:09.419652' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'f7188143-0a5c-4d6a-9a11-d923a9ee043f' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:09' WHERE question_items.id = 'f7188143-0a5c-4d6a-9a11-d923a9ee043f' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'f10bfd45-5d2b-4723-8c6b-83371cf626e7' AS anon_1, 'f732d48f-bf1f-441b-a5dd-ee3ca606231b' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:09.435003' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'f732d48f-bf1f-441b-a5dd-ee3ca606231b' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:09' WHERE question_items.id = 'f732d48f-bf1f-441b-a5dd-ee3ca606231b' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["AI", "BACKEND", "CPP", "FRONTEND"]', position_codes_json='["AI_ALGORITHM", "BACKEND_GENERAL", "CPP_ENGINEER", "FRONTEND", "GO_BACKEND", "JAVA_BACKEND", "PYTHON_BACKEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:09' WHERE question_items.id = 'f75d67bf-8ea1-4bdf-a9f9-81dd2378b6fc' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'adf0260a-b1e0-4465-9281-8876ece7942e' AS anon_1, 'f77f91c4-7ace-4292-bdb7-6f9a951de607' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:09.460112' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'f77f91c4-7ace-4292-bdb7-6f9a951de607' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:09' WHERE question_items.id = 'f77f91c4-7ace-4292-bdb7-6f9a951de607' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'cdd234fc-d070-48a1-acaa-a70995539587' AS anon_1, 'f7d5ddf7-6265-47e2-994d-6d9ff18dc79b' AS anon_2, 'cbe28a09-6d23-5d8a-934e-389d00e0a2fe' AS anon_3, '2026-11-22 15:17:09.475810' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'f7d5ddf7-6265-47e2-994d-6d9ff18dc79b' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["TEST"]', position_codes_json='["TEST_ENGINEER"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:09' WHERE question_items.id = 'f7d5ddf7-6265-47e2-994d-6d9ff18dc79b' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '488e2920-ace9-4f5d-b594-99aeffe38fa4' AS anon_1, 'f8700570-664d-423b-9845-2a8994d32f8c' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:09.490674' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'f8700570-664d-423b-9845-2a8994d32f8c' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:09' WHERE question_items.id = 'f8700570-664d-423b-9845-2a8994d32f8c' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["AI"]', position_codes_json='["AI_ALGORITHM"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:10' WHERE question_items.id = 'f8a27371-bc24-4bf2-ad59-953a7df405b2' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["AI", "BACKEND", "CPP", "FRONTEND"]', position_codes_json='["AI_ALGORITHM", "BACKEND_GENERAL", "CPP_ENGINEER", "FRONTEND", "GO_BACKEND", "JAVA_BACKEND", "PYTHON_BACKEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:10' WHERE question_items.id = 'f8db8b8a-42be-4070-9a6d-93cec9ba56cb' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["AI"]', position_codes_json='["AI_ALGORITHM", "AI_APPLICATION"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:10' WHERE question_items.id = 'f8fab179-3148-4b23-874d-027893ed3782' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["BACKEND", "FRONTEND"]', position_codes_json='["BACKEND_GENERAL", "FRONTEND", "GO_BACKEND", "JAVA_BACKEND", "PYTHON_BACKEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:10' WHERE question_items.id = 'f97c0396-74ec-4e07-a038-0a9e90a32a7a' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '6aeb3d3e-72a7-467a-8030-31f1f4320ece' AS anon_1, 'f9d7cc4c-375a-4ec4-a8ef-24b0b9ac276c' AS anon_2, '0e88af15-4e59-5aaa-84ef-558cf4d72734' AS anon_3, '2026-11-22 15:17:09.540195' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'f9d7cc4c-375a-4ec4-a8ef-24b0b9ac276c' AND question_items.review_status = 'PENDING');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '421e1dfc-bbde-4ffe-9441-b076d5ed2611' AS anon_1, 'f9d7cc4c-375a-4ec4-a8ef-24b0b9ac276c' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:09.542361' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'f9d7cc4c-375a-4ec4-a8ef-24b0b9ac276c' AND question_items.review_status = 'PENDING');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'd3b22a87-c3d0-483c-84b0-279837141a56' AS anon_1, 'f9d7cc4c-375a-4ec4-a8ef-24b0b9ac276c' AS anon_2, '7dec245e-91d0-5f74-8a12-db0379bda1d6' AS anon_3, '2026-11-22 15:17:09.544680' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'f9d7cc4c-375a-4ec4-a8ef-24b0b9ac276c' AND question_items.review_status = 'PENDING');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'f6d261e3-ae2e-417b-96e9-db97155275f7' AS anon_1, 'f9d7cc4c-375a-4ec4-a8ef-24b0b9ac276c' AS anon_2, '8dde78bf-424f-5074-9db7-cec505a44c4e' AS anon_3, '2026-11-22 15:17:09.546874' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'f9d7cc4c-375a-4ec4-a8ef-24b0b9ac276c' AND question_items.review_status = 'PENDING');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '13748b0f-5fe9-4988-bb5e-b0b2125c76ca' AS anon_1, 'f9d7cc4c-375a-4ec4-a8ef-24b0b9ac276c' AS anon_2, 'b970aef4-1e72-5951-a001-b3d3c5f2be82' AS anon_3, '2026-11-22 15:17:09.548845' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'f9d7cc4c-375a-4ec4-a8ef-24b0b9ac276c' AND question_items.review_status = 'PENDING');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'e7f21b81-e705-4fd1-8e7b-fea922756dea' AS anon_1, 'f9d7cc4c-375a-4ec4-a8ef-24b0b9ac276c' AS anon_2, 'df38f9b4-503f-5f1b-a715-8f5755730b3f' AS anon_3, '2026-11-22 15:17:09.551384' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'f9d7cc4c-375a-4ec4-a8ef-24b0b9ac276c' AND question_items.review_status = 'PENDING');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '4a039b74-33df-40dd-b2da-30080149ca13' AS anon_1, 'f9d7cc4c-375a-4ec4-a8ef-24b0b9ac276c' AS anon_2, 'f3fa9bba-ecc7-507a-81d5-540919153af6' AS anon_3, '2026-11-22 15:17:09.553746' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'f9d7cc4c-375a-4ec4-a8ef-24b0b9ac276c' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["BACKEND", "CPP", "FRONTEND", "SRE"]', position_codes_json='["BACKEND_GENERAL", "CPP_ENGINEER", "FRONTEND", "GO_BACKEND", "JAVA_BACKEND", "PYTHON_BACKEND", "SRE"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:10' WHERE question_items.id = 'f9d7cc4c-375a-4ec4-a8ef-24b0b9ac276c' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["AI"]', position_codes_json='["AI_APPLICATION"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:10' WHERE question_items.id = 'f9f656a8-d734-48be-b923-83de6d2fa51e' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'a2048bda-3a57-41e1-8d75-50adcbe57ebf' AS anon_1, 'fa1a8b5d-38b6-4487-a7b7-e69cb0d89126' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:09.596774' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'fa1a8b5d-38b6-4487-a7b7-e69cb0d89126' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:10' WHERE question_items.id = 'fa1a8b5d-38b6-4487-a7b7-e69cb0d89126' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='[]', position_codes_json='[]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:10' WHERE question_items.id = 'fa1d5e37-9bde-484b-8d07-010d25082315' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='[]', position_codes_json='[]', status='RESTRICTED', review_status='REJECTED', updated_at='2026-11-22 15:17:10' WHERE question_items.id = 'fa89b14c-6d58-40ba-a69d-3002e40a1d21' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["AI"]', position_codes_json='["AI_APPLICATION"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:10' WHERE question_items.id = 'fa957625-1bec-4354-b420-fdb384362c25' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='[]', position_codes_json='[]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:10' WHERE question_items.id = 'fb8d8b8f-2bb1-47a1-ab14-b18f0706c9e6' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'e6c47454-2e93-4b9f-a953-02f2e3530f44' AS anon_1, 'fbf2dfcc-a292-43cf-b0dc-1a0869275c62' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:09.669693' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'fbf2dfcc-a292-43cf-b0dc-1a0869275c62' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:10' WHERE question_items.id = 'fbf2dfcc-a292-43cf-b0dc-1a0869275c62' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'fcabe516-43fb-498e-b13e-d04a3e81b3b7' AS anon_1, 'fc60cd3b-fc51-4574-896e-570a015bf453' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:09.687181' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'fc60cd3b-fc51-4574-896e-570a015bf453' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:10' WHERE question_items.id = 'fc60cd3b-fc51-4574-896e-570a015bf453' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='[]', position_codes_json='[]', status='RESTRICTED', review_status='REJECTED', updated_at='2026-11-22 15:17:10' WHERE question_items.id = 'fcf8a048-2681-4ad2-83be-50baefd3ea1b' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '85f707ff-0774-49f6-ac14-2850d6c8dead' AS anon_1, 'fd223734-b152-4ccd-aa43-81439a3c5b35' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:09.714394' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'fd223734-b152-4ccd-aa43-81439a3c5b35' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:10' WHERE question_items.id = 'fd223734-b152-4ccd-aa43-81439a3c5b35' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:10' WHERE question_items.id = 'fd639b27-68b7-47dd-99d3-5cb12488c6e4' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["AI"]', position_codes_json='["AI_ALGORITHM"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:10' WHERE question_items.id = 'fd72dc9d-80ab-40dc-8d40-1cccadc88b2a' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='[]', position_codes_json='[]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:10' WHERE question_items.id = 'fe48b401-f6f7-4561-ad2c-7fdf2596de71' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '440a6bb1-0b09-4310-9cda-67ac4f5fc7cb' AS anon_1, 'fe5156b1-7a33-43e5-80f6-5aab05f00076' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:09.761856' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'fe5156b1-7a33-43e5-80f6-5aab05f00076' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:10' WHERE question_items.id = 'fe5156b1-7a33-43e5-80f6-5aab05f00076' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["BACKEND"]', position_codes_json='["BACKEND_GENERAL", "GO_BACKEND", "JAVA_BACKEND", "PYTHON_BACKEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:10' WHERE question_items.id = 'fee96c15-8c22-4718-a2f1-d84282fc7dd6' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["AI"]', position_codes_json='["AI_APPLICATION"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:10' WHERE question_items.id = 'fee9c252-e81f-4371-8ef7-ac75b14da947' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'cf0719c8-6c95-4189-83b0-f2316f729cf3' AS anon_1, 'ff2deeb6-74ac-4329-9036-e2d2ddf9e39c' AS anon_2, 'cbe28a09-6d23-5d8a-934e-389d00e0a2fe' AS anon_3, '2026-11-22 15:17:09.794757' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'ff2deeb6-74ac-4329-9036-e2d2ddf9e39c' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["TEST"]', position_codes_json='["TEST_ENGINEER"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:10' WHERE question_items.id = 'ff2deeb6-74ac-4329-9036-e2d2ddf9e39c' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["AI"]', position_codes_json='["AI_ALGORITHM"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:10' WHERE question_items.id = 'ffa73127-e73c-4895-95db-926f2dba2847' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'fe2e208b-5006-4ab2-be71-0555553a3cbf' AS anon_1, 'ffbbf18f-7263-487d-8c8e-0d733563da6f' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:17:09.819863' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'ffbbf18f-7263-487d-8c8e-0d733563da6f' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:10' WHERE question_items.id = 'ffbbf18f-7263-487d-8c8e-0d733563da6f' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='["BACKEND", "FRONTEND"]', position_codes_json='["BACKEND_GENERAL", "FRONTEND", "GO_BACKEND", "JAVA_BACKEND", "PYTHON_BACKEND"]', status='ACTIVE', review_status='APPROVED', updated_at='2026-11-22 15:17:10' WHERE question_items.id = 'fffc8df2-7435-4c85-abee-f52d2eb28c12' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'PENDING';
COMMIT;
