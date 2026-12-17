-- Little Elephant: LVRAG 二次元/日本经典 personas (2026-12-16).
-- Bundles under /opt/lvrag/nihon; quoted source = 青空文库 public-domain Japanese texts (著作権なし).
-- Idempotent: inserts only when absent. Agents are switched with lvrag-agent.sh llm.

INSERT INTO `ai_model_config`
    (`id`, `model_type`, `model_code`, `model_name`, `is_default`, `is_enabled`, `config_json`, `doc_link`, `remark`, `sort`, `creator`, `create_date`, `updater`, `update_date`)
SELECT 'LLM_LvragMomotaro', 'LLM', 'lvrag', 'LVRAG 桃太郎', 0, 1,
       '{"type": "lvrag", "persona": "momotaro", "bundle_dir": "/opt/lvrag/nihon", "model_name": "mimo-v2.6", "base_url": "http://172.17.0.1:11434", "api_key": "ollama", "reasoning_effort": "none"}',
       NULL,
       'LVRAG 桃太郎人格：故事情节问题依据审核过的楠山正雄《桃太郎》（青空文库）条目回答；与桃太郎相关但查不到、或属于现代动画电影改编的问题不交给大模型；其余交给 mimo。人格包需挂载到 /opt/lvrag/nihon/momotaro。',
       106, 1, NOW(), 1, NOW()
WHERE NOT EXISTS (SELECT 1 FROM `ai_model_config` WHERE `id` = 'LLM_LvragMomotaro');

INSERT INTO `ai_model_config`
    (`id`, `model_type`, `model_code`, `model_name`, `is_default`, `is_enabled`, `config_json`, `doc_link`, `remark`, `sort`, `creator`, `create_date`, `updater`, `update_date`)
SELECT 'LLM_LvragKaguyahime', 'LLM', 'lvrag', 'LVRAG 辉夜姬', 0, 1,
       '{"type": "lvrag", "persona": "kaguyahime", "bundle_dir": "/opt/lvrag/nihon", "model_name": "mimo-v2.6", "base_url": "http://172.17.0.1:11434", "api_key": "ollama", "reasoning_effort": "none"}',
       NULL,
       'LVRAG 辉夜姬人格：故事情节问题依据审核过的和田万吉《竹取物語》（青空文库）条目回答；与辉夜姬相关但查不到、或属于现代动画电影改编的问题不交给大模型；其余交给 mimo。人格包需挂载到 /opt/lvrag/nihon/kaguyahime。',
       107, 1, NOW(), 1, NOW()
WHERE NOT EXISTS (SELECT 1 FROM `ai_model_config` WHERE `id` = 'LLM_LvragKaguyahime');

INSERT INTO `ai_model_config`
    (`id`, `model_type`, `model_code`, `model_name`, `is_default`, `is_enabled`, `config_json`, `doc_link`, `remark`, `sort`, `creator`, `create_date`, `updater`, `update_date`)
SELECT 'LLM_LvragUrashima', 'LLM', 'lvrag', 'LVRAG 浦岛太郎', 0, 1,
       '{"type": "lvrag", "persona": "urashima", "bundle_dir": "/opt/lvrag/nihon", "model_name": "mimo-v2.6", "base_url": "http://172.17.0.1:11434", "api_key": "ollama", "reasoning_effort": "none"}',
       NULL,
       'LVRAG 浦岛太郎人格：故事情节问题依据审核过的楠山正雄《浦島太郎》（青空文库）条目回答；与浦岛太郎相关但查不到、或属于现代动画电影改编的问题不交给大模型；其余交给 mimo。人格包需挂载到 /opt/lvrag/nihon/urashima。',
       108, 1, NOW(), 1, NOW()
WHERE NOT EXISTS (SELECT 1 FROM `ai_model_config` WHERE `id` = 'LLM_LvragUrashima');

INSERT INTO `ai_model_config`
    (`id`, `model_type`, `model_code`, `model_name`, `is_default`, `is_enabled`, `config_json`, `doc_link`, `remark`, `sort`, `creator`, `create_date`, `updater`, `update_date`)
SELECT 'LLM_LvragIssunboshi', 'LLM', 'lvrag', 'LVRAG 一寸法师', 0, 1,
       '{"type": "lvrag", "persona": "issunboshi", "bundle_dir": "/opt/lvrag/nihon", "model_name": "mimo-v2.6", "base_url": "http://172.17.0.1:11434", "api_key": "ollama", "reasoning_effort": "none"}',
       NULL,
       'LVRAG 一寸法师人格：故事情节问题依据审核过的楠山正雄《一寸法師》（青空文库）条目回答；与一寸法师相关但查不到、或属于现代动画电影改编的问题不交给大模型；其余交给 mimo。人格包需挂载到 /opt/lvrag/nihon/issunboshi。',
       109, 1, NOW(), 1, NOW()
WHERE NOT EXISTS (SELECT 1 FROM `ai_model_config` WHERE `id` = 'LLM_LvragIssunboshi');

INSERT INTO `ai_model_config`
    (`id`, `model_type`, `model_code`, `model_name`, `is_default`, `is_enabled`, `config_json`, `doc_link`, `remark`, `sort`, `creator`, `create_date`, `updater`, `update_date`)
SELECT 'LLM_LvragKintaro', 'LLM', 'lvrag', 'LVRAG 金太郎', 0, 1,
       '{"type": "lvrag", "persona": "kintaro", "bundle_dir": "/opt/lvrag/nihon", "model_name": "mimo-v2.6", "base_url": "http://172.17.0.1:11434", "api_key": "ollama", "reasoning_effort": "none"}',
       NULL,
       'LVRAG 金太郎人格：故事情节问题依据审核过的楠山正雄《金太郎》（青空文库）条目回答；与金太郎相关但查不到、或属于现代动画电影改编的问题不交给大模型；其余交给 mimo。人格包需挂载到 /opt/lvrag/nihon/kintaro。',
       110, 1, NOW(), 1, NOW()
WHERE NOT EXISTS (SELECT 1 FROM `ai_model_config` WHERE `id` = 'LLM_LvragKintaro');
