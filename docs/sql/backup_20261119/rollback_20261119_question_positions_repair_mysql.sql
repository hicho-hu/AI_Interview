-- 仅适用本轮修正后、人工进一步编辑前；按快照恢复，不回滚结构。
-- 待审核新题岗位回填与误收修正；不修改已审核题目。无DDL。执行前保留备份。
SET NAMES utf8mb4;
START TRANSACTION;
UPDATE question_items SET job_families_json='[]', position_codes_json='[]', updated_at='2026-11-19 12:50:26.325985+00:00' WHERE question_items.id = 'f3edd200-a712-4f68-9a6f-5b432f175edb' AND question_items.review_status = 'PENDING';
DELETE FROM question_position_links WHERE question_position_links.id = '8c140560-56ce-4e9f-bec4-40a6fab0a8b9' AND question_position_links.question_id IN (SELECT question_items.id 
FROM question_items 
WHERE question_items.review_status = 'PENDING');
DELETE FROM question_position_links WHERE question_position_links.id = 'ebb9e4da-24af-469b-b824-0814604b5ed7' AND question_position_links.question_id IN (SELECT question_items.id 
FROM question_items 
WHERE question_items.review_status = 'PENDING');
DELETE FROM question_position_links WHERE question_position_links.id = '0263125c-4bd2-4bdd-90d8-31362acd3e3c' AND question_position_links.question_id IN (SELECT question_items.id 
FROM question_items 
WHERE question_items.review_status = 'PENDING');
DELETE FROM question_position_links WHERE question_position_links.id = '20cf5cb8-c964-4c19-8785-2a6730eadc66' AND question_position_links.question_id IN (SELECT question_items.id 
FROM question_items 
WHERE question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='[]', position_codes_json='[]', updated_at='2026-11-19 12:50:26.300493+00:00' WHERE question_items.id = 'f0b5916f-02e0-4da6-937b-7bb61d54fc6d' AND question_items.review_status = 'PENDING';
DELETE FROM question_position_links WHERE question_position_links.id = '37ed0667-170a-4d51-9331-91258148695b' AND question_position_links.question_id IN (SELECT question_items.id 
FROM question_items 
WHERE question_items.review_status = 'PENDING');
DELETE FROM question_position_links WHERE question_position_links.id = '7d480bb3-752a-4f3a-bb5d-259d543309cf' AND question_position_links.question_id IN (SELECT question_items.id 
FROM question_items 
WHERE question_items.review_status = 'PENDING');
DELETE FROM question_position_links WHERE question_position_links.id = 'b20e33af-a61b-4538-b0dc-2b9045f78053' AND question_position_links.question_id IN (SELECT question_items.id 
FROM question_items 
WHERE question_items.review_status = 'PENDING');
DELETE FROM question_position_links WHERE question_position_links.id = 'e4e84eef-46ca-4fd9-8ddf-ca28498d19b2' AND question_position_links.question_id IN (SELECT question_items.id 
FROM question_items 
WHERE question_items.review_status = 'PENDING');
COMMIT;

-- 仅适用本轮修正后、人工进一步编辑前；按快照恢复，不回滚结构。
-- 待审核新题岗位回填与误收修正；不修改已审核题目。无DDL。执行前保留备份。
SET NAMES utf8mb4;
START TRANSACTION;
UPDATE question_items SET status='ACTIVE', updated_at='2026-11-19 12:49:05.372269+00:00' WHERE question_items.id = 'f243b9ae-6fa9-4399-b15c-101916a70921' AND question_items.review_status = 'PENDING';
UPDATE question_items SET status='ACTIVE', updated_at='2026-11-19 12:49:05.367194+00:00' WHERE question_items.id = 'f1c88741-5e43-4fbb-b3cd-9dc392c1cb8b' AND question_items.review_status = 'PENDING';
UPDATE question_items SET status='ACTIVE', updated_at='2026-11-19 12:49:05.362635+00:00' WHERE question_items.id = 'b5d820a6-214c-4ca1-b9ba-f45921a21c67' AND question_items.review_status = 'PENDING';
UPDATE question_items SET status='ACTIVE', updated_at='2026-11-19 12:49:05.357780+00:00' WHERE question_items.id = 'b46db7cf-1961-4471-9f7c-5ae0c939c881' AND question_items.review_status = 'PENDING';
UPDATE question_items SET status='ACTIVE', updated_at='2026-11-19 12:49:05.352736+00:00' WHERE question_items.id = 'a48791a2-d9c8-416c-b1b9-78998d1ae04a' AND question_items.review_status = 'PENDING';
UPDATE question_items SET status='ACTIVE', updated_at='2026-11-19 12:49:05.348258+00:00' WHERE question_items.id = '5fa57c6c-9f2d-4345-ba54-b7f44f8739c0' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='[]', position_codes_json='[]', updated_at='2026-11-19 12:49:05.343876+00:00' WHERE question_items.id = 'f98e1868-7d60-4a3c-a5e0-960821d07aa6' AND question_items.review_status = 'PENDING';
DELETE FROM question_position_links WHERE question_position_links.id = 'b8419985-cab1-41c3-bd0c-0dba0ee9de6e' AND question_position_links.question_id IN (SELECT question_items.id 
FROM question_items 
WHERE question_items.review_status = 'PENDING');
UPDATE question_company_links SET association_type='PUBLIC_REPORT', updated_at='2026-11-19 12:49:05.336328' WHERE question_company_links.id = 'cf3b9f99-a696-4935-adbf-96e3709a329e' AND question_company_links.question_id IN (SELECT question_items.id 
FROM question_items 
WHERE question_items.review_status = 'PENDING');
UPDATE question_items SET status='ACTIVE', updated_at='2026-11-19 12:49:05.323498+00:00' WHERE question_items.id = 'f905f367-a04e-4e96-a030-eefcc61c94c0' AND question_items.review_status = 'PENDING';
UPDATE question_items SET status='ACTIVE', updated_at='2026-11-19 12:49:05.316480+00:00' WHERE question_items.id = 'f1787bc3-b916-40a8-a932-8ddf61ab6cac' AND question_items.review_status = 'PENDING';
UPDATE question_items SET status='ACTIVE', updated_at='2026-11-19 12:49:05.307608+00:00' WHERE question_items.id = 'e8be137e-2a14-4cb7-8d22-d565ef7e0985' AND question_items.review_status = 'PENDING';
UPDATE question_items SET status='ACTIVE', updated_at='2026-11-19 12:49:05.302094+00:00' WHERE question_items.id = 'e15501be-3d09-446d-9c1e-4155409baa4c' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='[]', position_codes_json='[]', updated_at='2026-11-19 12:49:05.297468+00:00' WHERE question_items.id = 'dea7c583-2a0f-4bd5-8794-320ed82ea68a' AND question_items.review_status = 'PENDING';
DELETE FROM question_position_links WHERE question_position_links.id = '59889ead-10ce-4642-877b-55df93e8b47f' AND question_position_links.question_id IN (SELECT question_items.id 
FROM question_items 
WHERE question_items.review_status = 'PENDING');
UPDATE question_items SET status='ACTIVE', updated_at='2026-11-19 12:49:05.281758+00:00' WHERE question_items.id = 'ce94481d-0eab-4af3-a9a6-5381e5f106ce' AND question_items.review_status = 'PENDING';
UPDATE question_items SET status='ACTIVE', updated_at='2026-11-19 12:49:05.277394+00:00' WHERE question_items.id = 'c9011a6d-deca-4e48-9740-b27fc4a0b09c' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='[]', position_codes_json='[]', updated_at='2026-11-19 12:49:05.272043+00:00' WHERE question_items.id = 'c3ec955c-5c7a-49f5-ab49-754cdfa308f6' AND question_items.review_status = 'PENDING';
DELETE FROM question_position_links WHERE question_position_links.id = '8c9b47c6-4b1d-4e72-8e96-f7a570cc4544' AND question_position_links.question_id IN (SELECT question_items.id 
FROM question_items 
WHERE question_items.review_status = 'PENDING');
UPDATE question_items SET status='ACTIVE', updated_at='2026-11-19 12:49:05.255959+00:00' WHERE question_items.id = 'b9aae66d-d3b8-46d1-9b8f-3833a9242f39' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='[]', position_codes_json='[]', updated_at='2026-11-19 12:49:05.250671+00:00' WHERE question_items.id = 'a3b0cc0b-a60d-4639-a717-b8135e2078b7' AND question_items.review_status = 'PENDING';
DELETE FROM question_position_links WHERE question_position_links.id = 'a37c035a-b496-438f-ad6e-daf8538dd6c6' AND question_position_links.question_id IN (SELECT question_items.id 
FROM question_items 
WHERE question_items.review_status = 'PENDING');
DELETE FROM question_position_links WHERE question_position_links.id = 'ecbd46c9-4f41-47fb-baed-31b85e8f8c58' AND question_position_links.question_id IN (SELECT question_items.id 
FROM question_items 
WHERE question_items.review_status = 'PENDING');
DELETE FROM question_position_links WHERE question_position_links.id = 'b50b58bd-a346-41c8-9ea1-e97087923673' AND question_position_links.question_id IN (SELECT question_items.id 
FROM question_items 
WHERE question_items.review_status = 'PENDING');
DELETE FROM question_position_links WHERE question_position_links.id = 'c57afb2b-cd00-4437-b72f-fcb87be607e9' AND question_position_links.question_id IN (SELECT question_items.id 
FROM question_items 
WHERE question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='[]', position_codes_json='[]', updated_at='2026-11-19 12:49:05.225797+00:00' WHERE question_items.id = 'a03babc4-6969-4fd7-bb4e-139dc09492dd' AND question_items.review_status = 'PENDING';
DELETE FROM question_position_links WHERE question_position_links.id = '5117ae89-15b8-41f4-b04b-d8cc62e38212' AND question_position_links.question_id IN (SELECT question_items.id 
FROM question_items 
WHERE question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='[]', position_codes_json='[]', updated_at='2026-11-19 12:49:05.211853+00:00' WHERE question_items.id = '9fecd042-06a9-4886-9ed3-1321d7f29910' AND question_items.review_status = 'PENDING';
DELETE FROM question_position_links WHERE question_position_links.id = 'b9d5bd20-4b6f-4364-8d9b-9cb546081d0f' AND question_position_links.question_id IN (SELECT question_items.id 
FROM question_items 
WHERE question_items.review_status = 'PENDING');
UPDATE question_items SET status='ACTIVE', updated_at='2026-11-19 12:49:05.197915+00:00' WHERE question_items.id = '92ffd661-700c-4376-ab86-03f2d3df089f' AND question_items.review_status = 'PENDING';
UPDATE question_items SET status='ACTIVE', updated_at='2026-11-19 12:49:05.193683+00:00' WHERE question_items.id = '88dbaa80-55c9-4ff9-90a0-09ad4d1476ff' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='[]', position_codes_json='[]', updated_at='2026-11-19 12:49:05.188535+00:00' WHERE question_items.id = '85a2db33-a0e5-42ba-8319-197a8a543709' AND question_items.review_status = 'PENDING';
DELETE FROM question_position_links WHERE question_position_links.id = '5164d4a0-fd80-4770-986b-7087b64b7582' AND question_position_links.question_id IN (SELECT question_items.id 
FROM question_items 
WHERE question_items.review_status = 'PENDING');
UPDATE question_company_links SET association_type='PUBLIC_REPORT', updated_at='2026-11-19 12:49:05.181411' WHERE question_company_links.id = '7b4c3ccb-ee40-4a4b-9c16-8efe10cef150' AND question_company_links.question_id IN (SELECT question_items.id 
FROM question_items 
WHERE question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='[]', position_codes_json='[]', updated_at='2026-11-19 12:49:05.170125+00:00' WHERE question_items.id = '802c00d7-7a1c-4894-8af6-841996d0e058' AND question_items.review_status = 'PENDING';
DELETE FROM question_position_links WHERE question_position_links.id = 'f0c03ff7-51aa-4529-867f-656b33526f20' AND question_position_links.question_id IN (SELECT question_items.id 
FROM question_items 
WHERE question_items.review_status = 'PENDING');
UPDATE question_company_links SET association_type='PUBLIC_REPORT', updated_at='2026-11-19 12:49:05.163840' WHERE question_company_links.id = '8c932c9c-429d-49e4-9c06-2f6eba1387f0' AND question_company_links.question_id IN (SELECT question_items.id 
FROM question_items 
WHERE question_items.review_status = 'PENDING');
UPDATE question_items SET status='ACTIVE', updated_at='2026-11-19 12:49:05.152810+00:00' WHERE question_items.id = '765239b1-8f24-40a2-b644-cad7e49148d0' AND question_items.review_status = 'PENDING';
UPDATE question_items SET status='ACTIVE', updated_at='2026-11-19 12:49:05.148481+00:00' WHERE question_items.id = '757cdadb-b119-4da3-94c9-350ec2f44644' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='[]', position_codes_json='[]', updated_at='2026-11-19 12:49:05.142665+00:00' WHERE question_items.id = '74f2f9bc-3a52-4049-85d8-2dce7d0a0f5a' AND question_items.review_status = 'PENDING';
DELETE FROM question_position_links WHERE question_position_links.id = '51e4c8ea-b57a-4be6-b4bf-9d5b1f4177c6' AND question_position_links.question_id IN (SELECT question_items.id 
FROM question_items 
WHERE question_items.review_status = 'PENDING');
UPDATE question_company_links SET association_type='PUBLIC_REPORT', updated_at='2026-11-19 12:49:05.135988' WHERE question_company_links.id = '1e3f53b7-77f1-405b-b02f-1b13206adf37' AND question_company_links.question_id IN (SELECT question_items.id 
FROM question_items 
WHERE question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='[]', position_codes_json='[]', updated_at='2026-11-19 12:49:05.124993+00:00' WHERE question_items.id = '732bc602-33d3-45ab-ac31-a942329e2575' AND question_items.review_status = 'PENDING';
DELETE FROM question_position_links WHERE question_position_links.id = '8fa22d9e-dce8-41e0-b0fe-67798c6b23fb' AND question_position_links.question_id IN (SELECT question_items.id 
FROM question_items 
WHERE question_items.review_status = 'PENDING');
UPDATE question_company_links SET association_type='PUBLIC_REPORT', updated_at='2026-11-19 12:49:05.117905' WHERE question_company_links.id = '99361f61-1345-4c6f-aef5-f606b94a566f' AND question_company_links.question_id IN (SELECT question_items.id 
FROM question_items 
WHERE question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='[]', position_codes_json='[]', updated_at='2026-11-19 12:49:05.106762+00:00' WHERE question_items.id = '729e0a73-157c-41bb-b8e8-9837dcb80d3e' AND question_items.review_status = 'PENDING';
DELETE FROM question_position_links WHERE question_position_links.id = '5e2e0db9-e045-4033-87c0-e833a934ce66' AND question_position_links.question_id IN (SELECT question_items.id 
FROM question_items 
WHERE question_items.review_status = 'PENDING');
DELETE FROM question_position_links WHERE question_position_links.id = 'dde6763e-10b1-4510-87aa-26daecb82365' AND question_position_links.question_id IN (SELECT question_items.id 
FROM question_items 
WHERE question_items.review_status = 'PENDING');
DELETE FROM question_position_links WHERE question_position_links.id = '11827214-e1ab-4dd0-b911-477cdefe21be' AND question_position_links.question_id IN (SELECT question_items.id 
FROM question_items 
WHERE question_items.review_status = 'PENDING');
DELETE FROM question_position_links WHERE question_position_links.id = '37e54ae1-4bcd-47ce-9784-5e044fb1950a' AND question_position_links.question_id IN (SELECT question_items.id 
FROM question_items 
WHERE question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='[]', position_codes_json='[]', updated_at='2026-11-19 12:49:05.080504+00:00' WHERE question_items.id = '6e7f50f9-9d41-47f6-af6c-e394e70aaf87' AND question_items.review_status = 'PENDING';
DELETE FROM question_position_links WHERE question_position_links.id = '29bb72fc-b745-4d92-97eb-719ee4ff66ae' AND question_position_links.question_id IN (SELECT question_items.id 
FROM question_items 
WHERE question_items.review_status = 'PENDING');
UPDATE question_company_links SET association_type='PUBLIC_REPORT', updated_at='2026-11-19 12:49:05.073568' WHERE question_company_links.id = '66471822-36c3-4a68-b5f7-3b9d69ec62d5' AND question_company_links.question_id IN (SELECT question_items.id 
FROM question_items 
WHERE question_items.review_status = 'PENDING');
UPDATE question_items SET status='ACTIVE', updated_at='2026-11-19 12:49:05.062698+00:00' WHERE question_items.id = '63891b55-a68b-4a94-832a-4465ab1d6043' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='[]', position_codes_json='[]', updated_at='2026-11-19 12:49:05.058181+00:00' WHERE question_items.id = '5e10022d-096d-4632-8a0f-aa359deb879a' AND question_items.review_status = 'PENDING';
DELETE FROM question_position_links WHERE question_position_links.id = '7e380c79-06bb-4c1e-af58-2065c7486001' AND question_position_links.question_id IN (SELECT question_items.id 
FROM question_items 
WHERE question_items.review_status = 'PENDING');
UPDATE question_company_links SET association_type='PUBLIC_REPORT', updated_at='2026-11-19 12:49:05.051446' WHERE question_company_links.id = '03cdd3ba-8669-4e5a-b9ac-0ce60d5eb9a8' AND question_company_links.question_id IN (SELECT question_items.id 
FROM question_items 
WHERE question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='[]', position_codes_json='[]', updated_at='2026-11-19 12:49:05.040395+00:00' WHERE question_items.id = '5adcc0e9-cc9d-4fdb-8f14-6a9dfbbcea9a' AND question_items.review_status = 'PENDING';
DELETE FROM question_position_links WHERE question_position_links.id = '31c37cb9-7330-4a61-a12b-c54c94dcd4c7' AND question_position_links.question_id IN (SELECT question_items.id 
FROM question_items 
WHERE question_items.review_status = 'PENDING');
UPDATE question_company_links SET association_type='PUBLIC_REPORT', updated_at='2026-11-19 12:49:05.033221' WHERE question_company_links.id = '29212f29-272c-48ac-9424-246a9fbf87d3' AND question_company_links.question_id IN (SELECT question_items.id 
FROM question_items 
WHERE question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='[]', position_codes_json='[]', updated_at='2026-11-19 12:49:05.022836+00:00' WHERE question_items.id = '4fb72762-8681-4fe8-abeb-c0a606270b4b' AND question_items.review_status = 'PENDING';
DELETE FROM question_position_links WHERE question_position_links.id = 'f3c071b9-cb13-4eae-8242-2da9abb67909' AND question_position_links.question_id IN (SELECT question_items.id 
FROM question_items 
WHERE question_items.review_status = 'PENDING');
UPDATE question_company_links SET association_type='PUBLIC_REPORT', updated_at='2026-11-19 12:49:05.016148' WHERE question_company_links.id = 'c39d4ff7-d10f-4691-9adb-3acbb4c5fb93' AND question_company_links.question_id IN (SELECT question_items.id 
FROM question_items 
WHERE question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='[]', position_codes_json='[]', updated_at='2026-11-19 12:49:05.005355+00:00' WHERE question_items.id = '49200a26-d5dc-4e06-a5bd-e7aa6b8e0847' AND question_items.review_status = 'PENDING';
DELETE FROM question_position_links WHERE question_position_links.id = 'a31d6b73-0815-43de-a45c-4aefb2bb7248' AND question_position_links.question_id IN (SELECT question_items.id 
FROM question_items 
WHERE question_items.review_status = 'PENDING');
UPDATE question_company_links SET association_type='PUBLIC_REPORT', updated_at='2026-11-19 12:49:04.998571' WHERE question_company_links.id = '8ffb5a97-14dc-41d9-8294-349a941a9618' AND question_company_links.question_id IN (SELECT question_items.id 
FROM question_items 
WHERE question_items.review_status = 'PENDING');
UPDATE question_items SET status='ACTIVE', updated_at='2026-11-19 12:49:04.988611+00:00' WHERE question_items.id = '46af041b-0b5c-4890-a6e2-e813003c78ae' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='[]', position_codes_json='[]', updated_at='2026-11-19 12:49:04.984247+00:00' WHERE question_items.id = '462efdec-5c37-4505-8d4e-84d380d34adb' AND question_items.review_status = 'PENDING';
DELETE FROM question_position_links WHERE question_position_links.id = '2f96790f-855a-466a-8376-d40c80e2a2ef' AND question_position_links.question_id IN (SELECT question_items.id 
FROM question_items 
WHERE question_items.review_status = 'PENDING');
DELETE FROM question_position_links WHERE question_position_links.id = 'e2872aae-4f40-482f-be31-1082ec4e172c' AND question_position_links.question_id IN (SELECT question_items.id 
FROM question_items 
WHERE question_items.review_status = 'PENDING');
DELETE FROM question_position_links WHERE question_position_links.id = '342e4601-c304-415b-adab-cdac8ddda2bf' AND question_position_links.question_id IN (SELECT question_items.id 
FROM question_items 
WHERE question_items.review_status = 'PENDING');
DELETE FROM question_position_links WHERE question_position_links.id = '32486023-5035-45f9-9521-02b19bed40f9' AND question_position_links.question_id IN (SELECT question_items.id 
FROM question_items 
WHERE question_items.review_status = 'PENDING');
UPDATE question_items SET status='ACTIVE', updated_at='2026-11-19 12:49:04.959048+00:00' WHERE question_items.id = '334547c3-0a27-4e26-955e-845cb2325514' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='[]', position_codes_json='[]', updated_at='2026-11-19 12:49:04.952180+00:00' WHERE question_items.id = '2fbda038-2ed1-4f31-8c8f-4739688e49c4' AND question_items.review_status = 'PENDING';
DELETE FROM question_position_links WHERE question_position_links.id = 'ad25d029-3522-4034-aeda-b1ca223a612e' AND question_position_links.question_id IN (SELECT question_items.id 
FROM question_items 
WHERE question_items.review_status = 'PENDING');
UPDATE question_company_links SET association_type='PUBLIC_REPORT', updated_at='2026-11-19 12:49:04.945234' WHERE question_company_links.id = 'cb8901cc-9f21-4cd1-b50c-bce4083cfeed' AND question_company_links.question_id IN (SELECT question_items.id 
FROM question_items 
WHERE question_items.review_status = 'PENDING');
UPDATE question_items SET status='ACTIVE', updated_at='2026-11-19 12:49:04.932920+00:00' WHERE question_items.id = '298d8116-0936-47de-b5a2-8d28f03c97ce' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='[]', position_codes_json='[]', updated_at='2026-11-19 12:49:04.928648+00:00' WHERE question_items.id = '25a7fff4-c694-49e4-be84-0b7df76cdc98' AND question_items.review_status = 'PENDING';
DELETE FROM question_position_links WHERE question_position_links.id = '5fda7665-6ad0-4da7-9169-b269baa272c3' AND question_position_links.question_id IN (SELECT question_items.id 
FROM question_items 
WHERE question_items.review_status = 'PENDING');
UPDATE question_company_links SET association_type='PUBLIC_REPORT', updated_at='2026-11-19 12:49:04.921643' WHERE question_company_links.id = '4c37be04-9069-415d-901f-931c1d1498d1' AND question_company_links.question_id IN (SELECT question_items.id 
FROM question_items 
WHERE question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='[]', position_codes_json='[]', updated_at='2026-11-19 12:49:04.910053+00:00' WHERE question_items.id = '24acf237-41f6-4fc4-922f-b28dd53db1f1' AND question_items.review_status = 'PENDING';
DELETE FROM question_position_links WHERE question_position_links.id = '1a1ac2fb-2400-4c22-97ad-1ca5ac02fe4a' AND question_position_links.question_id IN (SELECT question_items.id 
FROM question_items 
WHERE question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='[]', position_codes_json='[]', updated_at='2026-11-19 12:49:04.897430+00:00' WHERE question_items.id = '21ab3447-4e14-40e3-bf2e-7ec6f64d7e4f' AND question_items.review_status = 'PENDING';
DELETE FROM question_position_links WHERE question_position_links.id = '7681dabf-d727-47cb-a8f8-58da93b0f625' AND question_position_links.question_id IN (SELECT question_items.id 
FROM question_items 
WHERE question_items.review_status = 'PENDING');
DELETE FROM question_position_links WHERE question_position_links.id = 'd2febf59-a17d-4f97-91c7-80e75d96d3df' AND question_position_links.question_id IN (SELECT question_items.id 
FROM question_items 
WHERE question_items.review_status = 'PENDING');
UPDATE question_items SET status='ACTIVE', updated_at='2026-11-19 12:49:04.877929+00:00' WHERE question_items.id = '216f7dba-352c-44b9-a35b-4d4293bead85' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='[]', position_codes_json='[]', updated_at='2026-11-19 12:49:04.873381+00:00' WHERE question_items.id = '18bda982-9e20-45a3-8111-b12e0fe1e2ca' AND question_items.review_status = 'PENDING';
DELETE FROM question_position_links WHERE question_position_links.id = '19968958-9972-4ce0-9635-4cbddeb5545b' AND question_position_links.question_id IN (SELECT question_items.id 
FROM question_items 
WHERE question_items.review_status = 'PENDING');
UPDATE question_company_links SET association_type='PUBLIC_REPORT', updated_at='2026-11-19 12:49:04.866917' WHERE question_company_links.id = 'b84f456e-2a10-4a43-8f38-f70972fb4667' AND question_company_links.question_id IN (SELECT question_items.id 
FROM question_items 
WHERE question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='[]', position_codes_json='[]', updated_at='2026-11-19 12:49:04.854732+00:00' WHERE question_items.id = '15d2211e-b788-47dd-824f-d828bc245410' AND question_items.review_status = 'PENDING';
DELETE FROM question_position_links WHERE question_position_links.id = '1baaab4e-dbc3-4f3f-a395-012f5119221a' AND question_position_links.question_id IN (SELECT question_items.id 
FROM question_items 
WHERE question_items.review_status = 'PENDING');
UPDATE question_company_links SET association_type='PUBLIC_REPORT', updated_at='2026-11-19 12:49:04.848517' WHERE question_company_links.id = '94b6539d-94ad-447d-bbfa-245d88781612' AND question_company_links.question_id IN (SELECT question_items.id 
FROM question_items 
WHERE question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='[]', position_codes_json='[]', updated_at='2026-11-19 12:49:04.831731+00:00' WHERE question_items.id = '0b92b3f9-9bdb-4252-9174-f418ae395acb' AND question_items.review_status = 'PENDING';
DELETE FROM question_position_links WHERE question_position_links.id = 'fb053eab-58b0-4b2f-9bb1-748c2b8cf284' AND question_position_links.question_id IN (SELECT question_items.id 
FROM question_items 
WHERE question_items.review_status = 'PENDING');
UPDATE question_company_links SET association_type='PUBLIC_REPORT', updated_at='2026-11-19 12:49:04.824346' WHERE question_company_links.id = '28503ba9-8f75-410f-8c15-1247bb0523bf' AND question_company_links.question_id IN (SELECT question_items.id 
FROM question_items 
WHERE question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='[]', position_codes_json='[]', updated_at='2026-11-19 12:49:04.813012+00:00' WHERE question_items.id = '058fb991-8c45-4d2b-8f44-10dcd4524622' AND question_items.review_status = 'PENDING';
DELETE FROM question_position_links WHERE question_position_links.id = 'c386bdb6-a4b6-4c5f-bc78-37035776164d' AND question_position_links.question_id IN (SELECT question_items.id 
FROM question_items 
WHERE question_items.review_status = 'PENDING');
DELETE FROM question_position_links WHERE question_position_links.id = '753111d1-ab33-4ecf-ae84-86f7c9ee5b9c' AND question_position_links.question_id IN (SELECT question_items.id 
FROM question_items 
WHERE question_items.review_status = 'PENDING');
DELETE FROM question_position_links WHERE question_position_links.id = '9611e45f-ab21-49d6-a085-1e00a92e2cfe' AND question_position_links.question_id IN (SELECT question_items.id 
FROM question_items 
WHERE question_items.review_status = 'PENDING');
DELETE FROM question_position_links WHERE question_position_links.id = 'a04f0aa7-826d-4e3c-9a76-3ee550e83b94' AND question_position_links.question_id IN (SELECT question_items.id 
FROM question_items 
WHERE question_items.review_status = 'PENDING');
DELETE FROM question_position_links WHERE question_position_links.id = '7d93da49-cbe8-42e1-9857-22f3ee5c3d4e' AND question_position_links.question_id IN (SELECT question_items.id 
FROM question_items 
WHERE question_items.review_status = 'PENDING');
UPDATE question_items SET status='ACTIVE', updated_at='2026-11-19 12:49:04.783033+00:00' WHERE question_items.id = 'fad7bc7d-2633-4b7a-bb68-6e98d5a4372d' AND question_items.review_status = 'PENDING';
UPDATE question_items SET status='ACTIVE', updated_at='2026-11-19 12:49:04.778249+00:00' WHERE question_items.id = 'e9dba85c-627a-4ca1-8e8f-95de10649591' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='[]', position_codes_json='[]', updated_at='2026-11-19 12:49:04.773633+00:00' WHERE question_items.id = 'e3bd0b71-2781-4124-b067-4312bcc7952c' AND question_items.review_status = 'PENDING';
DELETE FROM question_position_links WHERE question_position_links.id = '4e4b991f-9d67-4e14-a36e-5ad31b61c740' AND question_position_links.question_id IN (SELECT question_items.id 
FROM question_items 
WHERE question_items.review_status = 'PENDING');
UPDATE question_company_links SET association_type='PUBLIC_REPORT', updated_at='2026-11-19 12:49:04.765771' WHERE question_company_links.id = 'ef050c03-0c9d-4fe8-985b-4f5960a7c731' AND question_company_links.question_id IN (SELECT question_items.id 
FROM question_items 
WHERE question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='[]', position_codes_json='[]', updated_at='2026-11-19 12:49:04.754584+00:00' WHERE question_items.id = 'd7e87a1a-9dad-4946-9ce1-e55758dd75e8' AND question_items.review_status = 'PENDING';
DELETE FROM question_position_links WHERE question_position_links.id = '78a52028-506f-480c-b6f5-a484afd1373f' AND question_position_links.question_id IN (SELECT question_items.id 
FROM question_items 
WHERE question_items.review_status = 'PENDING');
DELETE FROM question_position_links WHERE question_position_links.id = 'c1b1b38a-65a3-4570-b23f-75206ea0d044' AND question_position_links.question_id IN (SELECT question_items.id 
FROM question_items 
WHERE question_items.review_status = 'PENDING');
DELETE FROM question_position_links WHERE question_position_links.id = '3e8f67af-62f2-490f-89e2-a98eba389ed5' AND question_position_links.question_id IN (SELECT question_items.id 
FROM question_items 
WHERE question_items.review_status = 'PENDING');
DELETE FROM question_position_links WHERE question_position_links.id = 'df6244f2-1651-4f2c-aca6-749c8b07af4f' AND question_position_links.question_id IN (SELECT question_items.id 
FROM question_items 
WHERE question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='[]', position_codes_json='[]', updated_at='2026-11-19 12:49:04.730192+00:00' WHERE question_items.id = 'c5906ea7-c43c-410b-a806-5029a2b0cb66' AND question_items.review_status = 'PENDING';
DELETE FROM question_position_links WHERE question_position_links.id = '838456fe-4d44-4851-a00d-4f770f72ae97' AND question_position_links.question_id IN (SELECT question_items.id 
FROM question_items 
WHERE question_items.review_status = 'PENDING');
UPDATE question_company_links SET association_type='PUBLIC_REPORT', updated_at='2026-11-19 12:49:04.723993' WHERE question_company_links.id = 'caf338a4-77e7-4669-acfd-17cf16f04227' AND question_company_links.question_id IN (SELECT question_items.id 
FROM question_items 
WHERE question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='[]', position_codes_json='[]', updated_at='2026-11-19 12:49:04.713492+00:00' WHERE question_items.id = 'c13b5106-63fc-488d-9690-6f2c784e885b' AND question_items.review_status = 'PENDING';
DELETE FROM question_position_links WHERE question_position_links.id = '0253a9b0-fe7b-4751-9da3-9b054c71d8c4' AND question_position_links.question_id IN (SELECT question_items.id 
FROM question_items 
WHERE question_items.review_status = 'PENDING');
DELETE FROM question_position_links WHERE question_position_links.id = '33db1445-8e5f-43a7-b632-7a9210fc8a78' AND question_position_links.question_id IN (SELECT question_items.id 
FROM question_items 
WHERE question_items.review_status = 'PENDING');
DELETE FROM question_position_links WHERE question_position_links.id = 'c63b7692-eb1d-4d4f-b22d-2d02a0797528' AND question_position_links.question_id IN (SELECT question_items.id 
FROM question_items 
WHERE question_items.review_status = 'PENDING');
DELETE FROM question_position_links WHERE question_position_links.id = '55f04b3f-0cf4-4fba-98ab-0c74adae1ac8' AND question_position_links.question_id IN (SELECT question_items.id 
FROM question_items 
WHERE question_items.review_status = 'PENDING');
DELETE FROM question_position_links WHERE question_position_links.id = '76ce4170-aec2-4b8c-86a6-4876d550098d' AND question_position_links.question_id IN (SELECT question_items.id 
FROM question_items 
WHERE question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='[]', position_codes_json='[]', updated_at='2026-11-19 12:49:04.684581+00:00' WHERE question_items.id = 'bf758df4-b7cf-4d91-856f-42b75efdca07' AND question_items.review_status = 'PENDING';
DELETE FROM question_position_links WHERE question_position_links.id = '0dfe0337-0cd2-4405-bd04-b1f80ad0a989' AND question_position_links.question_id IN (SELECT question_items.id 
FROM question_items 
WHERE question_items.review_status = 'PENDING');
DELETE FROM question_position_links WHERE question_position_links.id = '689bc7cc-8238-436d-992a-8fbd974bbd0d' AND question_position_links.question_id IN (SELECT question_items.id 
FROM question_items 
WHERE question_items.review_status = 'PENDING');
DELETE FROM question_position_links WHERE question_position_links.id = '89697223-0faf-4ed3-8485-fb131e9f1e29' AND question_position_links.question_id IN (SELECT question_items.id 
FROM question_items 
WHERE question_items.review_status = 'PENDING');
DELETE FROM question_position_links WHERE question_position_links.id = '014b52ad-3f5e-456f-a882-0c39e49f5b58' AND question_position_links.question_id IN (SELECT question_items.id 
FROM question_items 
WHERE question_items.review_status = 'PENDING');
DELETE FROM question_position_links WHERE question_position_links.id = '3eeb089e-36b3-4ffc-b65b-912a79463839' AND question_position_links.question_id IN (SELECT question_items.id 
FROM question_items 
WHERE question_items.review_status = 'PENDING');
UPDATE question_items SET status='ACTIVE', updated_at='2026-11-19 12:49:04.654989+00:00' WHERE question_items.id = 'b3aa28ee-466c-4c9f-91d8-09aea0d84039' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='[]', position_codes_json='[]', updated_at='2026-11-19 12:49:04.650207+00:00' WHERE question_items.id = 'b1188b49-3735-4d1f-be8c-27c2b419b231' AND question_items.review_status = 'PENDING';
DELETE FROM question_position_links WHERE question_position_links.id = '492b4d35-e060-498e-91f3-b08d7e2e1fb4' AND question_position_links.question_id IN (SELECT question_items.id 
FROM question_items 
WHERE question_items.review_status = 'PENDING');
DELETE FROM question_position_links WHERE question_position_links.id = 'bc3a1d6d-a90c-4afc-abfb-59869b8700f2' AND question_position_links.question_id IN (SELECT question_items.id 
FROM question_items 
WHERE question_items.review_status = 'PENDING');
DELETE FROM question_position_links WHERE question_position_links.id = 'd80b08b5-37ec-418e-a76c-f471c8f7610e' AND question_position_links.question_id IN (SELECT question_items.id 
FROM question_items 
WHERE question_items.review_status = 'PENDING');
DELETE FROM question_position_links WHERE question_position_links.id = '94693dc7-bffe-4f35-aa63-1d12d89bffd8' AND question_position_links.question_id IN (SELECT question_items.id 
FROM question_items 
WHERE question_items.review_status = 'PENDING');
DELETE FROM question_position_links WHERE question_position_links.id = 'a3468932-daa3-47ec-93a8-6d53edb18298' AND question_position_links.question_id IN (SELECT question_items.id 
FROM question_items 
WHERE question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='[]', position_codes_json='[]', updated_at='2026-11-19 12:49:04.615451+00:00' WHERE question_items.id = '9bcf58ee-79a8-426a-b883-4e70837478ca' AND question_items.review_status = 'PENDING';
DELETE FROM question_position_links WHERE question_position_links.id = 'dd2408bf-8275-4291-be72-eb891824aff8' AND question_position_links.question_id IN (SELECT question_items.id 
FROM question_items 
WHERE question_items.review_status = 'PENDING');
DELETE FROM question_position_links WHERE question_position_links.id = '2296b349-81f2-4d1e-9d0a-d0c808617248' AND question_position_links.question_id IN (SELECT question_items.id 
FROM question_items 
WHERE question_items.review_status = 'PENDING');
DELETE FROM question_position_links WHERE question_position_links.id = '19c9785f-336f-45b9-a404-5b19efcab310' AND question_position_links.question_id IN (SELECT question_items.id 
FROM question_items 
WHERE question_items.review_status = 'PENDING');
DELETE FROM question_position_links WHERE question_position_links.id = '4207fe03-a08e-42bd-8cf2-49291e50efb3' AND question_position_links.question_id IN (SELECT question_items.id 
FROM question_items 
WHERE question_items.review_status = 'PENDING');
DELETE FROM question_position_links WHERE question_position_links.id = 'b82b7756-ee03-448d-a55f-21a9d3aeaefb' AND question_position_links.question_id IN (SELECT question_items.id 
FROM question_items 
WHERE question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='[]', position_codes_json='[]', updated_at='2026-11-19 12:49:04.584894+00:00' WHERE question_items.id = '98291984-1cbf-4a13-9696-08950ca0fd1c' AND question_items.review_status = 'PENDING';
DELETE FROM question_position_links WHERE question_position_links.id = '40e68c31-5b5e-4916-99a7-11f7adc08859' AND question_position_links.question_id IN (SELECT question_items.id 
FROM question_items 
WHERE question_items.review_status = 'PENDING');
UPDATE question_company_links SET association_type='PUBLIC_REPORT', updated_at='2026-11-19 12:49:04.576772' WHERE question_company_links.id = 'a6e539e8-225d-4442-a120-00385f06968a' AND question_company_links.question_id IN (SELECT question_items.id 
FROM question_items 
WHERE question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='[]', position_codes_json='[]', updated_at='2026-11-19 12:49:04.565665+00:00' WHERE question_items.id = '95b144db-d9bc-41f7-87f6-78d9dd887910' AND question_items.review_status = 'PENDING';
DELETE FROM question_position_links WHERE question_position_links.id = 'f83b4574-1042-409b-b54e-087ded0780b9' AND question_position_links.question_id IN (SELECT question_items.id 
FROM question_items 
WHERE question_items.review_status = 'PENDING');
DELETE FROM question_position_links WHERE question_position_links.id = '445d0888-9be4-473e-afb9-8619c2c41f4d' AND question_position_links.question_id IN (SELECT question_items.id 
FROM question_items 
WHERE question_items.review_status = 'PENDING');
DELETE FROM question_position_links WHERE question_position_links.id = '62041af2-f356-494a-9fc6-3cd3d1e6ea89' AND question_position_links.question_id IN (SELECT question_items.id 
FROM question_items 
WHERE question_items.review_status = 'PENDING');
DELETE FROM question_position_links WHERE question_position_links.id = 'cc29a582-a886-4ed3-b8ae-c5633febf0c2' AND question_position_links.question_id IN (SELECT question_items.id 
FROM question_items 
WHERE question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='[]', position_codes_json='[]', updated_at='2026-11-19 12:49:04.538434+00:00' WHERE question_items.id = '830a5900-e4d0-4341-a759-d416608468f8' AND question_items.review_status = 'PENDING';
DELETE FROM question_position_links WHERE question_position_links.id = '9eb166cf-1bfc-4ea1-b4ed-c28b76610ace' AND question_position_links.question_id IN (SELECT question_items.id 
FROM question_items 
WHERE question_items.review_status = 'PENDING');
UPDATE question_company_links SET association_type='PUBLIC_REPORT', updated_at='2026-11-19 12:49:04.532075' WHERE question_company_links.id = 'c16de13e-9f4f-4ff2-9696-de7c0e7afdc6' AND question_company_links.question_id IN (SELECT question_items.id 
FROM question_items 
WHERE question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='[]', position_codes_json='[]', updated_at='2026-11-19 12:49:04.520595+00:00' WHERE question_items.id = '711c358b-06e5-40cd-8de9-9bf1613b0eac' AND question_items.review_status = 'PENDING';
DELETE FROM question_position_links WHERE question_position_links.id = '01f84a6d-756b-424b-b2f0-88c524f0a1f9' AND question_position_links.question_id IN (SELECT question_items.id 
FROM question_items 
WHERE question_items.review_status = 'PENDING');
UPDATE question_company_links SET association_type='PUBLIC_REPORT', updated_at='2026-11-19 12:49:04.512674' WHERE question_company_links.id = 'a3c2ddd2-37bf-4245-81ca-e3aca12ebd53' AND question_company_links.question_id IN (SELECT question_items.id 
FROM question_items 
WHERE question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='[]', position_codes_json='[]', updated_at='2026-11-19 12:49:04.501318+00:00' WHERE question_items.id = '5ac27566-2116-4d2f-9706-e4d9bb75958a' AND question_items.review_status = 'PENDING';
DELETE FROM question_position_links WHERE question_position_links.id = 'c7739107-5100-489e-8787-f72cef26a40d' AND question_position_links.question_id IN (SELECT question_items.id 
FROM question_items 
WHERE question_items.review_status = 'PENDING');
DELETE FROM question_position_links WHERE question_position_links.id = 'b5278417-52a2-4350-86ca-869b9c5a4fd9' AND question_position_links.question_id IN (SELECT question_items.id 
FROM question_items 
WHERE question_items.review_status = 'PENDING');
DELETE FROM question_position_links WHERE question_position_links.id = '716d1298-afd1-4b0d-9162-fd645babca1f' AND question_position_links.question_id IN (SELECT question_items.id 
FROM question_items 
WHERE question_items.review_status = 'PENDING');
DELETE FROM question_position_links WHERE question_position_links.id = '96e40b40-5c52-4d1d-8b2e-8788ca647715' AND question_position_links.question_id IN (SELECT question_items.id 
FROM question_items 
WHERE question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='[]', position_codes_json='[]', updated_at='2026-11-19 12:49:04.475093+00:00' WHERE question_items.id = '1a545d4c-79bd-438c-8271-d85672d0208e' AND question_items.review_status = 'PENDING';
DELETE FROM question_position_links WHERE question_position_links.id = '19ad82a4-184b-4680-8085-8c846b84edf9' AND question_position_links.question_id IN (SELECT question_items.id 
FROM question_items 
WHERE question_items.review_status = 'PENDING');
UPDATE question_company_links SET association_type='PUBLIC_REPORT', updated_at='2026-11-19 12:49:04.469067' WHERE question_company_links.id = '5cc57f52-da04-45de-ae1b-584c59840a8d' AND question_company_links.question_id IN (SELECT question_items.id 
FROM question_items 
WHERE question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='[]', position_codes_json='[]', updated_at='2026-11-19 12:49:04.451301+00:00' WHERE question_items.id = '1636eb86-f30d-48d6-a8a3-75a649f96b18' AND question_items.review_status = 'PENDING';
DELETE FROM question_position_links WHERE question_position_links.id = '873e995c-2ec4-401f-8c1f-2d48bc71f54f' AND question_position_links.question_id IN (SELECT question_items.id 
FROM question_items 
WHERE question_items.review_status = 'PENDING');
DELETE FROM question_position_links WHERE question_position_links.id = '6e9f98fc-21b6-4679-89fa-d5400d0ca804' AND question_position_links.question_id IN (SELECT question_items.id 
FROM question_items 
WHERE question_items.review_status = 'PENDING');
DELETE FROM question_position_links WHERE question_position_links.id = '405ca7c3-b213-4149-98b2-e264a5ce29e3' AND question_position_links.question_id IN (SELECT question_items.id 
FROM question_items 
WHERE question_items.review_status = 'PENDING');
DELETE FROM question_position_links WHERE question_position_links.id = '936aa4a8-427f-44ce-b69e-f00cc505b9ee' AND question_position_links.question_id IN (SELECT question_items.id 
FROM question_items 
WHERE question_items.review_status = 'PENDING');
UPDATE question_items SET status='ACTIVE', updated_at='2026-11-19 12:49:04.424387+00:00' WHERE question_items.id = '06e83453-d8cc-4453-bea4-ab7d9f851ba5' AND question_items.review_status = 'PENDING';
UPDATE question_items SET job_families_json='[]', position_codes_json='[]', updated_at='2026-11-19 12:49:04.418009+00:00' WHERE question_items.id = '04dd16be-f726-4f10-8748-3eb835a23119' AND question_items.review_status = 'PENDING';
DELETE FROM question_position_links WHERE question_position_links.id = '5075e310-ff09-41d2-9c4e-1779a00e10ed' AND question_position_links.question_id IN (SELECT question_items.id 
FROM question_items 
WHERE question_items.review_status = 'PENDING');
DELETE FROM question_position_links WHERE question_position_links.id = 'a9ed08b9-4eff-4c08-8943-5da0b1cd21c6' AND question_position_links.question_id IN (SELECT question_items.id 
FROM question_items 
WHERE question_items.review_status = 'PENDING');
DELETE FROM question_position_links WHERE question_position_links.id = 'c778adc0-cbcf-45fd-9529-5fc67913a01c' AND question_position_links.question_id IN (SELECT question_items.id 
FROM question_items 
WHERE question_items.review_status = 'PENDING');
DELETE FROM question_position_links WHERE question_position_links.id = '7cc3c75c-476a-4c7b-9bd8-d1ce11df8854' AND question_position_links.question_id IN (SELECT question_items.id 
FROM question_items 
WHERE question_items.review_status = 'PENDING');
DELETE FROM question_position_links WHERE question_position_links.id = 'e173b821-d359-41c6-afb5-383d6d47e546' AND question_position_links.question_id IN (SELECT question_items.id 
FROM question_items 
WHERE question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='[]', position_codes_json='[]', updated_at='2026-11-19 12:49:04.384506+00:00' WHERE question_items.id = '01e81421-87ef-4830-a6ec-02d620ff935b' AND question_items.review_status = 'PENDING';
DELETE FROM question_position_links WHERE question_position_links.id = '6ed787b1-3a89-4a6c-8ca6-4131005ec403' AND question_position_links.question_id IN (SELECT question_items.id 
FROM question_items 
WHERE question_items.review_status = 'PENDING');
DELETE FROM question_position_links WHERE question_position_links.id = '04404357-3722-4820-9c1e-5a913a62f8b5' AND question_position_links.question_id IN (SELECT question_items.id 
FROM question_items 
WHERE question_items.review_status = 'PENDING');
DELETE FROM question_position_links WHERE question_position_links.id = '6ea1d441-a45f-4fec-8a3b-d2fdb8dce610' AND question_position_links.question_id IN (SELECT question_items.id 
FROM question_items 
WHERE question_items.review_status = 'PENDING');
DELETE FROM question_position_links WHERE question_position_links.id = '15e56efc-f6eb-47cc-a5c3-ff4842e27c70' AND question_position_links.question_id IN (SELECT question_items.id 
FROM question_items 
WHERE question_items.review_status = 'PENDING');
COMMIT;
