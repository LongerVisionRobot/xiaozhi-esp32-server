"""Little Elephant local TTS: Kokoro-82M behind an OpenAI-style /v1/audio/speech.

Runs fully offline from weights mounted at /models (HF_HUB_OFFLINE=1).
Chinese voices (zf_*, zm_*) use Kokoro-82M-v1.1-zh; English voices use Kokoro-82M.
"""
import io
import os
import threading
from pathlib import Path

import numpy as np
import soundfile as sf
import torch
from fastapi import FastAPI, HTTPException
from fastapi.responses import Response
from kokoro import KModel, KPipeline
from pydantic import BaseModel

MODELS = Path(os.environ.get("KOKORO_MODELS", "/models"))
SAMPLE_RATE = 24000
torch.set_num_threads(int(os.environ.get("KOKORO_THREADS", "4")))

_lock = threading.Lock()
_pipelines: dict[str, KPipeline] = {}


def _model_dir(voice: str) -> Path:
    return MODELS / ("Kokoro-82M-v1.1-zh" if voice[:1] == "z" else "Kokoro-82M")


def _pipeline(voice: str) -> KPipeline:
    lang = voice[:1]  # z = Mandarin, a = US English, b = UK English
    if lang not in ("z", "a", "b"):
        raise HTTPException(400, f"unsupported voice {voice!r}")
    if lang not in _pipelines:
        d = _model_dir(voice)
        weights = next(d.glob("kokoro-v1_*.pth"))
        model = KModel(repo_id="hexgrad/" + d.name, config=str(d / "config.json"),
                       model=str(weights)).eval()
        _pipelines[lang] = KPipeline(lang_code=lang, repo_id="hexgrad/" + d.name, model=model)
    return _pipelines[lang]


class SpeechRequest(BaseModel):
    input: str
    voice: str = "zf_001"
    speed: float = 1.0
    response_format: str = "wav"


app = FastAPI(title="littlelephant-kokoro")


@app.get("/health")
def health():
    return {"ok": True, "loaded": sorted(_pipelines)}


@app.get("/v1/voices")
def voices():
    out = {}
    for name in ("Kokoro-82M", "Kokoro-82M-v1.1-zh"):
        out[name] = sorted(p.stem for p in (MODELS / name / "voices").glob("*.pt"))
    return out


@app.post("/v1/audio/speech")
def speech(req: SpeechRequest):
    text = req.input.strip()
    if not text:
        raise HTTPException(400, "empty input")
    voice_file = _model_dir(req.voice) / "voices" / f"{req.voice}.pt"
    if not voice_file.is_file():
        raise HTTPException(404, f"voice {req.voice!r} not found")
    with _lock:
        pipe = _pipeline(req.voice)
        chunks = [r.audio.numpy() for r in pipe(text, voice=str(voice_file), speed=req.speed)
                  if r.audio is not None]
    if not chunks:
        raise HTTPException(500, "no audio produced")
    buf = io.BytesIO()
    sf.write(buf, np.concatenate(chunks), SAMPLE_RATE, format="WAV", subtype="PCM_16")
    return Response(buf.getvalue(), media_type="audio/wav")
