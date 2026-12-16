-- Little Elephant: LVRAG 二次元/神话传说 personas (2026-12-16): 哪吒、敖丙.
-- Bundles under /opt/lvrag/shenhua; the only quoted source is 《封神演义》 (明代小说, public domain).
-- Idempotent: inserts only when absent. Agents are switched to these configs with lvrag-agent.sh.

INSERT INTO `ai_model_config`
    (`id`, `model_type`, `model_code`, `model_name`, `is_default`, `is_enabled`, `config_json`, `doc_link`, `remark`, `sort`, `creator`, `create_date`, `updater`, `update_date`)
SELECT 'LLM_LvragNezha', 'LLM', 'lvrag', 'LVRAG 哪吒', 0, 1,
       '{"type": "lvrag", "persona": "nezha", "bundle_dir": "/opt/lvrag/shenhua", "model_name": "mimo-v2.6", "base_url": "http://172.17.0.1:11434", "api_key": "ollama", "reasoning_effort": "none"}',
       NULL,
       'LVRAG 哪吒人格：故事情节问题依据审核过的《封神演义》条目回答；与哪吒相关但查不到、或属于现代影视改编的问题不交给大模型；其余交给 mimo。人格包需挂载到 /opt/lvrag/shenhua/nezha。',
       104, 1, NOW(), 1, NOW()
WHERE NOT EXISTS (SELECT 1 FROM `ai_model_config` WHERE `id` = 'LLM_LvragNezha');

INSERT INTO `ai_model_config`
    (`id`, `model_type`, `model_code`, `model_name`, `is_default`, `is_enabled`, `config_json`, `doc_link`, `remark`, `sort`, `creator`, `create_date`, `updater`, `update_date`)
SELECT 'LLM_LvragAobing', 'LLM', 'lvrag', 'LVRAG 敖丙', 0, 1,
       '{"type": "lvrag", "persona": "aobing", "bundle_dir": "/opt/lvrag/shenhua", "model_name": "mimo-v2.6", "base_url": "http://172.17.0.1:11434", "api_key": "ollama", "reasoning_effort": "none"}',
       NULL,
       'LVRAG 敖丙人格：故事情节问题依据审核过的《封神演义》条目回答；与敖丙相关但查不到、或属于现代影视改编的问题不交给大模型；其余交给 mimo。人格包需挂载到 /opt/lvrag/shenhua/aobing。',
       105, 1, NOW(), 1, NOW()
WHERE NOT EXISTS (SELECT 1 FROM `ai_model_config` WHERE `id` = 'LLM_LvragAobing');
