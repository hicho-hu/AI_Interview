-- 待审核新题岗位回填与误收修正；不修改已审核题目。无DDL。执行前保留备份。
SET NAMES utf8mb4;
START TRANSACTION;
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '15e56efc-f6eb-47cc-a5c3-ff4842e27c70' AS anon_1, '01e81421-87ef-4830-a6ec-02d620ff935b' AS anon_2, '0e88af15-4e59-5aaa-84ef-558cf4d72734' AS anon_3, '2026-11-19 12:49:04.364969' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '01e81421-87ef-4830-a6ec-02d620ff935b' AND question_items.review_status = 'PENDING');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '6ea1d441-a45f-4fec-8a3b-d2fdb8dce610' AS anon_1, '01e81421-87ef-4830-a6ec-02d620ff935b' AS anon_2, '7dec245e-91d0-5f74-8a12-db0379bda1d6' AS anon_3, '2026-11-19 12:49:04.354890' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '01e81421-87ef-4830-a6ec-02d620ff935b' AND question_items.review_status = 'PENDING');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '04404357-3722-4820-9c1e-5a913a62f8b5' AS anon_1, '01e81421-87ef-4830-a6ec-02d620ff935b' AS anon_2, '8dde78bf-424f-5074-9db7-cec505a44c4e' AS anon_3, '2026-11-19 12:49:04.362222' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '01e81421-87ef-4830-a6ec-02d620ff935b' AND question_items.review_status = 'PENDING');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '6ed787b1-3a89-4a6c-8ca6-4131005ec403' AS anon_1, '01e81421-87ef-4830-a6ec-02d620ff935b' AS anon_2, 'f3fa9bba-ecc7-507a-81d5-540919153af6' AS anon_3, '2026-11-19 12:49:04.360096' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '01e81421-87ef-4830-a6ec-02d620ff935b' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["BACKEND"]', position_codes_json='["BACKEND_GENERAL", "GO_BACKEND", "JAVA_BACKEND", "PYTHON_BACKEND"]', updated_at='2026-11-19 12:49:04.383670+00:00' WHERE question_items.id = '01e81421-87ef-4830-a6ec-02d620ff935b' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'e173b821-d359-41c6-afb5-383d6d47e546' AS anon_1, '04dd16be-f726-4f10-8748-3eb835a23119' AS anon_2, '0e88af15-4e59-5aaa-84ef-558cf4d72734' AS anon_3, '2026-11-19 12:49:04.399774' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '04dd16be-f726-4f10-8748-3eb835a23119' AND question_items.review_status = 'PENDING');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '7cc3c75c-476a-4c7b-9bd8-d1ce11df8854' AS anon_1, '04dd16be-f726-4f10-8748-3eb835a23119' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-19 12:49:04.392155' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '04dd16be-f726-4f10-8748-3eb835a23119' AND question_items.review_status = 'PENDING');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'c778adc0-cbcf-45fd-9529-5fc67913a01c' AS anon_1, '04dd16be-f726-4f10-8748-3eb835a23119' AS anon_2, '7dec245e-91d0-5f74-8a12-db0379bda1d6' AS anon_3, '2026-11-19 12:49:04.389174' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '04dd16be-f726-4f10-8748-3eb835a23119' AND question_items.review_status = 'PENDING');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'a9ed08b9-4eff-4c08-8943-5da0b1cd21c6' AS anon_1, '04dd16be-f726-4f10-8748-3eb835a23119' AS anon_2, '8dde78bf-424f-5074-9db7-cec505a44c4e' AS anon_3, '2026-11-19 12:49:04.397210' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '04dd16be-f726-4f10-8748-3eb835a23119' AND question_items.review_status = 'PENDING');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '5075e310-ff09-41d2-9c4e-1779a00e10ed' AS anon_1, '04dd16be-f726-4f10-8748-3eb835a23119' AS anon_2, 'f3fa9bba-ecc7-507a-81d5-540919153af6' AS anon_3, '2026-11-19 12:49:04.394702' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '04dd16be-f726-4f10-8748-3eb835a23119' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["BACKEND", "FRONTEND"]', position_codes_json='["BACKEND_GENERAL", "FRONTEND", "GO_BACKEND", "JAVA_BACKEND", "PYTHON_BACKEND"]', updated_at='2026-11-19 12:49:04.417180+00:00' WHERE question_items.id = '04dd16be-f726-4f10-8748-3eb835a23119' AND question_items.review_status = 'PENDING';
UPDATE question_items SET status='RESTRICTED', updated_at='2026-11-19 12:49:04.423734+00:00' WHERE question_items.id = '06e83453-d8cc-4453-bea4-ab7d9f851ba5' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '936aa4a8-427f-44ce-b69e-f00cc505b9ee' AS anon_1, '1636eb86-f30d-48d6-a8a3-75a649f96b18' AS anon_2, '0e88af15-4e59-5aaa-84ef-558cf4d72734' AS anon_3, '2026-11-19 12:49:04.436856' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '1636eb86-f30d-48d6-a8a3-75a649f96b18' AND question_items.review_status = 'PENDING');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '405ca7c3-b213-4149-98b2-e264a5ce29e3' AS anon_1, '1636eb86-f30d-48d6-a8a3-75a649f96b18' AS anon_2, '7dec245e-91d0-5f74-8a12-db0379bda1d6' AS anon_3, '2026-11-19 12:49:04.429039' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '1636eb86-f30d-48d6-a8a3-75a649f96b18' AND question_items.review_status = 'PENDING');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '6e9f98fc-21b6-4679-89fa-d5400d0ca804' AS anon_1, '1636eb86-f30d-48d6-a8a3-75a649f96b18' AS anon_2, '8dde78bf-424f-5074-9db7-cec505a44c4e' AS anon_3, '2026-11-19 12:49:04.433158' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '1636eb86-f30d-48d6-a8a3-75a649f96b18' AND question_items.review_status = 'PENDING');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '873e995c-2ec4-401f-8c1f-2d48bc71f54f' AS anon_1, '1636eb86-f30d-48d6-a8a3-75a649f96b18' AS anon_2, 'f3fa9bba-ecc7-507a-81d5-540919153af6' AS anon_3, '2026-11-19 12:49:04.430892' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '1636eb86-f30d-48d6-a8a3-75a649f96b18' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["BACKEND"]', position_codes_json='["BACKEND_GENERAL", "GO_BACKEND", "JAVA_BACKEND", "PYTHON_BACKEND"]', updated_at='2026-11-19 12:49:04.450418+00:00' WHERE question_items.id = '1636eb86-f30d-48d6-a8a3-75a649f96b18' AND question_items.review_status = 'PENDING';
UPDATE question_company_links SET association_type='UNVERIFIED', updated_at='2026-11-19 12:49:04.468142' WHERE question_company_links.id = '5cc57f52-da04-45de-ae1b-584c59840a8d' AND question_company_links.question_id IN (SELECT question_items.id 
FROM question_items 
WHERE question_items.review_status = 'PENDING');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '19ad82a4-184b-4680-8085-8c846b84edf9' AS anon_1, '1a545d4c-79bd-438c-8271-d85672d0208e' AS anon_2, '8dde78bf-424f-5074-9db7-cec505a44c4e' AS anon_3, '2026-11-19 12:49:04.456973' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '1a545d4c-79bd-438c-8271-d85672d0208e' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["BACKEND"]', position_codes_json='["JAVA_BACKEND"]', updated_at='2026-11-19 12:49:04.474347+00:00' WHERE question_items.id = '1a545d4c-79bd-438c-8271-d85672d0208e' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '96e40b40-5c52-4d1d-8b2e-8788ca647715' AS anon_1, '5ac27566-2116-4d2f-9706-e4d9bb75958a' AS anon_2, '0e88af15-4e59-5aaa-84ef-558cf4d72734' AS anon_3, '2026-11-19 12:49:04.486031' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '5ac27566-2116-4d2f-9706-e4d9bb75958a' AND question_items.review_status = 'PENDING');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '716d1298-afd1-4b0d-9162-fd645babca1f' AS anon_1, '5ac27566-2116-4d2f-9706-e4d9bb75958a' AS anon_2, '7dec245e-91d0-5f74-8a12-db0379bda1d6' AS anon_3, '2026-11-19 12:49:04.479301' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '5ac27566-2116-4d2f-9706-e4d9bb75958a' AND question_items.review_status = 'PENDING');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'b5278417-52a2-4350-86ca-869b9c5a4fd9' AS anon_1, '5ac27566-2116-4d2f-9706-e4d9bb75958a' AS anon_2, '8dde78bf-424f-5074-9db7-cec505a44c4e' AS anon_3, '2026-11-19 12:49:04.483910' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '5ac27566-2116-4d2f-9706-e4d9bb75958a' AND question_items.review_status = 'PENDING');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'c7739107-5100-489e-8787-f72cef26a40d' AS anon_1, '5ac27566-2116-4d2f-9706-e4d9bb75958a' AS anon_2, 'f3fa9bba-ecc7-507a-81d5-540919153af6' AS anon_3, '2026-11-19 12:49:04.481063' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '5ac27566-2116-4d2f-9706-e4d9bb75958a' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["BACKEND"]', position_codes_json='["BACKEND_GENERAL", "GO_BACKEND", "JAVA_BACKEND", "PYTHON_BACKEND"]', updated_at='2026-11-19 12:49:04.500583+00:00' WHERE question_items.id = '5ac27566-2116-4d2f-9706-e4d9bb75958a' AND question_items.review_status = 'PENDING';
UPDATE question_company_links SET association_type='UNVERIFIED', updated_at='2026-11-19 12:49:04.511730' WHERE question_company_links.id = 'a3c2ddd2-37bf-4245-81ca-e3aca12ebd53' AND question_company_links.question_id IN (SELECT question_items.id 
FROM question_items 
WHERE question_items.review_status = 'PENDING');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '01f84a6d-756b-424b-b2f0-88c524f0a1f9' AS anon_1, '711c358b-06e5-40cd-8de9-9bf1613b0eac' AS anon_2, '8dde78bf-424f-5074-9db7-cec505a44c4e' AS anon_3, '2026-11-19 12:49:04.504667' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '711c358b-06e5-40cd-8de9-9bf1613b0eac' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["BACKEND"]', position_codes_json='["JAVA_BACKEND"]', updated_at='2026-11-19 12:49:04.519896+00:00' WHERE question_items.id = '711c358b-06e5-40cd-8de9-9bf1613b0eac' AND question_items.review_status = 'PENDING';
UPDATE question_company_links SET association_type='UNVERIFIED', updated_at='2026-11-19 12:49:04.530982' WHERE question_company_links.id = 'c16de13e-9f4f-4ff2-9696-de7c0e7afdc6' AND question_company_links.question_id IN (SELECT question_items.id 
FROM question_items 
WHERE question_items.review_status = 'PENDING');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '9eb166cf-1bfc-4ea1-b4ed-c28b76610ace' AS anon_1, '830a5900-e4d0-4341-a759-d416608468f8' AS anon_2, '8dde78bf-424f-5074-9db7-cec505a44c4e' AS anon_3, '2026-11-19 12:49:04.524124' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '830a5900-e4d0-4341-a759-d416608468f8' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["BACKEND"]', position_codes_json='["JAVA_BACKEND"]', updated_at='2026-11-19 12:49:04.537681+00:00' WHERE question_items.id = '830a5900-e4d0-4341-a759-d416608468f8' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'cc29a582-a886-4ed3-b8ae-c5633febf0c2' AS anon_1, '95b144db-d9bc-41f7-87f6-78d9dd887910' AS anon_2, '0e88af15-4e59-5aaa-84ef-558cf4d72734' AS anon_3, '2026-11-19 12:49:04.549697' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '95b144db-d9bc-41f7-87f6-78d9dd887910' AND question_items.review_status = 'PENDING');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '62041af2-f356-494a-9fc6-3cd3d1e6ea89' AS anon_1, '95b144db-d9bc-41f7-87f6-78d9dd887910' AS anon_2, '7dec245e-91d0-5f74-8a12-db0379bda1d6' AS anon_3, '2026-11-19 12:49:04.542667' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '95b144db-d9bc-41f7-87f6-78d9dd887910' AND question_items.review_status = 'PENDING');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '445d0888-9be4-473e-afb9-8619c2c41f4d' AS anon_1, '95b144db-d9bc-41f7-87f6-78d9dd887910' AS anon_2, '8dde78bf-424f-5074-9db7-cec505a44c4e' AS anon_3, '2026-11-19 12:49:04.547289' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '95b144db-d9bc-41f7-87f6-78d9dd887910' AND question_items.review_status = 'PENDING');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'f83b4574-1042-409b-b54e-087ded0780b9' AS anon_1, '95b144db-d9bc-41f7-87f6-78d9dd887910' AS anon_2, 'f3fa9bba-ecc7-507a-81d5-540919153af6' AS anon_3, '2026-11-19 12:49:04.544474' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '95b144db-d9bc-41f7-87f6-78d9dd887910' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["BACKEND"]', position_codes_json='["BACKEND_GENERAL", "GO_BACKEND", "JAVA_BACKEND", "PYTHON_BACKEND"]', updated_at='2026-11-19 12:49:04.564819+00:00' WHERE question_items.id = '95b144db-d9bc-41f7-87f6-78d9dd887910' AND question_items.review_status = 'PENDING';
UPDATE question_company_links SET association_type='UNVERIFIED', updated_at='2026-11-19 12:49:04.575821' WHERE question_company_links.id = 'a6e539e8-225d-4442-a120-00385f06968a' AND question_company_links.question_id IN (SELECT question_items.id 
FROM question_items 
WHERE question_items.review_status = 'PENDING');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '40e68c31-5b5e-4916-99a7-11f7adc08859' AS anon_1, '98291984-1cbf-4a13-9696-08950ca0fd1c' AS anon_2, '8dde78bf-424f-5074-9db7-cec505a44c4e' AS anon_3, '2026-11-19 12:49:04.569591' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '98291984-1cbf-4a13-9696-08950ca0fd1c' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["BACKEND"]', position_codes_json='["JAVA_BACKEND"]', updated_at='2026-11-19 12:49:04.583746+00:00' WHERE question_items.id = '98291984-1cbf-4a13-9696-08950ca0fd1c' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'b82b7756-ee03-448d-a55f-21a9d3aeaefb' AS anon_1, '9bcf58ee-79a8-426a-b883-4e70837478ca' AS anon_2, '0e88af15-4e59-5aaa-84ef-558cf4d72734' AS anon_3, '2026-11-19 12:49:04.597195' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '9bcf58ee-79a8-426a-b883-4e70837478ca' AND question_items.review_status = 'PENDING');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '4207fe03-a08e-42bd-8cf2-49291e50efb3' AS anon_1, '9bcf58ee-79a8-426a-b883-4e70837478ca' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-19 12:49:04.590882' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '9bcf58ee-79a8-426a-b883-4e70837478ca' AND question_items.review_status = 'PENDING');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '19c9785f-336f-45b9-a404-5b19efcab310' AS anon_1, '9bcf58ee-79a8-426a-b883-4e70837478ca' AS anon_2, '7dec245e-91d0-5f74-8a12-db0379bda1d6' AS anon_3, '2026-11-19 12:49:04.588814' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '9bcf58ee-79a8-426a-b883-4e70837478ca' AND question_items.review_status = 'PENDING');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '2296b349-81f2-4d1e-9d0a-d0c808617248' AS anon_1, '9bcf58ee-79a8-426a-b883-4e70837478ca' AS anon_2, '8dde78bf-424f-5074-9db7-cec505a44c4e' AS anon_3, '2026-11-19 12:49:04.595134' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '9bcf58ee-79a8-426a-b883-4e70837478ca' AND question_items.review_status = 'PENDING');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'dd2408bf-8275-4291-be72-eb891824aff8' AS anon_1, '9bcf58ee-79a8-426a-b883-4e70837478ca' AS anon_2, 'f3fa9bba-ecc7-507a-81d5-540919153af6' AS anon_3, '2026-11-19 12:49:04.593226' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '9bcf58ee-79a8-426a-b883-4e70837478ca' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["BACKEND", "FRONTEND"]', position_codes_json='["BACKEND_GENERAL", "FRONTEND", "GO_BACKEND", "JAVA_BACKEND", "PYTHON_BACKEND"]', updated_at='2026-11-19 12:49:04.614465+00:00' WHERE question_items.id = '9bcf58ee-79a8-426a-b883-4e70837478ca' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'a3468932-daa3-47ec-93a8-6d53edb18298' AS anon_1, 'b1188b49-3735-4d1f-be8c-27c2b419b231' AS anon_2, '0e88af15-4e59-5aaa-84ef-558cf4d72734' AS anon_3, '2026-11-19 12:49:04.628142' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'b1188b49-3735-4d1f-be8c-27c2b419b231' AND question_items.review_status = 'PENDING');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '94693dc7-bffe-4f35-aa63-1d12d89bffd8' AS anon_1, 'b1188b49-3735-4d1f-be8c-27c2b419b231' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-19 12:49:04.622734' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'b1188b49-3735-4d1f-be8c-27c2b419b231' AND question_items.review_status = 'PENDING');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'd80b08b5-37ec-418e-a76c-f471c8f7610e' AS anon_1, 'b1188b49-3735-4d1f-be8c-27c2b419b231' AS anon_2, '7dec245e-91d0-5f74-8a12-db0379bda1d6' AS anon_3, '2026-11-19 12:49:04.620739' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'b1188b49-3735-4d1f-be8c-27c2b419b231' AND question_items.review_status = 'PENDING');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'bc3a1d6d-a90c-4afc-abfb-59869b8700f2' AS anon_1, 'b1188b49-3735-4d1f-be8c-27c2b419b231' AS anon_2, '8dde78bf-424f-5074-9db7-cec505a44c4e' AS anon_3, '2026-11-19 12:49:04.626274' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'b1188b49-3735-4d1f-be8c-27c2b419b231' AND question_items.review_status = 'PENDING');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '492b4d35-e060-498e-91f3-b08d7e2e1fb4' AS anon_1, 'b1188b49-3735-4d1f-be8c-27c2b419b231' AS anon_2, 'f3fa9bba-ecc7-507a-81d5-540919153af6' AS anon_3, '2026-11-19 12:49:04.624483' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'b1188b49-3735-4d1f-be8c-27c2b419b231' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["BACKEND", "FRONTEND"]', position_codes_json='["BACKEND_GENERAL", "FRONTEND", "GO_BACKEND", "JAVA_BACKEND", "PYTHON_BACKEND"]', updated_at='2026-11-19 12:49:04.649182+00:00' WHERE question_items.id = 'b1188b49-3735-4d1f-be8c-27c2b419b231' AND question_items.review_status = 'PENDING';
UPDATE question_items SET status='RESTRICTED', updated_at='2026-11-19 12:49:04.653972+00:00' WHERE question_items.id = 'b3aa28ee-466c-4c9f-91d8-09aea0d84039' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '3eeb089e-36b3-4ffc-b65b-912a79463839' AS anon_1, 'bf758df4-b7cf-4d91-856f-42b75efdca07' AS anon_2, '0e88af15-4e59-5aaa-84ef-558cf4d72734' AS anon_3, '2026-11-19 12:49:04.667388' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'bf758df4-b7cf-4d91-856f-42b75efdca07' AND question_items.review_status = 'PENDING');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '014b52ad-3f5e-456f-a882-0c39e49f5b58' AS anon_1, 'bf758df4-b7cf-4d91-856f-42b75efdca07' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-19 12:49:04.660939' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'bf758df4-b7cf-4d91-856f-42b75efdca07' AND question_items.review_status = 'PENDING');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '89697223-0faf-4ed3-8485-fb131e9f1e29' AS anon_1, 'bf758df4-b7cf-4d91-856f-42b75efdca07' AS anon_2, '7dec245e-91d0-5f74-8a12-db0379bda1d6' AS anon_3, '2026-11-19 12:49:04.658916' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'bf758df4-b7cf-4d91-856f-42b75efdca07' AND question_items.review_status = 'PENDING');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '689bc7cc-8238-436d-992a-8fbd974bbd0d' AS anon_1, 'bf758df4-b7cf-4d91-856f-42b75efdca07' AS anon_2, '8dde78bf-424f-5074-9db7-cec505a44c4e' AS anon_3, '2026-11-19 12:49:04.665446' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'bf758df4-b7cf-4d91-856f-42b75efdca07' AND question_items.review_status = 'PENDING');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '0dfe0337-0cd2-4405-bd04-b1f80ad0a989' AS anon_1, 'bf758df4-b7cf-4d91-856f-42b75efdca07' AS anon_2, 'f3fa9bba-ecc7-507a-81d5-540919153af6' AS anon_3, '2026-11-19 12:49:04.663121' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'bf758df4-b7cf-4d91-856f-42b75efdca07' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["BACKEND", "FRONTEND"]', position_codes_json='["BACKEND_GENERAL", "FRONTEND", "GO_BACKEND", "JAVA_BACKEND", "PYTHON_BACKEND"]', updated_at='2026-11-19 12:49:04.683768+00:00' WHERE question_items.id = 'bf758df4-b7cf-4d91-856f-42b75efdca07' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '76ce4170-aec2-4b8c-86a6-4876d550098d' AS anon_1, 'c13b5106-63fc-488d-9690-6f2c784e885b' AS anon_2, '0e88af15-4e59-5aaa-84ef-558cf4d72734' AS anon_3, '2026-11-19 12:49:04.696451' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'c13b5106-63fc-488d-9690-6f2c784e885b' AND question_items.review_status = 'PENDING');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '55f04b3f-0cf4-4fba-98ab-0c74adae1ac8' AS anon_1, 'c13b5106-63fc-488d-9690-6f2c784e885b' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-19 12:49:04.690847' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'c13b5106-63fc-488d-9690-6f2c784e885b' AND question_items.review_status = 'PENDING');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'c63b7692-eb1d-4d4f-b22d-2d02a0797528' AS anon_1, 'c13b5106-63fc-488d-9690-6f2c784e885b' AS anon_2, '7dec245e-91d0-5f74-8a12-db0379bda1d6' AS anon_3, '2026-11-19 12:49:04.688681' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'c13b5106-63fc-488d-9690-6f2c784e885b' AND question_items.review_status = 'PENDING');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '33db1445-8e5f-43a7-b632-7a9210fc8a78' AS anon_1, 'c13b5106-63fc-488d-9690-6f2c784e885b' AS anon_2, '8dde78bf-424f-5074-9db7-cec505a44c4e' AS anon_3, '2026-11-19 12:49:04.694793' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'c13b5106-63fc-488d-9690-6f2c784e885b' AND question_items.review_status = 'PENDING');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '0253a9b0-fe7b-4751-9da3-9b054c71d8c4' AS anon_1, 'c13b5106-63fc-488d-9690-6f2c784e885b' AS anon_2, 'f3fa9bba-ecc7-507a-81d5-540919153af6' AS anon_3, '2026-11-19 12:49:04.693044' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'c13b5106-63fc-488d-9690-6f2c784e885b' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["BACKEND", "FRONTEND"]', position_codes_json='["BACKEND_GENERAL", "FRONTEND", "GO_BACKEND", "JAVA_BACKEND", "PYTHON_BACKEND"]', updated_at='2026-11-19 12:49:04.712513+00:00' WHERE question_items.id = 'c13b5106-63fc-488d-9690-6f2c784e885b' AND question_items.review_status = 'PENDING';
UPDATE question_company_links SET association_type='UNVERIFIED', updated_at='2026-11-19 12:49:04.722829' WHERE question_company_links.id = 'caf338a4-77e7-4669-acfd-17cf16f04227' AND question_company_links.question_id IN (SELECT question_items.id 
FROM question_items 
WHERE question_items.review_status = 'PENDING');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '838456fe-4d44-4851-a00d-4f770f72ae97' AS anon_1, 'c5906ea7-c43c-410b-a806-5029a2b0cb66' AS anon_2, '8dde78bf-424f-5074-9db7-cec505a44c4e' AS anon_3, '2026-11-19 12:49:04.717265' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'c5906ea7-c43c-410b-a806-5029a2b0cb66' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["BACKEND"]', position_codes_json='["JAVA_BACKEND"]', updated_at='2026-11-19 12:49:04.729474+00:00' WHERE question_items.id = 'c5906ea7-c43c-410b-a806-5029a2b0cb66' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'df6244f2-1651-4f2c-aca6-749c8b07af4f' AS anon_1, 'd7e87a1a-9dad-4946-9ce1-e55758dd75e8' AS anon_2, '0e88af15-4e59-5aaa-84ef-558cf4d72734' AS anon_3, '2026-11-19 12:49:04.740196' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'd7e87a1a-9dad-4946-9ce1-e55758dd75e8' AND question_items.review_status = 'PENDING');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '3e8f67af-62f2-490f-89e2-a98eba389ed5' AS anon_1, 'd7e87a1a-9dad-4946-9ce1-e55758dd75e8' AS anon_2, '7dec245e-91d0-5f74-8a12-db0379bda1d6' AS anon_3, '2026-11-19 12:49:04.734247' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'd7e87a1a-9dad-4946-9ce1-e55758dd75e8' AND question_items.review_status = 'PENDING');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'c1b1b38a-65a3-4570-b23f-75206ea0d044' AS anon_1, 'd7e87a1a-9dad-4946-9ce1-e55758dd75e8' AS anon_2, '8dde78bf-424f-5074-9db7-cec505a44c4e' AS anon_3, '2026-11-19 12:49:04.738286' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'd7e87a1a-9dad-4946-9ce1-e55758dd75e8' AND question_items.review_status = 'PENDING');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '78a52028-506f-480c-b6f5-a484afd1373f' AS anon_1, 'd7e87a1a-9dad-4946-9ce1-e55758dd75e8' AS anon_2, 'f3fa9bba-ecc7-507a-81d5-540919153af6' AS anon_3, '2026-11-19 12:49:04.736294' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'd7e87a1a-9dad-4946-9ce1-e55758dd75e8' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["BACKEND"]', position_codes_json='["BACKEND_GENERAL", "GO_BACKEND", "JAVA_BACKEND", "PYTHON_BACKEND"]', updated_at='2026-11-19 12:49:04.753836+00:00' WHERE question_items.id = 'd7e87a1a-9dad-4946-9ce1-e55758dd75e8' AND question_items.review_status = 'PENDING';
UPDATE question_company_links SET association_type='UNVERIFIED', updated_at='2026-11-19 12:49:04.764898' WHERE question_company_links.id = 'ef050c03-0c9d-4fe8-985b-4f5960a7c731' AND question_company_links.question_id IN (SELECT question_items.id 
FROM question_items 
WHERE question_items.review_status = 'PENDING');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '4e4b991f-9d67-4e14-a36e-5ad31b61c740' AS anon_1, 'e3bd0b71-2781-4124-b067-4312bcc7952c' AS anon_2, '8dde78bf-424f-5074-9db7-cec505a44c4e' AS anon_3, '2026-11-19 12:49:04.759143' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'e3bd0b71-2781-4124-b067-4312bcc7952c' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["BACKEND"]', position_codes_json='["JAVA_BACKEND"]', updated_at='2026-11-19 12:49:04.772628+00:00' WHERE question_items.id = 'e3bd0b71-2781-4124-b067-4312bcc7952c' AND question_items.review_status = 'PENDING';
UPDATE question_items SET status='RESTRICTED', updated_at='2026-11-19 12:49:04.777606+00:00' WHERE question_items.id = 'e9dba85c-627a-4ca1-8e8f-95de10649591' AND question_items.review_status = 'PENDING';
UPDATE question_items SET status='RESTRICTED', updated_at='2026-11-19 12:49:04.781662+00:00' WHERE question_items.id = 'fad7bc7d-2633-4b7a-bb68-6e98d5a4372d' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '7d93da49-cbe8-42e1-9857-22f3ee5c3d4e' AS anon_1, '058fb991-8c45-4d2b-8f44-10dcd4524622' AS anon_2, '0e88af15-4e59-5aaa-84ef-558cf4d72734' AS anon_3, '2026-11-19 12:49:04.795909' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '058fb991-8c45-4d2b-8f44-10dcd4524622' AND question_items.review_status = 'PENDING');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'a04f0aa7-826d-4e3c-9a76-3ee550e83b94' AS anon_1, '058fb991-8c45-4d2b-8f44-10dcd4524622' AS anon_2, '25059865-8a41-58c6-a2a4-2cddee554bc4' AS anon_3, '2026-11-19 12:49:04.789370' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '058fb991-8c45-4d2b-8f44-10dcd4524622' AND question_items.review_status = 'PENDING');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '9611e45f-ab21-49d6-a085-1e00a92e2cfe' AS anon_1, '058fb991-8c45-4d2b-8f44-10dcd4524622' AS anon_2, '7dec245e-91d0-5f74-8a12-db0379bda1d6' AS anon_3, '2026-11-19 12:49:04.787294' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '058fb991-8c45-4d2b-8f44-10dcd4524622' AND question_items.review_status = 'PENDING');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '753111d1-ab33-4ecf-ae84-86f7c9ee5b9c' AS anon_1, '058fb991-8c45-4d2b-8f44-10dcd4524622' AS anon_2, '8dde78bf-424f-5074-9db7-cec505a44c4e' AS anon_3, '2026-11-19 12:49:04.793869' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '058fb991-8c45-4d2b-8f44-10dcd4524622' AND question_items.review_status = 'PENDING');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'c386bdb6-a4b6-4c5f-bc78-37035776164d' AS anon_1, '058fb991-8c45-4d2b-8f44-10dcd4524622' AS anon_2, 'f3fa9bba-ecc7-507a-81d5-540919153af6' AS anon_3, '2026-11-19 12:49:04.791673' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '058fb991-8c45-4d2b-8f44-10dcd4524622' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["BACKEND", "FRONTEND"]', position_codes_json='["BACKEND_GENERAL", "FRONTEND", "GO_BACKEND", "JAVA_BACKEND", "PYTHON_BACKEND"]', updated_at='2026-11-19 12:49:04.812252+00:00' WHERE question_items.id = '058fb991-8c45-4d2b-8f44-10dcd4524622' AND question_items.review_status = 'PENDING';
UPDATE question_company_links SET association_type='UNVERIFIED', updated_at='2026-11-19 12:49:04.823437' WHERE question_company_links.id = '28503ba9-8f75-410f-8c15-1247bb0523bf' AND question_company_links.question_id IN (SELECT question_items.id 
FROM question_items 
WHERE question_items.review_status = 'PENDING');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'fb053eab-58b0-4b2f-9bb1-748c2b8cf284' AS anon_1, '0b92b3f9-9bdb-4252-9174-f418ae395acb' AS anon_2, '8dde78bf-424f-5074-9db7-cec505a44c4e' AS anon_3, '2026-11-19 12:49:04.817358' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '0b92b3f9-9bdb-4252-9174-f418ae395acb' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["BACKEND"]', position_codes_json='["JAVA_BACKEND"]', updated_at='2026-11-19 12:49:04.830115+00:00' WHERE question_items.id = '0b92b3f9-9bdb-4252-9174-f418ae395acb' AND question_items.review_status = 'PENDING';
UPDATE question_company_links SET association_type='UNVERIFIED', updated_at='2026-11-19 12:49:04.847685' WHERE question_company_links.id = '94b6539d-94ad-447d-bbfa-245d88781612' AND question_company_links.question_id IN (SELECT question_items.id 
FROM question_items 
WHERE question_items.review_status = 'PENDING');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '1baaab4e-dbc3-4f3f-a395-012f5119221a' AS anon_1, '15d2211e-b788-47dd-824f-d828bc245410' AS anon_2, '8dde78bf-424f-5074-9db7-cec505a44c4e' AS anon_3, '2026-11-19 12:49:04.840661' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '15d2211e-b788-47dd-824f-d828bc245410' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["BACKEND"]', position_codes_json='["JAVA_BACKEND"]', updated_at='2026-11-19 12:49:04.853979+00:00' WHERE question_items.id = '15d2211e-b788-47dd-824f-d828bc245410' AND question_items.review_status = 'PENDING';
UPDATE question_company_links SET association_type='UNVERIFIED', updated_at='2026-11-19 12:49:04.865751' WHERE question_company_links.id = 'b84f456e-2a10-4a43-8f38-f70972fb4667' AND question_company_links.question_id IN (SELECT question_items.id 
FROM question_items 
WHERE question_items.review_status = 'PENDING');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '19968958-9972-4ce0-9635-4cbddeb5545b' AS anon_1, '18bda982-9e20-45a3-8111-b12e0fe1e2ca' AS anon_2, '8dde78bf-424f-5074-9db7-cec505a44c4e' AS anon_3, '2026-11-19 12:49:04.859814' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '18bda982-9e20-45a3-8111-b12e0fe1e2ca' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["BACKEND"]', position_codes_json='["JAVA_BACKEND"]', updated_at='2026-11-19 12:49:04.872318+00:00' WHERE question_items.id = '18bda982-9e20-45a3-8111-b12e0fe1e2ca' AND question_items.review_status = 'PENDING';
UPDATE question_items SET status='RESTRICTED', updated_at='2026-11-19 12:49:04.877239+00:00' WHERE question_items.id = '216f7dba-352c-44b9-a35b-4d4293bead85' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'd2febf59-a17d-4f97-91c7-80e75d96d3df' AS anon_1, '21ab3447-4e14-40e3-bf2e-7ec6f64d7e4f' AS anon_2, '7dec245e-91d0-5f74-8a12-db0379bda1d6' AS anon_3, '2026-11-19 12:49:04.882889' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '21ab3447-4e14-40e3-bf2e-7ec6f64d7e4f' AND question_items.review_status = 'PENDING');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '7681dabf-d727-47cb-a8f8-58da93b0f625' AS anon_1, '21ab3447-4e14-40e3-bf2e-7ec6f64d7e4f' AS anon_2, 'df38f9b4-503f-5f1b-a715-8f5755730b3f' AS anon_3, '2026-11-19 12:49:04.885884' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '21ab3447-4e14-40e3-bf2e-7ec6f64d7e4f' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["BACKEND", "SRE"]', position_codes_json='["BACKEND_GENERAL", "SRE"]', updated_at='2026-11-19 12:49:04.896750+00:00' WHERE question_items.id = '21ab3447-4e14-40e3-bf2e-7ec6f64d7e4f' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '1a1ac2fb-2400-4c22-97ad-1ca5ac02fe4a' AS anon_1, '24acf237-41f6-4fc4-922f-b28dd53db1f1' AS anon_2, 'f3fa9bba-ecc7-507a-81d5-540919153af6' AS anon_3, '2026-11-19 12:49:04.900912' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '24acf237-41f6-4fc4-922f-b28dd53db1f1' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["BACKEND"]', position_codes_json='["GO_BACKEND"]', updated_at='2026-11-19 12:49:04.909305+00:00' WHERE question_items.id = '24acf237-41f6-4fc4-922f-b28dd53db1f1' AND question_items.review_status = 'PENDING';
UPDATE question_company_links SET association_type='UNVERIFIED', updated_at='2026-11-19 12:49:04.920251' WHERE question_company_links.id = '4c37be04-9069-415d-901f-931c1d1498d1' AND question_company_links.question_id IN (SELECT question_items.id 
FROM question_items 
WHERE question_items.review_status = 'PENDING');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '5fda7665-6ad0-4da7-9169-b269baa272c3' AS anon_1, '25a7fff4-c694-49e4-be84-0b7df76cdc98' AS anon_2, '8dde78bf-424f-5074-9db7-cec505a44c4e' AS anon_3, '2026-11-19 12:49:04.914779' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '25a7fff4-c694-49e4-be84-0b7df76cdc98' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["BACKEND"]', position_codes_json='["JAVA_BACKEND"]', updated_at='2026-11-19 12:49:04.927805+00:00' WHERE question_items.id = '25a7fff4-c694-49e4-be84-0b7df76cdc98' AND question_items.review_status = 'PENDING';
UPDATE question_items SET status='RESTRICTED', updated_at='2026-11-19 12:49:04.932253+00:00' WHERE question_items.id = '298d8116-0936-47de-b5a2-8d28f03c97ce' AND question_items.review_status = 'PENDING';
UPDATE question_company_links SET association_type='UNVERIFIED', updated_at='2026-11-19 12:49:04.944357' WHERE question_company_links.id = 'cb8901cc-9f21-4cd1-b50c-bce4083cfeed' AND question_company_links.question_id IN (SELECT question_items.id 
FROM question_items 
WHERE question_items.review_status = 'PENDING');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'ad25d029-3522-4034-aeda-b1ca223a612e' AS anon_1, '2fbda038-2ed1-4f31-8c8f-4739688e49c4' AS anon_2, '8dde78bf-424f-5074-9db7-cec505a44c4e' AS anon_3, '2026-11-19 12:49:04.937943' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '2fbda038-2ed1-4f31-8c8f-4739688e49c4' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["BACKEND"]', position_codes_json='["JAVA_BACKEND"]', updated_at='2026-11-19 12:49:04.951427+00:00' WHERE question_items.id = '2fbda038-2ed1-4f31-8c8f-4739688e49c4' AND question_items.review_status = 'PENDING';
UPDATE question_items SET status='RESTRICTED', updated_at='2026-11-19 12:49:04.958006+00:00' WHERE question_items.id = '334547c3-0a27-4e26-955e-845cb2325514' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '32486023-5035-45f9-9521-02b19bed40f9' AS anon_1, '462efdec-5c37-4505-8d4e-84d380d34adb' AS anon_2, '0e88af15-4e59-5aaa-84ef-558cf4d72734' AS anon_3, '2026-11-19 12:49:04.969886' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '462efdec-5c37-4505-8d4e-84d380d34adb' AND question_items.review_status = 'PENDING');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '342e4601-c304-415b-adab-cdac8ddda2bf' AS anon_1, '462efdec-5c37-4505-8d4e-84d380d34adb' AS anon_2, '7dec245e-91d0-5f74-8a12-db0379bda1d6' AS anon_3, '2026-11-19 12:49:04.963533' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '462efdec-5c37-4505-8d4e-84d380d34adb' AND question_items.review_status = 'PENDING');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'e2872aae-4f40-482f-be31-1082ec4e172c' AS anon_1, '462efdec-5c37-4505-8d4e-84d380d34adb' AS anon_2, '8dde78bf-424f-5074-9db7-cec505a44c4e' AS anon_3, '2026-11-19 12:49:04.967985' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '462efdec-5c37-4505-8d4e-84d380d34adb' AND question_items.review_status = 'PENDING');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '2f96790f-855a-466a-8376-d40c80e2a2ef' AS anon_1, '462efdec-5c37-4505-8d4e-84d380d34adb' AS anon_2, 'f3fa9bba-ecc7-507a-81d5-540919153af6' AS anon_3, '2026-11-19 12:49:04.965457' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '462efdec-5c37-4505-8d4e-84d380d34adb' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["BACKEND"]', position_codes_json='["BACKEND_GENERAL", "GO_BACKEND", "JAVA_BACKEND", "PYTHON_BACKEND"]', updated_at='2026-11-19 12:49:04.983433+00:00' WHERE question_items.id = '462efdec-5c37-4505-8d4e-84d380d34adb' AND question_items.review_status = 'PENDING';
UPDATE question_items SET status='RESTRICTED', updated_at='2026-11-19 12:49:04.987924+00:00' WHERE question_items.id = '46af041b-0b5c-4890-a6e2-e813003c78ae' AND question_items.review_status = 'PENDING';
UPDATE question_company_links SET association_type='UNVERIFIED', updated_at='2026-11-19 12:49:04.997608' WHERE question_company_links.id = '8ffb5a97-14dc-41d9-8294-349a941a9618' AND question_company_links.question_id IN (SELECT question_items.id 
FROM question_items 
WHERE question_items.review_status = 'PENDING');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'a31d6b73-0815-43de-a45c-4aefb2bb7248' AS anon_1, '49200a26-d5dc-4e06-a5bd-e7aa6b8e0847' AS anon_2, '8dde78bf-424f-5074-9db7-cec505a44c4e' AS anon_3, '2026-11-19 12:49:04.992372' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '49200a26-d5dc-4e06-a5bd-e7aa6b8e0847' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["BACKEND"]', position_codes_json='["JAVA_BACKEND"]', updated_at='2026-11-19 12:49:05.004379+00:00' WHERE question_items.id = '49200a26-d5dc-4e06-a5bd-e7aa6b8e0847' AND question_items.review_status = 'PENDING';
UPDATE question_company_links SET association_type='UNVERIFIED', updated_at='2026-11-19 12:49:05.015225' WHERE question_company_links.id = 'c39d4ff7-d10f-4691-9adb-3acbb4c5fb93' AND question_company_links.question_id IN (SELECT question_items.id 
FROM question_items 
WHERE question_items.review_status = 'PENDING');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'f3c071b9-cb13-4eae-8242-2da9abb67909' AS anon_1, '4fb72762-8681-4fe8-abeb-c0a606270b4b' AS anon_2, '8dde78bf-424f-5074-9db7-cec505a44c4e' AS anon_3, '2026-11-19 12:49:05.009033' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '4fb72762-8681-4fe8-abeb-c0a606270b4b' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["BACKEND"]', position_codes_json='["JAVA_BACKEND"]', updated_at='2026-11-19 12:49:05.021717+00:00' WHERE question_items.id = '4fb72762-8681-4fe8-abeb-c0a606270b4b' AND question_items.review_status = 'PENDING';
UPDATE question_company_links SET association_type='UNVERIFIED', updated_at='2026-11-19 12:49:05.032128' WHERE question_company_links.id = '29212f29-272c-48ac-9424-246a9fbf87d3' AND question_company_links.question_id IN (SELECT question_items.id 
FROM question_items 
WHERE question_items.review_status = 'PENDING');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '31c37cb9-7330-4a61-a12b-c54c94dcd4c7' AS anon_1, '5adcc0e9-cc9d-4fdb-8f14-6a9dfbbcea9a' AS anon_2, '8dde78bf-424f-5074-9db7-cec505a44c4e' AS anon_3, '2026-11-19 12:49:05.026405' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '5adcc0e9-cc9d-4fdb-8f14-6a9dfbbcea9a' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["BACKEND"]', position_codes_json='["JAVA_BACKEND"]', updated_at='2026-11-19 12:49:05.039547+00:00' WHERE question_items.id = '5adcc0e9-cc9d-4fdb-8f14-6a9dfbbcea9a' AND question_items.review_status = 'PENDING';
UPDATE question_company_links SET association_type='UNVERIFIED', updated_at='2026-11-19 12:49:05.050457' WHERE question_company_links.id = '03cdd3ba-8669-4e5a-b9ac-0ce60d5eb9a8' AND question_company_links.question_id IN (SELECT question_items.id 
FROM question_items 
WHERE question_items.review_status = 'PENDING');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '7e380c79-06bb-4c1e-af58-2065c7486001' AS anon_1, '5e10022d-096d-4632-8a0f-aa359deb879a' AS anon_2, '8dde78bf-424f-5074-9db7-cec505a44c4e' AS anon_3, '2026-11-19 12:49:05.044075' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '5e10022d-096d-4632-8a0f-aa359deb879a' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["BACKEND"]', position_codes_json='["JAVA_BACKEND"]', updated_at='2026-11-19 12:49:05.057408+00:00' WHERE question_items.id = '5e10022d-096d-4632-8a0f-aa359deb879a' AND question_items.review_status = 'PENDING';
UPDATE question_items SET status='RESTRICTED', updated_at='2026-11-19 12:49:05.061789+00:00' WHERE question_items.id = '63891b55-a68b-4a94-832a-4465ab1d6043' AND question_items.review_status = 'PENDING';
UPDATE question_company_links SET association_type='UNVERIFIED', updated_at='2026-11-19 12:49:05.072608' WHERE question_company_links.id = '66471822-36c3-4a68-b5f7-3b9d69ec62d5' AND question_company_links.question_id IN (SELECT question_items.id 
FROM question_items 
WHERE question_items.review_status = 'PENDING');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '29bb72fc-b745-4d92-97eb-719ee4ff66ae' AS anon_1, '6e7f50f9-9d41-47f6-af6c-e394e70aaf87' AS anon_2, '8dde78bf-424f-5074-9db7-cec505a44c4e' AS anon_3, '2026-11-19 12:49:05.066996' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '6e7f50f9-9d41-47f6-af6c-e394e70aaf87' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["BACKEND"]', position_codes_json='["JAVA_BACKEND"]', updated_at='2026-11-19 12:49:05.079644+00:00' WHERE question_items.id = '6e7f50f9-9d41-47f6-af6c-e394e70aaf87' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '37e54ae1-4bcd-47ce-9784-5e044fb1950a' AS anon_1, '729e0a73-157c-41bb-b8e8-9837dcb80d3e' AS anon_2, '0e88af15-4e59-5aaa-84ef-558cf4d72734' AS anon_3, '2026-11-19 12:49:05.091097' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '729e0a73-157c-41bb-b8e8-9837dcb80d3e' AND question_items.review_status = 'PENDING');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '11827214-e1ab-4dd0-b911-477cdefe21be' AS anon_1, '729e0a73-157c-41bb-b8e8-9837dcb80d3e' AS anon_2, '7dec245e-91d0-5f74-8a12-db0379bda1d6' AS anon_3, '2026-11-19 12:49:05.084744' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '729e0a73-157c-41bb-b8e8-9837dcb80d3e' AND question_items.review_status = 'PENDING');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'dde6763e-10b1-4510-87aa-26daecb82365' AS anon_1, '729e0a73-157c-41bb-b8e8-9837dcb80d3e' AS anon_2, '8dde78bf-424f-5074-9db7-cec505a44c4e' AS anon_3, '2026-11-19 12:49:05.088978' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '729e0a73-157c-41bb-b8e8-9837dcb80d3e' AND question_items.review_status = 'PENDING');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '5e2e0db9-e045-4033-87c0-e833a934ce66' AS anon_1, '729e0a73-157c-41bb-b8e8-9837dcb80d3e' AS anon_2, 'f3fa9bba-ecc7-507a-81d5-540919153af6' AS anon_3, '2026-11-19 12:49:05.087187' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '729e0a73-157c-41bb-b8e8-9837dcb80d3e' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["BACKEND"]', position_codes_json='["BACKEND_GENERAL", "GO_BACKEND", "JAVA_BACKEND", "PYTHON_BACKEND"]', updated_at='2026-11-19 12:49:05.105680+00:00' WHERE question_items.id = '729e0a73-157c-41bb-b8e8-9837dcb80d3e' AND question_items.review_status = 'PENDING';
UPDATE question_company_links SET association_type='UNVERIFIED', updated_at='2026-11-19 12:49:05.117014' WHERE question_company_links.id = '99361f61-1345-4c6f-aef5-f606b94a566f' AND question_company_links.question_id IN (SELECT question_items.id 
FROM question_items 
WHERE question_items.review_status = 'PENDING');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '8fa22d9e-dce8-41e0-b0fe-67798c6b23fb' AS anon_1, '732bc602-33d3-45ab-ac31-a942329e2575' AS anon_2, '8dde78bf-424f-5074-9db7-cec505a44c4e' AS anon_3, '2026-11-19 12:49:05.111235' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '732bc602-33d3-45ab-ac31-a942329e2575' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["BACKEND"]', position_codes_json='["JAVA_BACKEND"]', updated_at='2026-11-19 12:49:05.124077+00:00' WHERE question_items.id = '732bc602-33d3-45ab-ac31-a942329e2575' AND question_items.review_status = 'PENDING';
UPDATE question_company_links SET association_type='UNVERIFIED', updated_at='2026-11-19 12:49:05.135040' WHERE question_company_links.id = '1e3f53b7-77f1-405b-b02f-1b13206adf37' AND question_company_links.question_id IN (SELECT question_items.id 
FROM question_items 
WHERE question_items.review_status = 'PENDING');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '51e4c8ea-b57a-4be6-b4bf-9d5b1f4177c6' AS anon_1, '74f2f9bc-3a52-4049-85d8-2dce7d0a0f5a' AS anon_2, '8dde78bf-424f-5074-9db7-cec505a44c4e' AS anon_3, '2026-11-19 12:49:05.128524' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '74f2f9bc-3a52-4049-85d8-2dce7d0a0f5a' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["BACKEND"]', position_codes_json='["JAVA_BACKEND"]', updated_at='2026-11-19 12:49:05.141489+00:00' WHERE question_items.id = '74f2f9bc-3a52-4049-85d8-2dce7d0a0f5a' AND question_items.review_status = 'PENDING';
UPDATE question_items SET status='RESTRICTED', updated_at='2026-11-19 12:49:05.147749+00:00' WHERE question_items.id = '757cdadb-b119-4da3-94c9-350ec2f44644' AND question_items.review_status = 'PENDING';
UPDATE question_items SET status='RESTRICTED', updated_at='2026-11-19 12:49:05.152098+00:00' WHERE question_items.id = '765239b1-8f24-40a2-b644-cad7e49148d0' AND question_items.review_status = 'PENDING';
UPDATE question_company_links SET association_type='UNVERIFIED', updated_at='2026-11-19 12:49:05.162963' WHERE question_company_links.id = '8c932c9c-429d-49e4-9c06-2f6eba1387f0' AND question_company_links.question_id IN (SELECT question_items.id 
FROM question_items 
WHERE question_items.review_status = 'PENDING');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'f0c03ff7-51aa-4529-867f-656b33526f20' AS anon_1, '802c00d7-7a1c-4894-8af6-841996d0e058' AS anon_2, '8dde78bf-424f-5074-9db7-cec505a44c4e' AS anon_3, '2026-11-19 12:49:05.157160' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '802c00d7-7a1c-4894-8af6-841996d0e058' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["BACKEND"]', position_codes_json='["JAVA_BACKEND"]', updated_at='2026-11-19 12:49:05.169383+00:00' WHERE question_items.id = '802c00d7-7a1c-4894-8af6-841996d0e058' AND question_items.review_status = 'PENDING';
UPDATE question_company_links SET association_type='UNVERIFIED', updated_at='2026-11-19 12:49:05.180461' WHERE question_company_links.id = '7b4c3ccb-ee40-4a4b-9c16-8efe10cef150' AND question_company_links.question_id IN (SELECT question_items.id 
FROM question_items 
WHERE question_items.review_status = 'PENDING');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '5164d4a0-fd80-4770-986b-7087b64b7582' AS anon_1, '85a2db33-a0e5-42ba-8319-197a8a543709' AS anon_2, '8dde78bf-424f-5074-9db7-cec505a44c4e' AS anon_3, '2026-11-19 12:49:05.174099' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '85a2db33-a0e5-42ba-8319-197a8a543709' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["BACKEND"]', position_codes_json='["JAVA_BACKEND"]', updated_at='2026-11-19 12:49:05.187387+00:00' WHERE question_items.id = '85a2db33-a0e5-42ba-8319-197a8a543709' AND question_items.review_status = 'PENDING';
UPDATE question_items SET status='RESTRICTED', updated_at='2026-11-19 12:49:05.192861+00:00' WHERE question_items.id = '88dbaa80-55c9-4ff9-90a0-09ad4d1476ff' AND question_items.review_status = 'PENDING';
UPDATE question_items SET status='RESTRICTED', updated_at='2026-11-19 12:49:05.197209+00:00' WHERE question_items.id = '92ffd661-700c-4376-ab86-03f2d3df089f' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'b9d5bd20-4b6f-4364-8d9b-9cb546081d0f' AS anon_1, '9fecd042-06a9-4886-9ed3-1321d7f29910' AS anon_2, '5c9b4112-90ed-5e5c-9b8b-4e4a209af670' AS anon_3, '2026-11-19 12:49:05.202556' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = '9fecd042-06a9-4886-9ed3-1321d7f29910' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["AI"]', position_codes_json='["AI_ALGORITHM"]', updated_at='2026-11-19 12:49:05.210995+00:00' WHERE question_items.id = '9fecd042-06a9-4886-9ed3-1321d7f29910' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '5117ae89-15b8-41f4-b04b-d8cc62e38212' AS anon_1, 'a03babc4-6969-4fd7-bb4e-139dc09492dd' AS anon_2, '7dec245e-91d0-5f74-8a12-db0379bda1d6' AS anon_3, '2026-11-19 12:49:05.216111' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'a03babc4-6969-4fd7-bb4e-139dc09492dd' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["BACKEND"]', position_codes_json='["BACKEND_GENERAL"]', updated_at='2026-11-19 12:49:05.224545+00:00' WHERE question_items.id = 'a03babc4-6969-4fd7-bb4e-139dc09492dd' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'c57afb2b-cd00-4437-b72f-fcb87be607e9' AS anon_1, 'a3b0cc0b-a60d-4639-a717-b8135e2078b7' AS anon_2, '0e88af15-4e59-5aaa-84ef-558cf4d72734' AS anon_3, '2026-11-19 12:49:05.235934' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'a3b0cc0b-a60d-4639-a717-b8135e2078b7' AND question_items.review_status = 'PENDING');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'b50b58bd-a346-41c8-9ea1-e97087923673' AS anon_1, 'a3b0cc0b-a60d-4639-a717-b8135e2078b7' AS anon_2, '7dec245e-91d0-5f74-8a12-db0379bda1d6' AS anon_3, '2026-11-19 12:49:05.229836' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'a3b0cc0b-a60d-4639-a717-b8135e2078b7' AND question_items.review_status = 'PENDING');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'ecbd46c9-4f41-47fb-baed-31b85e8f8c58' AS anon_1, 'a3b0cc0b-a60d-4639-a717-b8135e2078b7' AS anon_2, '8dde78bf-424f-5074-9db7-cec505a44c4e' AS anon_3, '2026-11-19 12:49:05.233886' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'a3b0cc0b-a60d-4639-a717-b8135e2078b7' AND question_items.review_status = 'PENDING');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'a37c035a-b496-438f-ad6e-daf8538dd6c6' AS anon_1, 'a3b0cc0b-a60d-4639-a717-b8135e2078b7' AS anon_2, 'f3fa9bba-ecc7-507a-81d5-540919153af6' AS anon_3, '2026-11-19 12:49:05.232031' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'a3b0cc0b-a60d-4639-a717-b8135e2078b7' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["BACKEND"]', position_codes_json='["BACKEND_GENERAL", "GO_BACKEND", "JAVA_BACKEND", "PYTHON_BACKEND"]', updated_at='2026-11-19 12:49:05.249792+00:00' WHERE question_items.id = 'a3b0cc0b-a60d-4639-a717-b8135e2078b7' AND question_items.review_status = 'PENDING';
UPDATE question_items SET status='RESTRICTED', updated_at='2026-11-19 12:49:05.255221+00:00' WHERE question_items.id = 'b9aae66d-d3b8-46d1-9b8f-3833a9242f39' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '8c9b47c6-4b1d-4e72-8e96-f7a570cc4544' AS anon_1, 'c3ec955c-5c7a-49f5-ab49-754cdfa308f6' AS anon_2, '8dde78bf-424f-5074-9db7-cec505a44c4e' AS anon_3, '2026-11-19 12:49:05.262802' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'c3ec955c-5c7a-49f5-ab49-754cdfa308f6' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["BACKEND"]', position_codes_json='["JAVA_BACKEND"]', updated_at='2026-11-19 12:49:05.271317+00:00' WHERE question_items.id = 'c3ec955c-5c7a-49f5-ab49-754cdfa308f6' AND question_items.review_status = 'PENDING';
UPDATE question_items SET status='RESTRICTED', updated_at='2026-11-19 12:49:05.276020+00:00' WHERE question_items.id = 'c9011a6d-deca-4e48-9740-b27fc4a0b09c' AND question_items.review_status = 'PENDING';
UPDATE question_items SET status='RESTRICTED', updated_at='2026-11-19 12:49:05.280874+00:00' WHERE question_items.id = 'ce94481d-0eab-4af3-a9a6-5381e5f106ce' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '59889ead-10ce-4642-877b-55df93e8b47f' AS anon_1, 'dea7c583-2a0f-4bd5-8794-320ed82ea68a' AS anon_2, '7dec245e-91d0-5f74-8a12-db0379bda1d6' AS anon_3, '2026-11-19 12:49:05.286740' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'dea7c583-2a0f-4bd5-8794-320ed82ea68a' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["BACKEND"]', position_codes_json='["BACKEND_GENERAL"]', updated_at='2026-11-19 12:49:05.296321+00:00' WHERE question_items.id = 'dea7c583-2a0f-4bd5-8794-320ed82ea68a' AND question_items.review_status = 'PENDING';
UPDATE question_items SET status='RESTRICTED', updated_at='2026-11-19 12:49:05.301266+00:00' WHERE question_items.id = 'e15501be-3d09-446d-9c1e-4155409baa4c' AND question_items.review_status = 'PENDING';
UPDATE question_items SET status='RESTRICTED', updated_at='2026-11-19 12:49:05.306928+00:00' WHERE question_items.id = 'e8be137e-2a14-4cb7-8d22-d565ef7e0985' AND question_items.review_status = 'PENDING';
UPDATE question_items SET status='RESTRICTED', updated_at='2026-11-19 12:49:05.315298+00:00' WHERE question_items.id = 'f1787bc3-b916-40a8-a932-8ddf61ab6cac' AND question_items.review_status = 'PENDING';
UPDATE question_items SET status='RESTRICTED', updated_at='2026-11-19 12:49:05.322700+00:00' WHERE question_items.id = 'f905f367-a04e-4e96-a030-eefcc61c94c0' AND question_items.review_status = 'PENDING';
UPDATE question_company_links SET association_type='UNVERIFIED', updated_at='2026-11-19 12:49:05.334334' WHERE question_company_links.id = 'cf3b9f99-a696-4935-adbf-96e3709a329e' AND question_company_links.question_id IN (SELECT question_items.id 
FROM question_items 
WHERE question_items.review_status = 'PENDING');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'b8419985-cab1-41c3-bd0c-0dba0ee9de6e' AS anon_1, 'f98e1868-7d60-4a3c-a5e0-960821d07aa6' AS anon_2, '8dde78bf-424f-5074-9db7-cec505a44c4e' AS anon_3, '2026-11-19 12:49:05.327707' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'f98e1868-7d60-4a3c-a5e0-960821d07aa6' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["BACKEND"]', position_codes_json='["JAVA_BACKEND"]', updated_at='2026-11-19 12:49:05.342856+00:00' WHERE question_items.id = 'f98e1868-7d60-4a3c-a5e0-960821d07aa6' AND question_items.review_status = 'PENDING';
UPDATE question_items SET status='RESTRICTED', updated_at='2026-11-19 12:49:05.347217+00:00' WHERE question_items.id = '5fa57c6c-9f2d-4345-ba54-b7f44f8739c0' AND question_items.review_status = 'PENDING';
UPDATE question_items SET status='RESTRICTED', updated_at='2026-11-19 12:49:05.352088+00:00' WHERE question_items.id = 'a48791a2-d9c8-416c-b1b9-78998d1ae04a' AND question_items.review_status = 'PENDING';
UPDATE question_items SET status='RESTRICTED', updated_at='2026-11-19 12:49:05.357108+00:00' WHERE question_items.id = 'b46db7cf-1961-4471-9f7c-5ae0c939c881' AND question_items.review_status = 'PENDING';
UPDATE question_items SET status='RESTRICTED', updated_at='2026-11-19 12:49:05.361700+00:00' WHERE question_items.id = 'b5d820a6-214c-4ca1-b9ba-f45921a21c67' AND question_items.review_status = 'PENDING';
UPDATE question_items SET status='RESTRICTED', updated_at='2026-11-19 12:49:05.366431+00:00' WHERE question_items.id = 'f1c88741-5e43-4fbb-b3cd-9dc392c1cb8b' AND question_items.review_status = 'PENDING';
UPDATE question_items SET status='RESTRICTED', updated_at='2026-11-19 12:49:05.371606+00:00' WHERE question_items.id = 'f243b9ae-6fa9-4399-b15c-101916a70921' AND question_items.review_status = 'PENDING';
COMMIT;

