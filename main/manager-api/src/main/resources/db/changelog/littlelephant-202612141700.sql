-- Little Elephant: LVRAG persona LLM provider (core/providers/llm/lvrag)
-- 1) provider type, so the console can show and edit LVRAG model configs
-- 2) one ready-made model config for the 关公 persona (bundle mounted read-only at /opt/lvrag)
-- Idempotent: rows are only inserted when absent.

INSERT INTO `ai_model_provider`
    (`id`, `model_type`, `provider_code`, `name`, `fields`, `sort`, `creator`, `create_date`, `updater`, `update_date`)
SELECT 'SYSTEM_LLM_lvrag', 'LLM', 'lvrag', 'LVRAG人格',
       '[{"key":"persona","label":"人格ID","type":"string"},{"key":"bundle_dir","label":"人格包目录","type":"string"},{"key":"model_name","label":"模型名称","type":"string"},{"key":"base_url","label":"服务地址","type":"string"},{"key":"api_key","label":"API密钥","type":"password"},{"key":"reasoning_effort","label":"思考强度","type":"string"}]',
       90, 1, NOW(), 1, NOW()
WHERE NOT EXISTS (SELECT 1 FROM `ai_model_provider` WHERE `id` = 'SYSTEM_LLM_lvrag');

INSERT INTO `ai_model_config`
    (`id`, `model_type`, `model_code`, `model_name`, `is_default`, `is_enabled`, `config_json`, `doc_link`, `remark`, `sort`, `creator`, `create_date`, `updater`, `update_date`)
SELECT 'LLM_LvragGuangong', 'LLM', 'lvrag', 'LVRAG 关公', 0, 1,
       '{"type": "lvrag", "persona": "guangong", "bundle_dir": "/opt/lvrag", "model_name": "mimo-v2.6", "base_url": "http://172.17.0.1:11434", "api_key": "ollama", "reasoning_effort": "none"}',
       NULL,
       'LVRAG 关公人格：讲故事照原文朗读；史实问题依据审核过的《三国志》条目回答；与关公相关但查不到的问题不交给大模型；其余交给 mimo。人格包需挂载到 /opt/lvrag/guangong。',
       90, 1, NOW(), 1, NOW()
WHERE NOT EXISTS (SELECT 1 FROM `ai_model_config` WHERE `id` = 'LLM_LvragGuangong');
