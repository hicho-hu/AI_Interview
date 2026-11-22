-- 本地本批发布质量复核快照，主网走同步更新，无DDL。
SET NAMES utf8mb4;
START TRANSACTION;
UPDATE question_items SET status='RESTRICTED', review_status='REJECTED', updated_at='2026-11-22 15:27:32.308443+00:00' WHERE question_items.id = '03a890b6-652a-462c-9810-2dddbf8fbe09' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'APPROVED';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '7b1bf762-e212-4d96-9108-0bd6d798cfa5' AS anon_1, '0726be31-f371-4a33-b107-2761d011dbed' AS anon_2, '5c9b4112-90ed-5e5c-9b8b-4e4a209af670' AS anon_3, '2026-11-22 15:27:32.345460' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '0726be31-f371-4a33-b107-2761d011dbed');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'bd8304f2-3e30-4094-bc74-75806101f24a' AS anon_1, '0726be31-f371-4a33-b107-2761d011dbed' AS anon_2, '648ec5b0-f733-5032-a263-6fd8b76c7638' AS anon_3, '2026-11-22 15:27:32.349528' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '0726be31-f371-4a33-b107-2761d011dbed');
UPDATE question_items SET job_families_json='["AI"]', position_codes_json='["AI_ALGORITHM", "AI_APPLICATION"]', updated_at='2026-11-22 15:27:32.360505+00:00' WHERE question_items.id = '0726be31-f371-4a33-b107-2761d011dbed' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'APPROVED';
UPDATE question_items SET status='RESTRICTED', review_status='REJECTED', updated_at='2026-11-22 15:27:32.369256+00:00' WHERE question_items.id = '07453b2f-6cbe-42fc-9928-58817818fd43' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'APPROVED';
UPDATE question_items SET status='RESTRICTED', review_status='REJECTED', updated_at='2026-11-22 15:27:32.386834+00:00' WHERE question_items.id = '09c23021-5136-4bd7-8fdd-998a629f08ab' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'APPROVED';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '236725c6-eb84-4155-bb33-2132cb277132' AS anon_1, '124ad2f6-3e34-4bd9-a5d8-a2a5838084e3' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:27:32.457404' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '124ad2f6-3e34-4bd9-a5d8-a2a5838084e3');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', updated_at='2026-11-22 15:27:32.467586+00:00' WHERE question_items.id = '124ad2f6-3e34-4bd9-a5d8-a2a5838084e3' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'APPROVED';
UPDATE question_items SET status='RESTRICTED', review_status='REJECTED', updated_at='2026-11-22 15:27:32.475764+00:00' WHERE question_items.id = '1284b872-c7a4-4723-8a3d-a3290adac77f' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'APPROVED';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '727880e2-99ff-49a6-9759-4758bdd5da11' AS anon_1, '16ad8abf-4ef4-4cbf-b0b5-88779f14e8e8' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:27:32.510538' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '16ad8abf-4ef4-4cbf-b0b5-88779f14e8e8');
UPDATE question_items SET job_families_json='["FRONTEND"]', position_codes_json='["FRONTEND"]', updated_at='2026-11-22 15:27:32.519677+00:00' WHERE question_items.id = '16ad8abf-4ef4-4cbf-b0b5-88779f14e8e8' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'APPROVED';
UPDATE question_items SET status='RESTRICTED', review_status='REJECTED', updated_at='2026-11-22 15:27:32.538230+00:00' WHERE question_items.id = '19c562a5-b270-4e80-8e2f-285484957c77' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'APPROVED';
UPDATE question_items SET status='RESTRICTED', review_status='REJECTED', updated_at='2026-11-22 15:27:32.606008+00:00' WHERE question_items.id = '21bb9be6-524c-44cd-bdcd-9c7a7d5daffe' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'APPROVED';
UPDATE question_items SET status='RESTRICTED', review_status='REJECTED', updated_at='2026-11-22 15:27:32.614834+00:00' WHERE question_items.id = '22fe0723-fe2b-4970-9279-6e9ed990bb09' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'APPROVED';
UPDATE question_items SET status='RESTRICTED', review_status='REJECTED', updated_at='2026-11-22 15:27:32.692693+00:00' WHERE question_items.id = '2ec37b3d-3636-4c2b-bfec-540d88f6cb59' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'APPROVED';
UPDATE question_items SET status='RESTRICTED', review_status='REJECTED', updated_at='2026-11-22 15:27:32.704547+00:00' WHERE question_items.id = '2f609071-0794-452f-a774-096015d1dc0f' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'APPROVED';
UPDATE question_items SET status='RESTRICTED', review_status='REJECTED', updated_at='2026-11-22 15:27:32.714071+00:00' WHERE question_items.id = '3010d144-93ac-4eee-a139-d4a3beedcfeb' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'APPROVED';
UPDATE question_items SET status='RESTRICTED', review_status='REJECTED', updated_at='2026-11-22 15:27:32.727689+00:00' WHERE question_items.id = '3043c1a0-86e7-43b2-bf9b-5482a400609e' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'APPROVED';
UPDATE question_items SET status='RESTRICTED', review_status='REJECTED', updated_at='2026-11-22 15:27:32.740759+00:00' WHERE question_items.id = '3096c2a2-1c52-42f3-bdc8-6d1448af9bd8' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'APPROVED';
UPDATE question_items SET status='RESTRICTED', review_status='REJECTED', updated_at='2026-11-22 15:27:32.761940+00:00' WHERE question_items.id = '32ea3dd8-c381-4163-aea8-ace7f6454364' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'APPROVED';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '9f2d4fd6-85ad-4405-84a4-09e157cedf33' AS anon_1, '34b64756-d100-451a-9e13-ee2b5c398f51' AS anon_2, '5c9b4112-90ed-5e5c-9b8b-4e4a209af670' AS anon_3, '2026-11-22 15:27:32.789506' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '34b64756-d100-451a-9e13-ee2b5c398f51');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'e655f7d8-4f68-499c-9058-2465e26ee507' AS anon_1, '34b64756-d100-451a-9e13-ee2b5c398f51' AS anon_2, '648ec5b0-f733-5032-a263-6fd8b76c7638' AS anon_3, '2026-11-22 15:27:32.791002' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '34b64756-d100-451a-9e13-ee2b5c398f51');
UPDATE question_items SET job_families_json='["AI"]', position_codes_json='["AI_ALGORITHM", "AI_APPLICATION"]', updated_at='2026-11-22 15:27:32.804049+00:00' WHERE question_items.id = '34b64756-d100-451a-9e13-ee2b5c398f51' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'APPROVED';
UPDATE question_items SET status='RESTRICTED', review_status='REJECTED', updated_at='2026-11-22 15:27:32.818999+00:00' WHERE question_items.id = '36864d7a-d295-49db-98f1-55b2b37afd18' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'APPROVED';
UPDATE question_items SET status='RESTRICTED', review_status='REJECTED', updated_at='2026-11-22 15:27:32.831649+00:00' WHERE question_items.id = '36f66bbb-c4d8-4414-b30a-57e5cf7ec059' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'APPROVED';
UPDATE question_items SET status='RESTRICTED', review_status='REJECTED', updated_at='2026-11-22 15:27:32.866220+00:00' WHERE question_items.id = '3b22e43e-20f0-4fa8-9314-bd4bc6e9c465' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'APPROVED';
UPDATE question_items SET status='RESTRICTED', review_status='REJECTED', updated_at='2026-11-22 15:27:32.882008+00:00' WHERE question_items.id = '3c0747bf-6d72-4cbf-9d01-52c8da799f02' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'APPROVED';
UPDATE question_items SET status='RESTRICTED', review_status='REJECTED', updated_at='2026-11-22 15:27:32.889832+00:00' WHERE question_items.id = '3c62400b-2441-4d80-bd9b-c463d7c4c719' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'APPROVED';
UPDATE question_items SET status='RESTRICTED', review_status='REJECTED', updated_at='2026-11-22 15:27:32.922443+00:00' WHERE question_items.id = '3d6eb1e5-011a-4169-94b3-59cd222c9a9e' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'APPROVED';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'bf09161e-a7f2-41bb-a749-9d5862b89e60' AS anon_1, '3e431c27-6cbe-4a68-a367-9e0fbbdf6bb3' AS anon_2, '0e88af15-4e59-5aaa-84ef-558cf4d72734' AS anon_3, '2026-11-22 15:27:32.948901' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '3e431c27-6cbe-4a68-a367-9e0fbbdf6bb3');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'b181df80-09d2-4413-8ea4-795995708c55' AS anon_1, '3e431c27-6cbe-4a68-a367-9e0fbbdf6bb3' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:27:32.951655' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '3e431c27-6cbe-4a68-a367-9e0fbbdf6bb3');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'ed034c4e-0b82-4307-8500-b3948e549d24' AS anon_1, '3e431c27-6cbe-4a68-a367-9e0fbbdf6bb3' AS anon_2, '7dec245e-91d0-5f74-8a12-db0379bda1d6' AS anon_3, '2026-11-22 15:27:32.953646' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '3e431c27-6cbe-4a68-a367-9e0fbbdf6bb3');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '041c5b7d-d93a-4745-b005-c68aeb3d44bf' AS anon_1, '3e431c27-6cbe-4a68-a367-9e0fbbdf6bb3' AS anon_2, '8dde78bf-424f-5074-9db7-cec505a44c4e' AS anon_3, '2026-11-22 15:27:32.955770' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '3e431c27-6cbe-4a68-a367-9e0fbbdf6bb3');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '26c087f9-72ad-4bf6-b3c8-25903ee4330b' AS anon_1, '3e431c27-6cbe-4a68-a367-9e0fbbdf6bb3' AS anon_2, 'b970aef4-1e72-5951-a001-b3d3c5f2be82' AS anon_3, '2026-11-22 15:27:32.959525' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '3e431c27-6cbe-4a68-a367-9e0fbbdf6bb3');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '0c35d76a-409d-46d6-a924-28240108e824' AS anon_1, '3e431c27-6cbe-4a68-a367-9e0fbbdf6bb3' AS anon_2, 'df38f9b4-503f-5f1b-a715-8f5755730b3f' AS anon_3, '2026-11-22 15:27:32.961873' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '3e431c27-6cbe-4a68-a367-9e0fbbdf6bb3');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '65124111-590c-4125-881d-6b1b0b0f4be1' AS anon_1, '3e431c27-6cbe-4a68-a367-9e0fbbdf6bb3' AS anon_2, 'f3fa9bba-ecc7-507a-81d5-540919153af6' AS anon_3, '2026-11-22 15:27:32.964347' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '3e431c27-6cbe-4a68-a367-9e0fbbdf6bb3');
UPDATE question_items SET job_families_json='["BACKEND", "CPP", "FRONTEND", "SRE"]', position_codes_json='["BACKEND_GENERAL", "CPP_ENGINEER", "FRONTEND", "GO_BACKEND", "JAVA_BACKEND", "PYTHON_BACKEND", "SRE"]', updated_at='2026-11-22 15:27:32.983996+00:00' WHERE question_items.id = '3e431c27-6cbe-4a68-a367-9e0fbbdf6bb3' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'APPROVED';
UPDATE question_items SET status='RESTRICTED', review_status='REJECTED', updated_at='2026-11-22 15:27:32.990310+00:00' WHERE question_items.id = '3e778cae-c0d2-4e4b-b720-048d4bb3e6de' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'APPROVED';
UPDATE question_items SET status='RESTRICTED', review_status='REJECTED', updated_at='2026-11-22 15:27:33.070030+00:00' WHERE question_items.id = '49a64b20-72ab-4cf7-84fe-3379141d6f35' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'APPROVED';
UPDATE question_items SET status='RESTRICTED', review_status='REJECTED', updated_at='2026-11-22 15:27:33.120155+00:00' WHERE question_items.id = '4f57bd4c-3641-4354-9a20-1a38aee36342' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'APPROVED';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '33580480-d247-4715-9a3b-78d6c9d85613' AS anon_1, '577e58f3-5968-45c6-ab6d-f3e03414ff64' AS anon_2, '5c9b4112-90ed-5e5c-9b8b-4e4a209af670' AS anon_3, '2026-11-22 15:27:33.162443' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '577e58f3-5968-45c6-ab6d-f3e03414ff64');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '178c4fe7-c2a6-4c85-ab7b-9ede8e9527af' AS anon_1, '577e58f3-5968-45c6-ab6d-f3e03414ff64' AS anon_2, '648ec5b0-f733-5032-a263-6fd8b76c7638' AS anon_3, '2026-11-22 15:27:33.165415' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '577e58f3-5968-45c6-ab6d-f3e03414ff64');
UPDATE question_items SET job_families_json='["AI"]', position_codes_json='["AI_ALGORITHM", "AI_APPLICATION"]', updated_at='2026-11-22 15:27:33.174190+00:00' WHERE question_items.id = '577e58f3-5968-45c6-ab6d-f3e03414ff64' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'APPROVED';
UPDATE question_items SET status='RESTRICTED', review_status='REJECTED', updated_at='2026-11-22 15:27:33.181938+00:00' WHERE question_items.id = '5796f24d-3b2b-489e-a7ef-6be02423e5b5' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'APPROVED';
UPDATE question_items SET status='RESTRICTED', review_status='REJECTED', updated_at='2026-11-22 15:27:33.232518+00:00' WHERE question_items.id = '5a4f5a21-5b4e-4948-bb2b-7106f312ad3b' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'APPROVED';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'e4599b1c-ac65-43a5-903c-5614f90f44b0' AS anon_1, '5b8ae7e9-1eb0-46c4-8353-5b43f2347a67' AS anon_2, '5c9b4112-90ed-5e5c-9b8b-4e4a209af670' AS anon_3, '2026-11-22 15:27:33.247921' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '5b8ae7e9-1eb0-46c4-8353-5b43f2347a67');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '3e1896df-d6d4-45e8-9975-efa01f1f3d85' AS anon_1, '5b8ae7e9-1eb0-46c4-8353-5b43f2347a67' AS anon_2, '648ec5b0-f733-5032-a263-6fd8b76c7638' AS anon_3, '2026-11-22 15:27:33.249875' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '5b8ae7e9-1eb0-46c4-8353-5b43f2347a67');
UPDATE question_items SET job_families_json='["AI"]', position_codes_json='["AI_ALGORITHM", "AI_APPLICATION"]', updated_at='2026-11-22 15:27:33.262457+00:00' WHERE question_items.id = '5b8ae7e9-1eb0-46c4-8353-5b43f2347a67' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'APPROVED';
UPDATE question_items SET status='RESTRICTED', review_status='REJECTED', updated_at='2026-11-22 15:27:33.326709+00:00' WHERE question_items.id = '60a0cc10-5de5-41c2-a49c-3aa91da7fcae' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'APPROVED';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '5431b9d1-0347-4772-8a02-5d90233a7a75' AS anon_1, '65ebb38f-0ed3-4869-8413-dc4d69587a1d' AS anon_2, '0e88af15-4e59-5aaa-84ef-558cf4d72734' AS anon_3, '2026-11-22 15:27:33.377436' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '65ebb38f-0ed3-4869-8413-dc4d69587a1d');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '8d203381-3a02-4df7-b12f-6b77c3cb3b24' AS anon_1, '65ebb38f-0ed3-4869-8413-dc4d69587a1d' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:27:33.380046' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '65ebb38f-0ed3-4869-8413-dc4d69587a1d');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '54ea093b-b4ed-490c-9ca3-a688239cac0d' AS anon_1, '65ebb38f-0ed3-4869-8413-dc4d69587a1d' AS anon_2, '7dec245e-91d0-5f74-8a12-db0379bda1d6' AS anon_3, '2026-11-22 15:27:33.381922' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '65ebb38f-0ed3-4869-8413-dc4d69587a1d');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '99be00ef-af87-448b-9e2b-8da9084e611f' AS anon_1, '65ebb38f-0ed3-4869-8413-dc4d69587a1d' AS anon_2, '8dde78bf-424f-5074-9db7-cec505a44c4e' AS anon_3, '2026-11-22 15:27:33.383432' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '65ebb38f-0ed3-4869-8413-dc4d69587a1d');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '070bd6dd-59ef-46bd-bc31-5975b204f1c5' AS anon_1, '65ebb38f-0ed3-4869-8413-dc4d69587a1d' AS anon_2, 'b970aef4-1e72-5951-a001-b3d3c5f2be82' AS anon_3, '2026-11-22 15:27:33.385146' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '65ebb38f-0ed3-4869-8413-dc4d69587a1d');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '546a9829-ef5f-491b-89b6-c09a7e00059f' AS anon_1, '65ebb38f-0ed3-4869-8413-dc4d69587a1d' AS anon_2, 'df38f9b4-503f-5f1b-a715-8f5755730b3f' AS anon_3, '2026-11-22 15:27:33.386869' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '65ebb38f-0ed3-4869-8413-dc4d69587a1d');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'e615fca4-6073-4147-945d-857fe77b45ec' AS anon_1, '65ebb38f-0ed3-4869-8413-dc4d69587a1d' AS anon_2, 'f3fa9bba-ecc7-507a-81d5-540919153af6' AS anon_3, '2026-11-22 15:27:33.388785' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '65ebb38f-0ed3-4869-8413-dc4d69587a1d');
UPDATE question_items SET job_families_json='["BACKEND", "CPP", "FRONTEND", "SRE"]', position_codes_json='["BACKEND_GENERAL", "CPP_ENGINEER", "FRONTEND", "GO_BACKEND", "JAVA_BACKEND", "PYTHON_BACKEND", "SRE"]', updated_at='2026-11-22 15:27:33.407324+00:00' WHERE question_items.id = '65ebb38f-0ed3-4869-8413-dc4d69587a1d' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'APPROVED';
UPDATE question_items SET status='RESTRICTED', review_status='REJECTED', updated_at='2026-11-22 15:27:33.426910+00:00' WHERE question_items.id = '66c4f84e-4157-426c-b6b3-5da8d9b3312d' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'APPROVED';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '29a9982d-8ff1-4609-b277-753d3c4886a8' AS anon_1, '6a57983b-0880-4012-9860-30ea8cc2cfd1' AS anon_2, '0e88af15-4e59-5aaa-84ef-558cf4d72734' AS anon_3, '2026-11-22 15:27:33.541228' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '6a57983b-0880-4012-9860-30ea8cc2cfd1');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'd6052366-9357-4385-a306-dd95458b9575' AS anon_1, '6a57983b-0880-4012-9860-30ea8cc2cfd1' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:27:33.545330' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '6a57983b-0880-4012-9860-30ea8cc2cfd1');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '6178cf3e-3669-4823-8072-83a99a5dbe15' AS anon_1, '6a57983b-0880-4012-9860-30ea8cc2cfd1' AS anon_2, '7dec245e-91d0-5f74-8a12-db0379bda1d6' AS anon_3, '2026-11-22 15:27:33.549418' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '6a57983b-0880-4012-9860-30ea8cc2cfd1');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '55127a83-6efe-4c02-ab83-09eb946899ce' AS anon_1, '6a57983b-0880-4012-9860-30ea8cc2cfd1' AS anon_2, '8dde78bf-424f-5074-9db7-cec505a44c4e' AS anon_3, '2026-11-22 15:27:33.552583' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '6a57983b-0880-4012-9860-30ea8cc2cfd1');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'a56c1c64-7bc4-4726-b794-bcd26c4a7ba9' AS anon_1, '6a57983b-0880-4012-9860-30ea8cc2cfd1' AS anon_2, 'b970aef4-1e72-5951-a001-b3d3c5f2be82' AS anon_3, '2026-11-22 15:27:33.555474' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '6a57983b-0880-4012-9860-30ea8cc2cfd1');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '5b95cb56-78b3-4672-9a11-f445fc4d58fa' AS anon_1, '6a57983b-0880-4012-9860-30ea8cc2cfd1' AS anon_2, 'df38f9b4-503f-5f1b-a715-8f5755730b3f' AS anon_3, '2026-11-22 15:27:33.557960' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '6a57983b-0880-4012-9860-30ea8cc2cfd1');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '47f99a07-6ce8-4009-80d4-0238f052e2c1' AS anon_1, '6a57983b-0880-4012-9860-30ea8cc2cfd1' AS anon_2, 'f3fa9bba-ecc7-507a-81d5-540919153af6' AS anon_3, '2026-11-22 15:27:33.559994' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '6a57983b-0880-4012-9860-30ea8cc2cfd1');
UPDATE question_items SET job_families_json='["BACKEND", "CPP", "FRONTEND", "SRE"]', position_codes_json='["BACKEND_GENERAL", "CPP_ENGINEER", "FRONTEND", "GO_BACKEND", "JAVA_BACKEND", "PYTHON_BACKEND", "SRE"]', updated_at='2026-11-22 15:27:33.580902+00:00' WHERE question_items.id = '6a57983b-0880-4012-9860-30ea8cc2cfd1' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'APPROVED';
UPDATE question_items SET status='RESTRICTED', review_status='REJECTED', updated_at='2026-11-22 15:27:33.620575+00:00' WHERE question_items.id = '6d19dd08-4ca1-4138-a515-1a64d828d0f5' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'APPROVED';
UPDATE question_items SET status='RESTRICTED', review_status='REJECTED', updated_at='2026-11-22 15:27:33.630851+00:00' WHERE question_items.id = '6e9e8686-b2c1-4cdc-a890-f2c491449d4b' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'APPROVED';
UPDATE question_items SET status='RESTRICTED', review_status='REJECTED', updated_at='2026-11-22 15:27:33.643512+00:00' WHERE question_items.id = '703185fb-15fe-4277-9153-6d5bdac50da5' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'APPROVED';
UPDATE question_items SET status='RESTRICTED', review_status='REJECTED', updated_at='2026-11-22 15:27:33.673104+00:00' WHERE question_items.id = '7328a816-8a4e-4626-9d41-24e819f9dd0e' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'APPROVED';
UPDATE question_items SET status='RESTRICTED', review_status='REJECTED', updated_at='2026-11-22 15:27:33.705911+00:00' WHERE question_items.id = '754039e0-63a7-4e16-a057-63d1867b62a8' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'APPROVED';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'ce5de97c-249f-43c0-96d7-6d89913fcd52' AS anon_1, '7a769cbd-a727-4bd0-b25c-0b2e8188c15b' AS anon_2, '5c9b4112-90ed-5e5c-9b8b-4e4a209af670' AS anon_3, '2026-11-22 15:27:33.759568' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '7a769cbd-a727-4bd0-b25c-0b2e8188c15b');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'a6a40ca5-0ba9-4072-8d50-e8264b35a8de' AS anon_1, '7a769cbd-a727-4bd0-b25c-0b2e8188c15b' AS anon_2, '648ec5b0-f733-5032-a263-6fd8b76c7638' AS anon_3, '2026-11-22 15:27:33.761077' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '7a769cbd-a727-4bd0-b25c-0b2e8188c15b');
UPDATE question_items SET job_families_json='["AI"]', position_codes_json='["AI_ALGORITHM", "AI_APPLICATION"]', updated_at='2026-11-22 15:27:33.770949+00:00' WHERE question_items.id = '7a769cbd-a727-4bd0-b25c-0b2e8188c15b' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'APPROVED';
UPDATE question_items SET status='RESTRICTED', review_status='REJECTED', updated_at='2026-11-22 15:27:33.779314+00:00' WHERE question_items.id = '7a775737-01d6-4e65-93c9-d3f4d8385031' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'APPROVED';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'c2eb9813-1615-44ef-aee2-ab1c47697f3d' AS anon_1, '7bc4cd7c-c6b1-4fac-97ae-03dcca99d583' AS anon_2, '0e88af15-4e59-5aaa-84ef-558cf4d72734' AS anon_3, '2026-11-22 15:27:33.790932' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '7bc4cd7c-c6b1-4fac-97ae-03dcca99d583');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'c5d8266c-ea61-4e55-b07e-98a23ee63b9f' AS anon_1, '7bc4cd7c-c6b1-4fac-97ae-03dcca99d583' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:27:33.792650' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '7bc4cd7c-c6b1-4fac-97ae-03dcca99d583');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'e1db6e39-ce1f-4d84-b315-05c1d94b9066' AS anon_1, '7bc4cd7c-c6b1-4fac-97ae-03dcca99d583' AS anon_2, '7dec245e-91d0-5f74-8a12-db0379bda1d6' AS anon_3, '2026-11-22 15:27:33.794172' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '7bc4cd7c-c6b1-4fac-97ae-03dcca99d583');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '66ad89f7-27f8-4f61-b2d6-23de576cd83f' AS anon_1, '7bc4cd7c-c6b1-4fac-97ae-03dcca99d583' AS anon_2, '8dde78bf-424f-5074-9db7-cec505a44c4e' AS anon_3, '2026-11-22 15:27:33.796705' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '7bc4cd7c-c6b1-4fac-97ae-03dcca99d583');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'c118471a-79dc-4be3-a179-bcc21714df64' AS anon_1, '7bc4cd7c-c6b1-4fac-97ae-03dcca99d583' AS anon_2, 'b970aef4-1e72-5951-a001-b3d3c5f2be82' AS anon_3, '2026-11-22 15:27:33.798256' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '7bc4cd7c-c6b1-4fac-97ae-03dcca99d583');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'ee1e9d50-602d-469d-ac59-ea635d9ba1f9' AS anon_1, '7bc4cd7c-c6b1-4fac-97ae-03dcca99d583' AS anon_2, 'df38f9b4-503f-5f1b-a715-8f5755730b3f' AS anon_3, '2026-11-22 15:27:33.800408' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '7bc4cd7c-c6b1-4fac-97ae-03dcca99d583');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'a4227c9f-16e7-40f6-89b0-cd05c2208382' AS anon_1, '7bc4cd7c-c6b1-4fac-97ae-03dcca99d583' AS anon_2, 'f3fa9bba-ecc7-507a-81d5-540919153af6' AS anon_3, '2026-11-22 15:27:33.802304' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '7bc4cd7c-c6b1-4fac-97ae-03dcca99d583');
UPDATE question_items SET job_families_json='["BACKEND", "CPP", "FRONTEND", "SRE"]', position_codes_json='["BACKEND_GENERAL", "CPP_ENGINEER", "FRONTEND", "GO_BACKEND", "JAVA_BACKEND", "PYTHON_BACKEND", "SRE"]', updated_at='2026-11-22 15:27:33.820673+00:00' WHERE question_items.id = '7bc4cd7c-c6b1-4fac-97ae-03dcca99d583' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'APPROVED';
UPDATE question_items SET status='RESTRICTED', review_status='REJECTED', updated_at='2026-11-22 15:27:33.835901+00:00' WHERE question_items.id = '7cf16c34-99af-40c7-bf76-14705bf81eb7' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'APPROVED';
UPDATE question_items SET status='RESTRICTED', review_status='REJECTED', updated_at='2026-11-22 15:27:33.855712+00:00' WHERE question_items.id = '7e7dd5ed-1934-43d9-976b-d0f09dd0a961' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'APPROVED';
UPDATE question_items SET status='RESTRICTED', review_status='REJECTED', updated_at='2026-11-22 15:27:33.875858+00:00' WHERE question_items.id = '82fb72ff-891f-45f8-a40d-5e5b32dc48a5' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'APPROVED';
UPDATE question_items SET status='RESTRICTED', review_status='REJECTED', updated_at='2026-11-22 15:27:33.901266+00:00' WHERE question_items.id = '864768d1-1b7f-4420-8157-a0c618d86515' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'APPROVED';
UPDATE question_items SET status='RESTRICTED', review_status='REJECTED', updated_at='2026-11-22 15:27:33.957041+00:00' WHERE question_items.id = '8bb3dd27-373e-432e-b47a-4aa2ce5ce9f7' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'APPROVED';
UPDATE question_items SET status='RESTRICTED', review_status='REJECTED', updated_at='2026-11-22 15:27:33.969372+00:00' WHERE question_items.id = '8ccadaad-811d-4201-ad42-b5d3f4a57629' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'APPROVED';
UPDATE question_items SET status='RESTRICTED', review_status='REJECTED', updated_at='2026-11-22 15:27:33.990196+00:00' WHERE question_items.id = '8ec3717a-319a-4432-8656-d5a0d674f71c' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'APPROVED';
UPDATE question_items SET status='RESTRICTED', review_status='REJECTED', updated_at='2026-11-22 15:27:34.011364+00:00' WHERE question_items.id = '90bde7b5-ea9d-41c0-856e-569965cbe3a3' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'APPROVED';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '9f7455e5-2f17-4dd9-b2fb-2d9c0c913723' AS anon_1, '93b56e51-73d0-47a1-b938-ee069f4beaf9' AS anon_2, '5c9b4112-90ed-5e5c-9b8b-4e4a209af670' AS anon_3, '2026-11-22 15:27:34.027495' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '93b56e51-73d0-47a1-b938-ee069f4beaf9');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '2f85dc4f-acc1-482c-a110-f9d11df79535' AS anon_1, '93b56e51-73d0-47a1-b938-ee069f4beaf9' AS anon_2, '648ec5b0-f733-5032-a263-6fd8b76c7638' AS anon_3, '2026-11-22 15:27:34.029436' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '93b56e51-73d0-47a1-b938-ee069f4beaf9');
UPDATE question_items SET job_families_json='["AI"]', position_codes_json='["AI_ALGORITHM", "AI_APPLICATION"]', updated_at='2026-11-22 15:27:34.038091+00:00' WHERE question_items.id = '93b56e51-73d0-47a1-b938-ee069f4beaf9' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'APPROVED';
UPDATE question_items SET status='RESTRICTED', review_status='REJECTED', updated_at='2026-11-22 15:27:34.061375+00:00' WHERE question_items.id = '958698c4-5968-4e5a-9170-b34902665195' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'APPROVED';
UPDATE question_items SET status='RESTRICTED', review_status='REJECTED', updated_at='2026-11-22 15:27:34.107722+00:00' WHERE question_items.id = '9d1a99fc-506d-4c28-9663-150f13ccb133' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'APPROVED';
UPDATE question_items SET status='RESTRICTED', review_status='REJECTED', updated_at='2026-11-22 15:27:34.124653+00:00' WHERE question_items.id = '9ee4f89b-a6e8-484e-b89d-b579227baaa2' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'APPROVED';
UPDATE question_items SET status='RESTRICTED', review_status='REJECTED', updated_at='2026-11-22 15:27:34.180030+00:00' WHERE question_items.id = 'a68fc892-49da-4486-b4db-36212f8a675e' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'APPROVED';
UPDATE question_items SET status='RESTRICTED', review_status='REJECTED', updated_at='2026-11-22 15:27:34.189967+00:00' WHERE question_items.id = 'a75347a1-e929-4ee2-8467-d1929361e3b4' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'APPROVED';
UPDATE question_items SET status='RESTRICTED', review_status='REJECTED', updated_at='2026-11-22 15:27:34.203071+00:00' WHERE question_items.id = 'a7bdade4-6123-4251-9c1f-3d0f6b445ca1' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'APPROVED';
UPDATE question_items SET status='RESTRICTED', review_status='REJECTED', updated_at='2026-11-22 15:27:34.212399+00:00' WHERE question_items.id = 'a947afde-f12d-468f-ac28-a30c887bedaf' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'APPROVED';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'e0718ed9-4ab3-47d7-aa98-ce9aa5f4b165' AS anon_1, 'a96d6637-d298-4804-8105-a8fa4b8bf9a6' AS anon_2, '5c9b4112-90ed-5e5c-9b8b-4e4a209af670' AS anon_3, '2026-11-22 15:27:34.219029' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'a96d6637-d298-4804-8105-a8fa4b8bf9a6');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'f03e52d5-ccda-44cc-9e61-b6fac50cfd88' AS anon_1, 'a96d6637-d298-4804-8105-a8fa4b8bf9a6' AS anon_2, '648ec5b0-f733-5032-a263-6fd8b76c7638' AS anon_3, '2026-11-22 15:27:34.221858' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'a96d6637-d298-4804-8105-a8fa4b8bf9a6');
UPDATE question_items SET job_families_json='["AI"]', position_codes_json='["AI_ALGORITHM", "AI_APPLICATION"]', updated_at='2026-11-22 15:27:34.234175+00:00' WHERE question_items.id = 'a96d6637-d298-4804-8105-a8fa4b8bf9a6' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'APPROVED';
UPDATE question_items SET status='RESTRICTED', review_status='REJECTED', updated_at='2026-11-22 15:27:34.271557+00:00' WHERE question_items.id = 'ae00faa4-027a-45f5-8622-0a312377fa87' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'APPROVED';
UPDATE question_items SET status='RESTRICTED', review_status='REJECTED', updated_at='2026-11-22 15:27:34.308340+00:00' WHERE question_items.id = 'b0d0152f-77fa-44fc-9f5f-500d662f1136' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'APPROVED';
UPDATE question_items SET status='RESTRICTED', review_status='REJECTED', updated_at='2026-11-22 15:27:34.317429+00:00' WHERE question_items.id = 'b1010b44-3b4b-46c0-9d60-7cdc2907d2e2' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'APPROVED';
UPDATE question_items SET status='RESTRICTED', review_status='REJECTED', updated_at='2026-11-22 15:27:34.326300+00:00' WHERE question_items.id = 'b2aa2b41-8e96-4e12-887d-bed601226dc2' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'APPROVED';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'a3396a8c-3136-49fe-bdd7-0c505aa6f155' AS anon_1, 'b5f02e74-d693-4557-9759-5b2b00f41d60' AS anon_2, '0e88af15-4e59-5aaa-84ef-558cf4d72734' AS anon_3, '2026-11-22 15:27:34.363768' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'b5f02e74-d693-4557-9759-5b2b00f41d60');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '648ba41f-c473-4c87-8740-22ab3d4e3cb3' AS anon_1, 'b5f02e74-d693-4557-9759-5b2b00f41d60' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:27:34.366751' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'b5f02e74-d693-4557-9759-5b2b00f41d60');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '208b7ffa-6c72-4751-aa8a-93f0b404ddf5' AS anon_1, 'b5f02e74-d693-4557-9759-5b2b00f41d60' AS anon_2, '7dec245e-91d0-5f74-8a12-db0379bda1d6' AS anon_3, '2026-11-22 15:27:34.368916' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'b5f02e74-d693-4557-9759-5b2b00f41d60');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '7bb52dff-7697-4e31-91f6-03ff20ad579a' AS anon_1, 'b5f02e74-d693-4557-9759-5b2b00f41d60' AS anon_2, '8dde78bf-424f-5074-9db7-cec505a44c4e' AS anon_3, '2026-11-22 15:27:34.371420' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'b5f02e74-d693-4557-9759-5b2b00f41d60');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '11e788a0-7d63-49ec-8c7d-72df5890ac56' AS anon_1, 'b5f02e74-d693-4557-9759-5b2b00f41d60' AS anon_2, 'b970aef4-1e72-5951-a001-b3d3c5f2be82' AS anon_3, '2026-11-22 15:27:34.373798' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'b5f02e74-d693-4557-9759-5b2b00f41d60');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'd977ca18-63d8-4921-992b-7b00412ed9bf' AS anon_1, 'b5f02e74-d693-4557-9759-5b2b00f41d60' AS anon_2, 'df38f9b4-503f-5f1b-a715-8f5755730b3f' AS anon_3, '2026-11-22 15:27:34.376464' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'b5f02e74-d693-4557-9759-5b2b00f41d60');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'd55611aa-40fb-4776-9290-daa7ddafa0c9' AS anon_1, 'b5f02e74-d693-4557-9759-5b2b00f41d60' AS anon_2, 'f3fa9bba-ecc7-507a-81d5-540919153af6' AS anon_3, '2026-11-22 15:27:34.379337' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'b5f02e74-d693-4557-9759-5b2b00f41d60');
UPDATE question_items SET job_families_json='["BACKEND", "CPP", "FRONTEND", "SRE"]', position_codes_json='["BACKEND_GENERAL", "CPP_ENGINEER", "FRONTEND", "GO_BACKEND", "JAVA_BACKEND", "PYTHON_BACKEND", "SRE"]', updated_at='2026-11-22 15:27:34.395780+00:00' WHERE question_items.id = 'b5f02e74-d693-4557-9759-5b2b00f41d60' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'APPROVED';
UPDATE question_items SET status='RESTRICTED', review_status='REJECTED', updated_at='2026-11-22 15:27:34.464627+00:00' WHERE question_items.id = 'bf0ba084-4491-4153-8967-8b35c981b83d' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'APPROVED';
UPDATE question_items SET status='RESTRICTED', review_status='REJECTED', updated_at='2026-11-22 15:27:34.519491+00:00' WHERE question_items.id = 'c7ae9b00-a1df-4fb7-9295-225af9251a0a' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'APPROVED';
UPDATE question_items SET status='RESTRICTED', review_status='REJECTED', updated_at='2026-11-22 15:27:34.564042+00:00' WHERE question_items.id = 'cdc24c90-6a58-4c40-9895-5953316f1853' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'APPROVED';
UPDATE question_items SET status='RESTRICTED', review_status='REJECTED', updated_at='2026-11-22 15:27:34.617812+00:00' WHERE question_items.id = 'd3f39bad-9ade-4a49-b512-2436dbaef7c7' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'APPROVED';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'af24eb05-58a0-4211-a823-73b6ca2f4c29' AS anon_1, 'd4fd301b-fb4b-4d0a-8ec6-fb199f289559' AS anon_2, '0e88af15-4e59-5aaa-84ef-558cf4d72734' AS anon_3, '2026-11-22 15:27:34.634334' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'd4fd301b-fb4b-4d0a-8ec6-fb199f289559');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '8d26fa0d-93df-47a0-a57a-73e4bcd87259' AS anon_1, 'd4fd301b-fb4b-4d0a-8ec6-fb199f289559' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:27:34.636151' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'd4fd301b-fb4b-4d0a-8ec6-fb199f289559');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '7dac867f-e82f-432a-b3a3-614912ef6eb1' AS anon_1, 'd4fd301b-fb4b-4d0a-8ec6-fb199f289559' AS anon_2, '7dec245e-91d0-5f74-8a12-db0379bda1d6' AS anon_3, '2026-11-22 15:27:34.638341' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'd4fd301b-fb4b-4d0a-8ec6-fb199f289559');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'f96d371f-582c-4065-b600-d4760edfeab0' AS anon_1, 'd4fd301b-fb4b-4d0a-8ec6-fb199f289559' AS anon_2, '8dde78bf-424f-5074-9db7-cec505a44c4e' AS anon_3, '2026-11-22 15:27:34.640643' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'd4fd301b-fb4b-4d0a-8ec6-fb199f289559');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '66cae033-b95c-45ed-96bc-7682b222b78a' AS anon_1, 'd4fd301b-fb4b-4d0a-8ec6-fb199f289559' AS anon_2, 'b970aef4-1e72-5951-a001-b3d3c5f2be82' AS anon_3, '2026-11-22 15:27:34.643198' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'd4fd301b-fb4b-4d0a-8ec6-fb199f289559');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '509e99f8-49fd-4551-b26a-19782b70fd54' AS anon_1, 'd4fd301b-fb4b-4d0a-8ec6-fb199f289559' AS anon_2, 'df38f9b4-503f-5f1b-a715-8f5755730b3f' AS anon_3, '2026-11-22 15:27:34.645313' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'd4fd301b-fb4b-4d0a-8ec6-fb199f289559');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '52e26c18-67e3-4fac-9c9c-ca7ca918ec10' AS anon_1, 'd4fd301b-fb4b-4d0a-8ec6-fb199f289559' AS anon_2, 'f3fa9bba-ecc7-507a-81d5-540919153af6' AS anon_3, '2026-11-22 15:27:34.649516' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'd4fd301b-fb4b-4d0a-8ec6-fb199f289559');
UPDATE question_items SET job_families_json='["BACKEND", "CPP", "FRONTEND", "SRE"]', position_codes_json='["BACKEND_GENERAL", "CPP_ENGINEER", "FRONTEND", "GO_BACKEND", "JAVA_BACKEND", "PYTHON_BACKEND", "SRE"]', updated_at='2026-11-22 15:27:34.666931+00:00' WHERE question_items.id = 'd4fd301b-fb4b-4d0a-8ec6-fb199f289559' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'APPROVED';
UPDATE question_items SET status='RESTRICTED', review_status='REJECTED', updated_at='2026-11-22 15:27:34.698244+00:00' WHERE question_items.id = 'd6c26635-d826-4d11-ba80-c4277a76e286' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'APPROVED';
UPDATE question_items SET status='RESTRICTED', review_status='REJECTED', updated_at='2026-11-22 15:27:34.704595+00:00' WHERE question_items.id = 'd7f25a20-31ff-445f-8bad-9051d1651c3e' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'APPROVED';
UPDATE question_items SET status='RESTRICTED', review_status='REJECTED', updated_at='2026-11-22 15:27:34.713793+00:00' WHERE question_items.id = 'da2fbcda-ef81-4e96-973d-457280b218ca' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'APPROVED';
UPDATE question_items SET status='RESTRICTED', review_status='REJECTED', updated_at='2026-11-22 15:27:34.733915+00:00' WHERE question_items.id = 'dbe56969-15b1-4a90-b747-c08ad5410e09' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'APPROVED';
UPDATE question_items SET status='RESTRICTED', review_status='REJECTED', updated_at='2026-11-22 15:27:34.741202+00:00' WHERE question_items.id = 'dbf19572-5d22-475c-b3b0-845e42f37ff3' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'APPROVED';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '2bcfd82d-275e-44c4-bcb2-41628d58326a' AS anon_1, 'e1c601e4-4fc4-41bd-8f38-107bb579406d' AS anon_2, '0e88af15-4e59-5aaa-84ef-558cf4d72734' AS anon_3, '2026-11-22 15:27:34.776010' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'e1c601e4-4fc4-41bd-8f38-107bb579406d');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'b3943b70-7cbe-477e-937e-be1e9bf8fb26' AS anon_1, 'e1c601e4-4fc4-41bd-8f38-107bb579406d' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:27:34.779162' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'e1c601e4-4fc4-41bd-8f38-107bb579406d');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'b6ecf0c1-d7d0-4592-ab9f-c427f69dec91' AS anon_1, 'e1c601e4-4fc4-41bd-8f38-107bb579406d' AS anon_2, '7dec245e-91d0-5f74-8a12-db0379bda1d6' AS anon_3, '2026-11-22 15:27:34.782306' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'e1c601e4-4fc4-41bd-8f38-107bb579406d');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '6bb8350b-39d3-4617-91da-fd77157f2013' AS anon_1, 'e1c601e4-4fc4-41bd-8f38-107bb579406d' AS anon_2, '8dde78bf-424f-5074-9db7-cec505a44c4e' AS anon_3, '2026-11-22 15:27:34.784305' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'e1c601e4-4fc4-41bd-8f38-107bb579406d');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '7a73514d-f30e-4994-a758-3d0c0e2146ef' AS anon_1, 'e1c601e4-4fc4-41bd-8f38-107bb579406d' AS anon_2, 'b970aef4-1e72-5951-a001-b3d3c5f2be82' AS anon_3, '2026-11-22 15:27:34.786137' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'e1c601e4-4fc4-41bd-8f38-107bb579406d');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '838a885b-0039-4ee3-9562-4e7938a7c9dc' AS anon_1, 'e1c601e4-4fc4-41bd-8f38-107bb579406d' AS anon_2, 'df38f9b4-503f-5f1b-a715-8f5755730b3f' AS anon_3, '2026-11-22 15:27:34.787962' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'e1c601e4-4fc4-41bd-8f38-107bb579406d');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '2821c693-e8a2-41c7-809c-179eb422beaa' AS anon_1, 'e1c601e4-4fc4-41bd-8f38-107bb579406d' AS anon_2, 'f3fa9bba-ecc7-507a-81d5-540919153af6' AS anon_3, '2026-11-22 15:27:34.790041' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'e1c601e4-4fc4-41bd-8f38-107bb579406d');
UPDATE question_items SET job_families_json='["BACKEND", "CPP", "FRONTEND", "SRE"]', position_codes_json='["BACKEND_GENERAL", "CPP_ENGINEER", "FRONTEND", "GO_BACKEND", "JAVA_BACKEND", "PYTHON_BACKEND", "SRE"]', updated_at='2026-11-22 15:27:34.806113+00:00' WHERE question_items.id = 'e1c601e4-4fc4-41bd-8f38-107bb579406d' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'APPROVED';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '94ad2f49-7157-49ad-ade3-6c9317102bfa' AS anon_1, 'e7f25292-6440-42c8-a292-a86ddd9163d0' AS anon_2, '5c9b4112-90ed-5e5c-9b8b-4e4a209af670' AS anon_3, '2026-11-22 15:27:34.842887' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'e7f25292-6440-42c8-a292-a86ddd9163d0');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'b8d316ed-cbcf-4e96-9be8-b87d684a1c72' AS anon_1, 'e7f25292-6440-42c8-a292-a86ddd9163d0' AS anon_2, '648ec5b0-f733-5032-a263-6fd8b76c7638' AS anon_3, '2026-11-22 15:27:34.845409' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'e7f25292-6440-42c8-a292-a86ddd9163d0');
UPDATE question_items SET job_families_json='["AI"]', position_codes_json='["AI_ALGORITHM", "AI_APPLICATION"]', updated_at='2026-11-22 15:27:34.858285+00:00' WHERE question_items.id = 'e7f25292-6440-42c8-a292-a86ddd9163d0' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'APPROVED';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'd2bcbb61-556e-4054-9c01-35a2a35e2676' AS anon_1, 'e9e300ac-283e-4372-8922-5eb90a55acf8' AS anon_2, '5c9b4112-90ed-5e5c-9b8b-4e4a209af670' AS anon_3, '2026-11-22 15:27:34.882539' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'e9e300ac-283e-4372-8922-5eb90a55acf8');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '4f3f04a7-edcf-4fc5-8602-5f2b90a038f0' AS anon_1, 'e9e300ac-283e-4372-8922-5eb90a55acf8' AS anon_2, '648ec5b0-f733-5032-a263-6fd8b76c7638' AS anon_3, '2026-11-22 15:27:34.886032' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'e9e300ac-283e-4372-8922-5eb90a55acf8');
UPDATE question_items SET job_families_json='["AI"]', position_codes_json='["AI_ALGORITHM", "AI_APPLICATION"]', updated_at='2026-11-22 15:27:34.898477+00:00' WHERE question_items.id = 'e9e300ac-283e-4372-8922-5eb90a55acf8' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'APPROVED';
UPDATE question_items SET status='RESTRICTED', review_status='REJECTED', updated_at='2026-11-22 15:27:34.905157+00:00' WHERE question_items.id = 'ea3c87ef-9f3d-401b-99a7-1df5c6485fd5' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'APPROVED';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'd1cd4cae-6fba-4d5e-9377-7e0eede84881' AS anon_1, 'edb84968-43b2-4d68-98be-38aed56102e8' AS anon_2, '5c9b4112-90ed-5e5c-9b8b-4e4a209af670' AS anon_3, '2026-11-22 15:27:34.934267' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'edb84968-43b2-4d68-98be-38aed56102e8');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '9ccf0752-db4f-43b8-bc23-353418e2fe70' AS anon_1, 'edb84968-43b2-4d68-98be-38aed56102e8' AS anon_2, '648ec5b0-f733-5032-a263-6fd8b76c7638' AS anon_3, '2026-11-22 15:27:34.935762' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'edb84968-43b2-4d68-98be-38aed56102e8');
UPDATE question_items SET job_families_json='["AI"]', position_codes_json='["AI_ALGORITHM", "AI_APPLICATION"]', updated_at='2026-11-22 15:27:34.943454+00:00' WHERE question_items.id = 'edb84968-43b2-4d68-98be-38aed56102e8' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'APPROVED';
UPDATE question_items SET status='RESTRICTED', review_status='REJECTED', updated_at='2026-11-22 15:27:35.046384+00:00' WHERE question_items.id = 'f2a0c324-3ff4-4d37-8bb2-656ffbe60658' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'APPROVED';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '5899e18e-61ac-4d42-b513-5bf33ee3b680' AS anon_1, 'f4e3ffdb-3e26-48d1-9762-69604f12be27' AS anon_2, '5c9b4112-90ed-5e5c-9b8b-4e4a209af670' AS anon_3, '2026-11-22 15:27:35.091454' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'f4e3ffdb-3e26-48d1-9762-69604f12be27');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '5d8d2a30-d6d1-45f5-bf44-6195dcbd6328' AS anon_1, 'f4e3ffdb-3e26-48d1-9762-69604f12be27' AS anon_2, '648ec5b0-f733-5032-a263-6fd8b76c7638' AS anon_3, '2026-11-22 15:27:35.093401' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'f4e3ffdb-3e26-48d1-9762-69604f12be27');
UPDATE question_items SET job_families_json='["AI"]', position_codes_json='["AI_ALGORITHM", "AI_APPLICATION"]', updated_at='2026-11-22 15:27:35.102393+00:00' WHERE question_items.id = 'f4e3ffdb-3e26-48d1-9762-69604f12be27' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'APPROVED';
UPDATE question_items SET status='RESTRICTED', review_status='REJECTED', updated_at='2026-11-22 15:27:35.148239+00:00' WHERE question_items.id = 'f8fab179-3148-4b23-874d-027893ed3782' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'APPROVED';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '4466e04c-47f8-48d4-935f-1667524564fc' AS anon_1, 'fb8d8b8f-2bb1-47a1-ab14-b18f0706c9e6' AS anon_2, '0e88af15-4e59-5aaa-84ef-558cf4d72734' AS anon_3, '2026-11-22 15:27:35.175647' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'fb8d8b8f-2bb1-47a1-ab14-b18f0706c9e6');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '553de60e-af19-4fcf-97af-ff68d62ced25' AS anon_1, 'fb8d8b8f-2bb1-47a1-ab14-b18f0706c9e6' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-22 15:27:35.177210' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'fb8d8b8f-2bb1-47a1-ab14-b18f0706c9e6');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '8141c7a0-9ed7-49fd-9f96-cf165db1e3ab' AS anon_1, 'fb8d8b8f-2bb1-47a1-ab14-b18f0706c9e6' AS anon_2, '7dec245e-91d0-5f74-8a12-db0379bda1d6' AS anon_3, '2026-11-22 15:27:35.179478' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'fb8d8b8f-2bb1-47a1-ab14-b18f0706c9e6');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '39a1196d-8449-4b71-9841-902bf055dfad' AS anon_1, 'fb8d8b8f-2bb1-47a1-ab14-b18f0706c9e6' AS anon_2, '8dde78bf-424f-5074-9db7-cec505a44c4e' AS anon_3, '2026-11-22 15:27:35.181529' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'fb8d8b8f-2bb1-47a1-ab14-b18f0706c9e6');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '0ca44b13-5cf1-4f29-b864-e320d7beddab' AS anon_1, 'fb8d8b8f-2bb1-47a1-ab14-b18f0706c9e6' AS anon_2, 'b970aef4-1e72-5951-a001-b3d3c5f2be82' AS anon_3, '2026-11-22 15:27:35.183635' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'fb8d8b8f-2bb1-47a1-ab14-b18f0706c9e6');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '37120e85-78c6-430d-adee-45f9dad9b5d4' AS anon_1, 'fb8d8b8f-2bb1-47a1-ab14-b18f0706c9e6' AS anon_2, 'df38f9b4-503f-5f1b-a715-8f5755730b3f' AS anon_3, '2026-11-22 15:27:35.185155' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'fb8d8b8f-2bb1-47a1-ab14-b18f0706c9e6');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '2a595e23-b2cf-4350-90b3-59ec03dc49e1' AS anon_1, 'fb8d8b8f-2bb1-47a1-ab14-b18f0706c9e6' AS anon_2, 'f3fa9bba-ecc7-507a-81d5-540919153af6' AS anon_3, '2026-11-22 15:27:35.187282' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'fb8d8b8f-2bb1-47a1-ab14-b18f0706c9e6');
UPDATE question_items SET job_families_json='["BACKEND", "CPP", "FRONTEND", "SRE"]', position_codes_json='["BACKEND_GENERAL", "CPP_ENGINEER", "FRONTEND", "GO_BACKEND", "JAVA_BACKEND", "PYTHON_BACKEND", "SRE"]', updated_at='2026-11-22 15:27:35.205924+00:00' WHERE question_items.id = 'fb8d8b8f-2bb1-47a1-ab14-b18f0706c9e6' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'APPROVED';
UPDATE question_items SET status='RESTRICTED', review_status='REJECTED', updated_at='2026-11-22 15:27:35.227319+00:00' WHERE question_items.id = 'fe48b401-f6f7-4561-ad2c-7fdf2596de71' AND question_items.status = 'ACTIVE' AND question_items.review_status = 'APPROVED';
COMMIT;
