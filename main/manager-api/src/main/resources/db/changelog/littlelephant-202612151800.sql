-- Little Elephant: LVRAG era personas (2026-12-15). Bundles are grouped by era under /opt/lvrag:
--   chunqiu (春秋) / zhanguo (战国) / three-kingdoms (三国) / tangshi (唐诗) / songci (宋词)
-- 1) 12 new model configs (provider SYSTEM_LLM_lvrag from 202612141700), each with its era bundle_dir.
-- 2) 关公 / 诸葛亮 move to /opt/lvrag/three-kingdoms: deploy together with moving lvrag/guangong and
--    lvrag/zhugeliang into lvrag/three-kingdoms/ (the UPDATE only touches configs still at /opt/lvrag).
-- Idempotent: inserts only when absent.

INSERT INTO `ai_model_config`
    (`id`, `model_type`, `model_code`, `model_name`, `is_default`, `is_enabled`, `config_json`, `doc_link`, `remark`, `sort`, `creator`, `create_date`, `updater`, `update_date`)
SELECT 'LLM_LvragKongzi', 'LLM', 'lvrag', 'LVRAG 孔子', 0, 1,
       '{"type": "lvrag", "persona": "kongzi", "bundle_dir": "/opt/lvrag/chunqiu", "model_name": "mimo-v2.6", "base_url": "http://172.17.0.1:11434", "api_key": "ollama", "reasoning_effort": "none"}',
       NULL,
       'LVRAG 孔子人格：史实问题依据审核过的《史记·孔子世家》和《论语》条目回答；与孔子相关但查不到的问题不交给大模型；其余交给 mimo。人格包需挂载到 /opt/lvrag/chunqiu/kongzi。',
       92, 1, NOW(), 1, NOW()
WHERE NOT EXISTS (SELECT 1 FROM `ai_model_config` WHERE `id` = 'LLM_LvragKongzi');

INSERT INTO `ai_model_config`
    (`id`, `model_type`, `model_code`, `model_name`, `is_default`, `is_enabled`, `config_json`, `doc_link`, `remark`, `sort`, `creator`, `create_date`, `updater`, `update_date`)
SELECT 'LLM_LvragSunzi', 'LLM', 'lvrag', 'LVRAG 孙子', 0, 1,
       '{"type": "lvrag", "persona": "sunzi", "bundle_dir": "/opt/lvrag/chunqiu", "model_name": "mimo-v2.6", "base_url": "http://172.17.0.1:11434", "api_key": "ollama", "reasoning_effort": "none"}',
       NULL,
       'LVRAG 孙子人格：史实问题依据审核过的《史记·孙子吴起列传》和《孙子兵法》条目回答；与孙子相关但查不到的问题不交给大模型；其余交给 mimo。人格包需挂载到 /opt/lvrag/chunqiu/sunzi。',
       93, 1, NOW(), 1, NOW()
WHERE NOT EXISTS (SELECT 1 FROM `ai_model_config` WHERE `id` = 'LLM_LvragSunzi');

INSERT INTO `ai_model_config`
    (`id`, `model_type`, `model_code`, `model_name`, `is_default`, `is_enabled`, `config_json`, `doc_link`, `remark`, `sort`, `creator`, `create_date`, `updater`, `update_date`)
SELECT 'LLM_LvragLaozi', 'LLM', 'lvrag', 'LVRAG 老子', 0, 1,
       '{"type": "lvrag", "persona": "laozi", "bundle_dir": "/opt/lvrag/chunqiu", "model_name": "mimo-v2.6", "base_url": "http://172.17.0.1:11434", "api_key": "ollama", "reasoning_effort": "none"}',
       NULL,
       'LVRAG 老子人格：史实问题依据审核过的《史记·老子韩非列传》和《道德经》条目回答；与老子相关但查不到的问题不交给大模型；其余交给 mimo。人格包需挂载到 /opt/lvrag/chunqiu/laozi。',
       94, 1, NOW(), 1, NOW()
WHERE NOT EXISTS (SELECT 1 FROM `ai_model_config` WHERE `id` = 'LLM_LvragLaozi');

INSERT INTO `ai_model_config`
    (`id`, `model_type`, `model_code`, `model_name`, `is_default`, `is_enabled`, `config_json`, `doc_link`, `remark`, `sort`, `creator`, `create_date`, `updater`, `update_date`)
SELECT 'LLM_LvragZhuangzi', 'LLM', 'lvrag', 'LVRAG 庄子', 0, 1,
       '{"type": "lvrag", "persona": "zhuangzi", "bundle_dir": "/opt/lvrag/zhanguo", "model_name": "mimo-v2.6", "base_url": "http://172.17.0.1:11434", "api_key": "ollama", "reasoning_effort": "none"}',
       NULL,
       'LVRAG 庄子人格：史实问题依据审核过的《史记》和《庄子》条目回答；与庄子相关但查不到的问题不交给大模型；其余交给 mimo。人格包需挂载到 /opt/lvrag/zhanguo/zhuangzi。',
       95, 1, NOW(), 1, NOW()
