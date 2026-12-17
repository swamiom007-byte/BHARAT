import json
import os
import unittest
from unittest.mock import AsyncMock, patch

from fastapi import HTTPException

from app.api.v1.routes import creative


class CreativeRoutesTests(unittest.IsolatedAsyncioTestCase):
    async def test_generation_is_disabled_by_default(self) -> None:
        body = creative.PromptAssistRequest(
            prompt="A rainy street at sunset",
            creation_type="video",
        )
        with patch.dict(os.environ, {}, clear=True):
            with self.assertRaises(HTTPException) as raised:
                await creative.prompt_assist(body)

        self.assertEqual(raised.exception.status_code, 503)

    async def test_prompt_assist_extracts_model_text(self) -> None:
        body = creative.PromptAssistRequest(
            prompt="A rainy street at sunset",
            creation_type="video",
            language="en",
        )
        provider_response = json.dumps({
            "output": [{
                "content": [
                    {"type": "output_text", "text": "A cinematic monsoon street at dusk."}
                ]
            }]
        }).encode()
        with (
            patch.dict(os.environ, {"BHARAT_AI_ENABLE_GENERATION": "true"}),
            patch.object(creative, "_request_openai", new=AsyncMock(return_value=provider_response)) as request,
        ):
            result = await creative.prompt_assist(body)

        self.assertEqual(result.improved_prompt, "A cinematic monsoon street at dusk.")
        self.assertEqual(result.model, "gpt-4o-mini")
        self.assertEqual(request.await_args.args[0], "responses")

    async def test_voice_returns_mp3_audio(self) -> None:
        body = creative.VoiceRequest(text="Hello from Bharat AI.")
        with (
            patch.dict(os.environ, {"BHARAT_AI_ENABLE_GENERATION": "true"}),
            patch.object(
                creative,
                "_request_openai",
                new=AsyncMock(return_value=b"fake-mp3-bytes"),
            ) as request,
        ):
            result = await creative.generate_voice(body)

        self.assertEqual(result.media_type, "audio/mpeg")
        self.assertEqual(result.body, b"fake-mp3-bytes")
        self.assertEqual(request.await_args.args[0], "audio/speech")


if __name__ == "__main__":
    unittest.main()
