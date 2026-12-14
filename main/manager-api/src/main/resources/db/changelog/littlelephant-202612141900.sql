-- Little Elephant: LVRAG model config for the 诸葛亮 persona (provider SYSTEM_LLM_lvrag from 202612141700).
-- Idempotent: inserted only when absent. Bundle must be mounted at /opt/lvrag/zhugeliang.

INSERT INTO `ai_model_config`
    (`id`, `model_type`, `model_code`, `model_name`, `is_default`, `is_enabled`, `config_json`, `doc_link`, `remark`, `sort`, `creator`, `create_date`, `updater`, `update_date`)
SELECT 'LLM_LvragZhugeliang', 'LLM', 'lvrag', 'LVRAG 诸葛亮', 0, 1,
       '{"type": "lvrag", "persona": "zhugeliang", "bundle_dir": "/opt/lvrag", "model_name": "mimo-v2.6", "base_url": "http://172.17.0.1:11434", "api_key": "ollama", "reasoning_effort": "none"}',
       NULL,
       'LVRAG 诸葛亮人格：讲故事照原文朗读；史实问题依据审核过的《三国志》条目回答；与诸葛亮相关但查不到的问题不交给大模型；其余交给 mimo。人格包需挂载到 /opt/lvrag/zhugeliang。',
       91, 1, NOW(), 1, NOW()
WHERE NOT EXISTS (SELECT 1 FROM `ai_model_config` WHERE `id` = 'LLM_LvragZhugeliang');