-- 补充数据库隔离级别相关岗位识别
-- 待审核新题岗位回填与误收修正；不修改已审核题目。无DDL。执行前保留备份。
SET NAMES utf8mb4;
START TRANSACTION;
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'e4e84eef-46ca-4fd9-8ddf-ca28498d19b2' AS anon_1, 'f0b5916f-02e0-4da6-937b-7bb61d54fc6d' AS anon_2, '0e88af15-4e59-5aaa-84ef-558cf4d72734' AS anon_3, '2026-11-19 12:50:26.282140' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'f0b5916f-02e0-4da6-937b-7bb61d54fc6d' AND question_items.review_status = 'PENDING');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'b20e33af-a61b-4538-b0dc-2b9045f78053' AS anon_1, 'f0b5916f-02e0-4da6-937b-7bb61d54fc6d' AS anon_2, '7dec245e-91d0-5f74-8a12-db0379bda1d6' AS anon_3, '2026-11-19 12:50:26.275186' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'f0b5916f-02e0-4da6-937b-7bb61d54fc6d' AND question_items.review_status = 'PENDING');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '7d480bb3-752a-4f3a-bb5d-259d543309cf' AS anon_1, 'f0b5916f-02e0-4da6-937b-7bb61d54fc6d' AS anon_2, '8dde78bf-424f-5074-9db7-cec505a44c4e' AS anon_3, '2026-11-19 12:50:26.279819' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'f0b5916f-02e0-4da6-937b-7bb61d54fc6d' AND question_items.review_status = 'PENDING');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '37ed0667-170a-4d51-9331-91258148695b' AS anon_1, 'f0b5916f-02e0-4da6-937b-7bb61d54fc6d' AS anon_2, 'f3fa9bba-ecc7-507a-81d5-540919153af6' AS anon_3, '2026-11-19 12:50:26.277902' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'f0b5916f-02e0-4da6-937b-7bb61d54fc6d' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["BACKEND"]', position_codes_json='["BACKEND_GENERAL", "GO_BACKEND", "JAVA_BACKEND", "PYTHON_BACKEND"]', updated_at='2026-11-19 12:50:26.299466+00:00' WHERE question_items.id = 'f0b5916f-02e0-4da6-937b-7bb61d54fc6d' AND question_items.review_status = 'PENDING';
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '20cf5cb8-c964-4c19-8785-2a6730eadc66' AS anon_1, 'f3edd200-a712-4f68-9a6f-5b432f175edb' AS anon_2, '0e88af15-4e59-5aaa-84ef-558cf4d72734' AS anon_3, '2026-11-19 12:50:26.311526' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'f3edd200-a712-4f68-9a6f-5b432f175edb' AND question_items.review_status = 'PENDING');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '0263125c-4bd2-4bdd-90d8-31362acd3e3c' AS anon_1, 'f3edd200-a712-4f68-9a6f-5b432f175edb' AS anon_2, '7dec245e-91d0-5f74-8a12-db0379bda1d6' AS anon_3, '2026-11-19 12:50:26.305622' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'f3edd200-a712-4f68-9a6f-5b432f175edb' AND question_items.review_status = 'PENDING');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT 'ebb9e4da-24af-469b-b824-0814604b5ed7' AS anon_1, 'f3edd200-a712-4f68-9a6f-5b432f175edb' AS anon_2, '8dde78bf-424f-5074-9db7-cec505a44c4e' AS anon_3, '2026-11-19 12:50:26.309540' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'f3edd200-a712-4f68-9a6f-5b432f175edb' AND question_items.review_status = 'PENDING');
INSERT IGNORE INTO question_position_links (id, question_id, position_id, created_at) SELECT '8c140560-56ce-4e9f-bec4-40a6fab0a8b9' AS anon_1, 'f3edd200-a712-4f68-9a6f-5b432f175edb' AS anon_2, 'f3fa9bba-ecc7-507a-81d5-540919153af6' AS anon_3, '2026-11-19 12:50:26.307712' AS anon_4 FROM DUAL 
WHERE EXISTS (SELECT question_items.id 
FROM question_items 
WHERE question_items.id = 'f3edd200-a712-4f68-9a6f-5b432f175edb' AND question_items.review_status = 'PENDING');
UPDATE question_items SET job_families_json='["BACKEND"]', position_codes_json='["BACKEND_GENERAL", "GO_BACKEND", "JAVA_BACKEND", "PYTHON_BACKEND"]', updated_at='2026-11-19 12:50:26.325171+00:00' WHERE question_items.id = 'f3edd200-a712-4f68-9a6f-5b432f175edb' AND question_items.review_status = 'PENDING';
COMMIT;