WHERE NOT EXISTS (SELECT 1 FROM `ai_model_config` WHERE `id` = 'LLM_LvragZhuangzi');

INSERT INTO `ai_model_config`
    (`id`, `model_type`, `model_code`, `model_name`, `is_default`, `is_enabled`, `config_json`, `doc_link`, `remark`, `sort`, `creator`, `create_date`, `updater`, `update_date`)
SELECT 'LLM_LvragMengzi', 'LLM', 'lvrag', 'LVRAG 孟子', 0, 1,
       '{"type": "lvrag", "persona": "mengzi", "bundle_dir": "/opt/lvrag/zhanguo", "model_name": "mimo-v2.6", "base_url": "http://172.17.0.1:11434", "api_key": "ollama", "reasoning_effort": "none"}',
       NULL,
       'LVRAG 孟子人格：史实问题依据审核过的《史记·孟子荀卿列传》和《孟子》条目回答；与孟子相关但查不到的问题不交给大模型；其余交给 mimo。人格包需挂载到 /opt/lvrag/zhanguo/mengzi。',
       96, 1, NOW(), 1, NOW()
WHERE NOT EXISTS (SELECT 1 FROM `ai_model_config` WHERE `id` = 'LLM_LvragMengzi');

INSERT INTO `ai_model_config`
    (`id`, `model_type`, `model_code`, `model_name`, `is_default`, `is_enabled`, `config_json`, `doc_link`, `remark`, `sort`, `creator`, `create_date`, `updater`, `update_date`)
SELECT 'LLM_LvragLibai', 'LLM', 'lvrag', 'LVRAG 李白', 0, 1,
       '{"type": "lvrag", "persona": "libai", "bundle_dir": "/opt/lvrag/tangshi", "model_name": "mimo-v2.6", "base_url": "http://172.17.0.1:11434", "api_key": "ollama", "reasoning_effort": "none"}',
       NULL,
       'LVRAG 李白人格：史实问题依据审核过的新旧《唐书》和李白诗条目回答；与李白相关但查不到的问题不交给大模型；其余交给 mimo。人格包需挂载到 /opt/lvrag/tangshi/libai。',
       97, 1, NOW(), 1, NOW()
WHERE NOT EXISTS (SELECT 1 FROM `ai_model_config` WHERE `id` = 'LLM_LvragLibai');

INSERT INTO `ai_model_config`
    (`id`, `model_type`, `model_code`, `model_name`, `is_default`, `is_enabled`, `config_json`, `doc_link`, `remark`, `sort`, `creator`, `create_date`, `updater`, `update_date`)
SELECT 'LLM_LvragDufu', 'LLM', 'lvrag', 'LVRAG 杜甫', 0, 1,
       '{"type": "lvrag", "persona": "dufu", "bundle_dir": "/opt/lvrag/tangshi", "model_name": "mimo-v2.6", "base_url": "http://172.17.0.1:11434", "api_key": "ollama", "reasoning_effort": "none"}',
       NULL,
       'LVRAG 杜甫人格：史实问题依据审核过的新旧《唐书》和杜甫诗条目回答；与杜甫相关但查不到的问题不交给大模型；其余交给 mimo。人格包需挂载到 /opt/lvrag/tangshi/dufu。',
       98, 1, NOW(), 1, NOW()
WHERE NOT EXISTS (SELECT 1 FROM `ai_model_config` WHERE `id` = 'LLM_LvragDufu');

INSERT INTO `ai_model_config`
    (`id`, `model_type`, `model_code`, `model_name`, `is_default`, `is_enabled`, `config_json`, `doc_link`, `remark`, `sort`, `creator`, `create_date`, `updater`, `update_date`)
SELECT 'LLM_LvragBaijuyi', 'LLM', 'lvrag', 'LVRAG 白居易', 0, 1,
       '{"type": "lvrag", "persona": "baijuyi", "bundle_dir": "/opt/lvrag/tangshi", "model_name": "mimo-v2.6", "base_url": "http://172.17.0.1:11434", "api_key": "ollama", "reasoning_effort": "none"}',
       NULL,
       'LVRAG 白居易人格：史实问题依据审核过的新旧《唐书》和白居易诗条目回答；与白居易相关但查不到的问题不交给大模型；其余交给 mimo。人格包需挂载到 /opt/lvrag/tangshi/baijuyi。',
       99, 1, NOW(), 1, NOW()
WHERE NOT EXISTS (SELECT 1 FROM `ai_model_config` WHERE `id` = 'LLM_LvragBaijuyi');

INSERT INTO `ai_model_config`
    (`id`, `model_type`, `model_code`, `model_name`, `is_default`, `is_enabled`, `config_json`, `doc_link`, `remark`, `sort`, `creator`, `create_date`, `updater`, `update_date`)
