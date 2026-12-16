"""LVRAG LLM provider: one persona per model config, routed per turn.

  story       -> read the approved long version verbatim (no LLM)
  evidence    -> reviewed evidence + inner Ollama model, short answer, no tools  (RAG)
  miss        -> fixed in-character reply + story suggestion (no LLM; on-topic but no evidence)
  unavailable -> release failed verification: fixed reply for on-topic questions (fail closed)
  general     -> inner Ollama model with tools and a guard prompt

Model config keys (智控台): persona, bundle_dir (default /opt/lvrag; era folders such as
/opt/lvrag/chunqiu since 2026-12-15), model_name, base_url,
reasoning_effort (as for type ollama).  The persona comes from the agent's model config, which
the manager binds to the device; nothing is derived from request headers.
"""
import json
from pathlib import Path

from config.logger import setup_logging
from core.providers.llm.base import LLMProviderBase
from core.providers.llm.ollama.ollama import LLMProvider as OllamaProvider
from core.providers.llm.lvrag.lvrag_core import Persona, build_user_turn

TAG = __name__
logger = setup_logging()


def _user_text(message):
    """xiaozhi sends either plain text or {"speaker": ..., "content": ...} JSON."""
    content = message.get('content') if isinstance(message, dict) else getattr(message, 'content', None)
    if not isinstance(content, str):
        return ''
    s = content.strip()
    if s.startswith('{') and s.endswith('}'):
        try:
            parsed = json.loads(s)
            if isinstance(parsed, dict) and isinstance(parsed.get('content'), str):
                return parsed['content'].strip()
        except (json.JSONDecodeError, TypeError, ValueError):
            pass
    return s


def _paragraphs(text):
    for part in text.split('\n'):
        if part.strip():
            yield part.strip() + '\n'


class LLMProvider(LLMProviderBase):
    def __init__(self, config):
        persona_id = str(config.get('persona') or '').strip()
        if not persona_id:
            raise ValueError('LVRAG: model config needs "persona"')
        bundle_root = Path(str(config.get('bundle_dir') or '/opt/lvrag'))
        self.persona = Persona(bundle_root / persona_id)
        if self.persona.id != persona_id:
            raise ValueError('LVRAG: bundle persona mismatch')
        if self.persona.release_error:
            logger.bind(tag=TAG).error(f'LVRAG {persona_id}: release unavailable, failing closed: '
                                       f'{self.persona.release_error}')
        self.inner = OllamaProvider(config)
        rt = self.persona.runtime
        self.b2 = rt.get('b2', {})
        self.c = rt.get('c', {})
        logger.bind(tag=TAG).info(
            f'LVRAG {persona_id}: records={len(self.persona.release[1]) if self.persona.release else 0} '
            f'stories={[s["event_id"] for s in self.persona.stories]}')

    # ---------- streaming helpers ----------
    def _stream(self, messages, tools=None, **params):
        body = dict(self.inner.extra_body)
        kwargs = dict(model=self.inner.model_name, messages=messages, stream=True, extra_body=body)
        for k in ('max_tokens', 'temperature', 'presence_penalty', 'frequency_penalty'):
            if params.get(k) is not None:
                kwargs[k] = params[k]
        if tools:
            kwargs['tools'] = tools
        stream = self.inner.client.chat.completions.create(**kwargs)
        in_think = False
        try:
            for chunk in stream:
                delta = chunk.choices[0].delta if getattr(chunk, 'choices', None) else None
                if delta is None:
                    continue
                tool_calls = getattr(delta, 'tool_calls', None)
                if tool_calls:
                    yield None, tool_calls
                    continue
                text = getattr(delta, 'content', None) or ''
                if '<think>' in text:
                    in_think, text = True, text.split('<think>', 1)[0]
                if '</think>' in text:
                    in_think, text = False, text.split('</think>', 1)[1]
                if text and not in_think:
                    yield text, None
        finally:
            stream.close()

    @staticmethod
    def _as_dicts(dialogue):
        return [dict(m) if isinstance(m, dict) else {'role': m.role, 'content': m.content} for m in dialogue]

    @classmethod
    def _with_system(cls, dialogue, extra):
        """Insert a per-turn system note right before the last user message."""
        msgs = cls._as_dicts(dialogue)
        idx = max((i for i, m in enumerate(msgs) if m.get('role') == 'user'), default=len(msgs))
        msgs.insert(idx, {'role': 'system', 'content': extra})
        return msgs

    # ---------- router ----------
    def _route(self, session_id, dialogue, functions):
        last = dialogue[-1] if dialogue else {}
        role = last.get('role') if isinstance(last, dict) else getattr(last, 'role', None)
        if role != 'user':
            # Second pass after a tool call (weather etc.): stay in the general path.
            yield from self._stream(dialogue, tools=functions, **self.c)
            return
        q = self.persona.normalize(_user_text(last))
        route, payload = self.persona.decide(session_id, q)
        logger.bind(tag=TAG).info(f'LVRAG route={route} q={q[:40]}')
        if route == 'story':
            for p in _paragraphs(payload['long']):
                yield p, None
        elif route == 'no_story':
            yield self.persona.runtime['no_story_reply'], None
        elif route == 'miss':
            yield self.persona.miss_reply(session_id), None
        elif route == 'unavailable':
            yield self.persona.runtime['unavailable_reply'], None
        elif route == 'evidence':
            turn = build_user_turn(self.persona.display_name, self.persona.self_name, self.persona.release[1],
                                   payload['evidence'], q, self.persona.evidence_label)
            msgs = self._as_dicts(dialogue)
            msgs[-1] = {'role': 'user', 'content': turn}
            yield from self._stream(msgs, tools=None, **self.b2)
        else:
            guard = self.persona.runtime.get('c_guard')
            msgs = self._with_system(dialogue, guard) if guard else dialogue
            yield from self._stream(msgs, tools=functions, **self.c)

    def response_no_stream(self, system_prompt, user_prompt, **kwargs):
        # Internal tasks (memory summaries, intent, titles) are not user turns: no persona routing.
        return self.inner.response_no_stream(system_prompt, user_prompt, **kwargs)

    def response(self, session_id, dialogue, **kwargs):
        for text, _ in self._route(session_id, dialogue, None):
            if text:
                yield text

    def response_with_functions(self, session_id, dialogue, functions=None):
        yield from self._route(session_id, dialogue, functions)
