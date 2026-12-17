import asyncio
import json
import os
import urllib.error
import urllib.request
from typing import Literal

from fastapi import APIRouter, HTTPException, Response
from pydantic import BaseModel, Field

router = APIRouter(prefix="/creative")


def _ensure_generation_enabled() -> None:
    if os.getenv("BHARAT_AI_ENABLE_GENERATION", "").lower() != "true":
        raise HTTPException(
            status_code=503,
            detail="AI generation is disabled. Configure the backend before enabling it.",
        )


class PromptAssistRequest(BaseModel):
    prompt: str = Field(min_length=8, max_length=1500)
    creation_type: Literal["video", "music", "voice"]
    language: Literal["en", "hi"] = "en"


class PromptAssistResponse(BaseModel):
    improved_prompt: str
    model: str


class VoiceRequest(BaseModel):
    text: str = Field(min_length=1, max_length=3000)
    voice: Literal["alloy", "echo", "fable", "onyx", "nova", "shimmer"] = "alloy"


def _openai_request(path: str, payload: dict) -> bytes:
    api_key = os.getenv("OPENAI_API_KEY")
    if not api_key:
        raise HTTPException(
            status_code=503,
            detail="AI is not configured. Set OPENAI_API_KEY on the backend.",
        )

    request = urllib.request.Request(
        f"https://api.openai.com/v1/{path}",
        data=json.dumps(payload).encode("utf-8"),
        headers={
            "Authorization": f"Bearer {api_key}",
            "Content-Type": "application/json",
        },
        method="POST",
    )
    try:
        with urllib.request.urlopen(request, timeout=90) as result:
            return result.read()
    except urllib.error.HTTPError as error:
        if error.code == 401:
            detail = "OpenAI rejected the backend API key. Check OPENAI_API_KEY."
        elif error.code == 429:
            detail = "OpenAI rate limit or usage quota reached. Check the API account."
        else:
            detail = f"OpenAI request failed (HTTP {error.code})."
        raise HTTPException(status_code=502, detail=detail) from error
    except (TimeoutError, urllib.error.URLError) as error:
        raise HTTPException(
            status_code=504,
            detail="OpenAI could not be reached before the request timed out.",
        ) from error


async def _request_openai(path: str, payload: dict) -> bytes:
    return await asyncio.to_thread(_openai_request, path, payload)


@router.post("/prompt-assist", response_model=PromptAssistResponse)
async def prompt_assist(body: PromptAssistRequest) -> PromptAssistResponse:
    _ensure_generation_enabled()
    model = os.getenv("OPENAI_TEXT_MODEL", "gpt-4o-mini")
    kind = {
        "video": "cinematic video",
        "music": "original music composition",
        "voice": "voiceover script",
    }[body.creation_type]
    language_name = "Hindi" if body.language == "hi" else "English"
    payload = {
        "model": model,
        "instructions": (
            f"Improve the user's idea into a clear, specific {kind} brief in "
            f"{language_name}. Preserve the user's intent. Add useful sensory "
            "details and practical creative direction. For video, include scene "
            "and camera details; for music, mood, tempo, and instruments; for "
            "voice, a natural spoken script. Keep the result under 180 words. "
            "Return only the improved result. Do not imitate a living artist or "
            "copy existing copyrighted lyrics or scripts."
        ),
        "input": body.prompt.strip(),
        "max_output_tokens": 400,
    }
    response_bytes = await _request_openai("responses", payload)
    try:
        response_data = json.loads(response_bytes)
        improved_prompt = "\n".join(
            content["text"]
            for item in response_data.get("output", [])
            for content in item.get("content", [])
            if content.get("type") == "output_text" and content.get("text")
        ).strip()
    except (json.JSONDecodeError, TypeError, KeyError) as error:
        raise HTTPException(
            status_code=502,
            detail="OpenAI returned an invalid prompt response.",
        ) from error
    if not improved_prompt:
        raise HTTPException(
            status_code=502,
            detail="OpenAI returned an empty prompt response.",
        )
    return PromptAssistResponse(improved_prompt=improved_prompt, model=model)


@router.post("/voice")
async def generate_voice(body: VoiceRequest) -> Response:
    _ensure_generation_enabled()
    response_bytes = await _request_openai(
        "audio/speech",
        {
            "model": os.getenv("OPENAI_TTS_MODEL", "tts-1"),
            "input": body.text.strip(),
            "voice": body.voice,
            "response_format": "mp3",
        },
    )
    return Response(
        content=response_bytes,
        media_type="audio/mpeg",
        headers={"Cache-Control": "no-store"},
    )