SELECT 'LLM_LvragLishangyin', 'LLM', 'lvrag', 'LVRAG 李商隐', 0, 1,
       '{"type": "lvrag", "persona": "lishangyin", "bundle_dir": "/opt/lvrag/tangshi", "model_name": "mimo-v2.6", "base_url": "http://172.17.0.1:11434", "api_key": "ollama", "reasoning_effort": "none"}',
       NULL,
       'LVRAG 李商隐人格：史实问题依据审核过的新旧《唐书》和李商隐诗条目回答；与李商隐相关但查不到的问题不交给大模型；其余交给 mimo。人格包需挂载到 /opt/lvrag/tangshi/lishangyin。',
       100, 1, NOW(), 1, NOW()
WHERE NOT EXISTS (SELECT 1 FROM `ai_model_config` WHERE `id` = 'LLM_LvragLishangyin');

INSERT INTO `ai_model_config`
    (`id`, `model_type`, `model_code`, `model_name`, `is_default`, `is_enabled`, `config_json`, `doc_link`, `remark`, `sort`, `creator`, `create_date`, `updater`, `update_date`)
SELECT 'LLM_LvragDumu', 'LLM', 'lvrag', 'LVRAG 杜牧', 0, 1,
       '{"type": "lvrag", "persona": "dumu", "bundle_dir": "/opt/lvrag/tangshi", "model_name": "mimo-v2.6", "base_url": "http://172.17.0.1:11434", "api_key": "ollama", "reasoning_effort": "none"}',
       NULL,
       'LVRAG 杜牧人格：史实问题依据审核过的新旧《唐书》和杜牧诗文条目回答；与杜牧相关但查不到的问题不交给大模型；其余交给 mimo。人格包需挂载到 /opt/lvrag/tangshi/dumu。',
       101, 1, NOW(), 1, NOW()
WHERE NOT EXISTS (SELECT 1 FROM `ai_model_config` WHERE `id` = 'LLM_LvragDumu');

INSERT INTO `ai_model_config`
    (`id`, `model_type`, `model_code`, `model_name`, `is_default`, `is_enabled`, `config_json`, `doc_link`, `remark`, `sort`, `creator`, `create_date`, `updater`, `update_date`)
SELECT 'LLM_LvragSushi', 'LLM', 'lvrag', 'LVRAG 苏东坡', 0, 1,
       '{"type": "lvrag", "persona": "sushi", "bundle_dir": "/opt/lvrag/songci", "model_name": "mimo-v2.6", "base_url": "http://172.17.0.1:11434", "api_key": "ollama", "reasoning_effort": "none"}',
       NULL,
       'LVRAG 苏东坡人格：史实问题依据审核过的《宋史·苏轼传》和苏轼诗词文条目回答；与苏东坡相关但查不到的问题不交给大模型；其余交给 mimo。人格包需挂载到 /opt/lvrag/songci/sushi。',
       102, 1, NOW(), 1, NOW()
WHERE NOT EXISTS (SELECT 1 FROM `ai_model_config` WHERE `id` = 'LLM_LvragSushi');

INSERT INTO `ai_model_config`
    (`id`, `model_type`, `model_code`, `model_name`, `is_default`, `is_enabled`, `config_json`, `doc_link`, `remark`, `sort`, `creator`, `create_date`, `updater`, `update_date`)
SELECT 'LLM_LvragLiqingzhao', 'LLM', 'lvrag', 'LVRAG 李清照', 0, 1,
       '{"type": "lvrag", "persona": "liqingzhao", "bundle_dir": "/opt/lvrag/songci", "model_name": "mimo-v2.6", "base_url": "http://172.17.0.1:11434", "api_key": "ollama", "reasoning_effort": "none"}',
       NULL,
       'LVRAG 李清照人格：史实问题依据审核过的《宋史》、《金石录后序》和李清照词条目回答；与李清照相关但查不到的问题不交给大模型；其余交给 mimo。人格包需挂载到 /opt/lvrag/songci/liqingzhao。',
       103, 1, NOW(), 1, NOW()
WHERE NOT EXISTS (SELECT 1 FROM `ai_model_config` WHERE `id` = 'LLM_LvragLiqingzhao');

UPDATE `ai_model_config`
   SET `config_json` = JSON_SET(`config_json`, '$.bundle_dir', '/opt/lvrag/three-kingdoms'),
       `remark` = REPLACE(`remark`, '/opt/lvrag/', '/opt/lvrag/three-kingdoms/'), `update_date` = NOW()
 WHERE `id` IN ('LLM_LvragGuangong', 'LLM_LvragZhugeliang')
   AND JSON_UNQUOTE(JSON_EXTRACT(`config_json`, '$.bundle_dir')) = '/opt/lvrag';
