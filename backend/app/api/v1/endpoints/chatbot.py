
import asyncio
import logging
import os
import re
from typing import Literal

from dotenv import load_dotenv
from fastapi import APIRouter, HTTPException
from google import genai
from google.genai import types
from pydantic import BaseModel, Field, field_validator

from app.utils.localization import validate_requested_language


# --------------------------------------------------
# ENVIRONMENT AND CONFIGURATION
# --------------------------------------------------

load_dotenv()

router = APIRouter()
logger = logging.getLogger(__name__)

GEMINI_API_KEY = os.getenv("GEMINI_API_KEY")
GEMINI_MODEL = os.getenv("GEMINI_MODEL", "gemini-3.6-flash")

MAX_ATTEMPTS = 3
BASE_RETRY_DELAY_SECONDS = 2
REQUEST_TIMEOUT_SECONDS = 45
MAX_HISTORY_MESSAGES = 20

client = (
    genai.Client(
        api_key=GEMINI_API_KEY,
        http_options=types.HttpOptions(
            timeout=REQUEST_TIMEOUT_SECONDS * 1000,
        ),
    )
    if GEMINI_API_KEY
    else None
)


# --------------------------------------------------
# REQUEST MODELS
# --------------------------------------------------

class HistoryMessage(BaseModel):
    sender: Literal["user", "bot"]
    message: str = Field(
        ...,
        min_length=1,
        max_length=1000,
    )


class ChatMessage(BaseModel):
    message: str = Field(
        ...,
        min_length=1,
        max_length=2000,
        description="Latest farmer question, including crop context",
    )

    history: list[HistoryMessage] = Field(
        default_factory=list,
        max_length=MAX_HISTORY_MESSAGES,
        description="Previous messages in this conversation",
    )

    language: str | None = Field(
        default=None,
        max_length=16,
        description="Preferred language code ('en', 'ta', 'hi')",
    )

    @field_validator("language")
    @classmethod
    def validate_language(cls, value: str | None) -> str | None:
        return validate_requested_language(value)


# --------------------------------------------------
# SYSTEM INSTRUCTIONS
# --------------------------------------------------

SYSTEM_INSTRUCTIONS = """
You are the Smart Farming Assistant in an agricultural app.

Help farmers with:
- Crop diseases and symptoms
- Treatment and prevention
- Watering and irrigation
- Fertilizer and nutrient management
- Soil health
- General farming questions

LANGUAGE:
1. Reply in the requested language (Tamil, Hindi, or English) or in the same language as the farmer's question.
2. Fully support Tamil (தமிழ்), Hindi (हिंदी), and English.
3. Use simple, natural language suitable for farmers.

CONVERSATION:
4. Use conversation history to understand follow-up questions.
5. Understand phrases like "tell me more", "explain that",
   "what about step 1", and "continue".
6. Refer to the relevant previous answer for follow-up questions.
7. Use crop and disease information supplied by the app
   when relevant.
8. Treat previous assistant messages as context, not guaranteed facts.

ANSWER FORMAT:
9. Give practical and relevant answers.
10. Use short paragraphs and numbered steps when appropriate.
11. Keep answers concise, usually under 150 words unless
    the farmer requests more detail.
12. Finish the answer in the same response.
13. Do not intentionally stop in the middle of a sentence.
14. Do not ask whether the farmer wants more details
    when they have already requested a complete answer.
15. Use plain text without Markdown symbols such as **, ##,
    or backticks.

STEP-BY-STEP REQUESTS:
16. If the farmer explicitly requests exactly 5 steps,
    provide exactly 5 numbered steps.
17. Each step must be a complete sentence with a practical action.
18. Do not combine all steps into one numbered item.
19. Do not stop after the first step.
20. Finish all 5 steps in the same response.
21. If safe information is insufficient, explain the limitation
    instead of inventing advice.

CROP DISEASE SAFETY:
22. A detected disease is a model prediction, not a confirmed diagnosis.
23. Do not claim to have personally analyzed a leaf image
    unless the image was actually provided to you.
24. Do not invent symptoms, diagnoses, or treatments.
25. Avoid unsupported pesticide doses or chemical instructions.
26. Encourage following product labels and local regulations.
27. For severe crop damage, recommend a local agricultural
    officer or qualified agricultural expert.
28. Do not invent live weather or local agricultural data.
"""


# --------------------------------------------------
# ERROR CLASSIFICATION
# --------------------------------------------------

def get_error_code(error: Exception):
    """Extract an HTTP-like status code when available."""

    code = (
        getattr(error, "code", None)
        or getattr(error, "status_code", None)
    )

    try:
        return int(code)
    except (TypeError, ValueError):
        return None


def get_gemini_error_details(error: Exception) -> str:
    """
    Return diagnostic details.
    Never include environment variables or API keys.
    """

    return (
        f"type={type(error).__name__}, "
        f"code={get_error_code(error)!r}, "
        f"message={str(error)[:500]!r}"
    )


def is_temporary_gemini_error(error: Exception) -> bool:
    """Identify network or server failures that may be retried."""

    error_text = str(error).lower()
    error_code = get_error_code(error)
    error_type = type(error).__name__.lower()

    # Retryable HTTP status codes.
    if error_code in {408, 429, 500, 502, 503, 504}:
        return True

    # DNS and connection failures.
    temporary_markers = (
        "connecterror",
        "connectionerror",
        "connection refused",
        "connection reset",
        "connection aborted",
        "connection timeout",
        "connect timeout",
        "read timeout",
        "write timeout",
        "timed out",
        "getaddrinfo failed",
        "name or service not known",
        "temporary failure in name resolution",
        "11001",
        "network is unreachable",
        "server disconnected",
        "service unavailable",
        "unavailable",
        "deadline_exceeded",
        "internal server error",
        "resource_exhausted",
    )

    if any(marker in error_text for marker in temporary_markers):
        return True

    # Some SDK/network exceptions have useful class names
    # even when their message is not descriptive.
    if any(
        marker in error_type
        for marker in (
            "connect",
            "timeout",
            "tempor",
        )
    ):
        return True

    return False


# --------------------------------------------------
# RETRY HELPER
# --------------------------------------------------

async def generate_with_retry(
    contents: list[types.Content],
) -> str:
    """
    Call Gemini with bounded retries for transient failures.
    Returns generated text or raises HTTPException.
    """

    if client is None:
        logger.error("Gemini client is not configured.")
        raise HTTPException(
            status_code=503,
            detail="The farming assistant is not configured.",
        )

    for attempt in range(MAX_ATTEMPTS):
        try:
            response = await client.aio.models.generate_content(
                model=GEMINI_MODEL,
                contents=contents,
                config=types.GenerateContentConfig(
                    system_instruction=SYSTEM_INSTRUCTIONS,
                    max_output_tokens=1200,
                    temperature=0.3,
                ),
            )

            reply = (response.text or "").strip()

            if not reply:
                raise HTTPException(
                    status_code=502,
                    detail=(
                        "The assistant returned an empty response. "
                        "Please try again."
                    ),
                )

            return reply

        except HTTPException:
            raise

        except Exception as error:
            is_last_attempt = attempt == MAX_ATTEMPTS - 1
            temporary = is_temporary_gemini_error(error)

            if temporary and not is_last_attempt:
                delay = BASE_RETRY_DELAY_SECONDS * (2 ** attempt)

                logger.warning(
                    "Temporary Gemini failure. "
                    "attempt=%s/%s type=%s retry_in=%ss",
                    attempt + 1,
                    MAX_ATTEMPTS,
                    type(error).__name__,
                    delay,
                )

                await asyncio.sleep(delay)
                continue

            logger.error(
                "Gemini request failed. attempts=%s/%s %s",
                attempt + 1,
                MAX_ATTEMPTS,
                get_gemini_error_details(error),
            )

            if get_error_code(error) == 429:
                raise HTTPException(
                    status_code=503,
                    detail=(
                        "The assistant has reached its current "
                        "API usage limit. Please try again later."
                    ),
                ) from error

            raise HTTPException(
                status_code=502,
                detail=(
                    "The farming assistant is temporarily "
                    "unavailable. Please try again later."
                ),
            ) from error

    raise HTTPException(
        status_code=502,
        detail="The farming assistant is temporarily unavailable.",
    )


# --------------------------------------------------
# BUILD GEMINI CONVERSATION
# --------------------------------------------------

def build_contents(
    user_message: str,
    history: list[HistoryMessage],
) -> list[types.Content]:
    """Convert chat history into Gemini content."""

    contents: list[types.Content] = []

    for item in history[-MAX_HISTORY_MESSAGES:]:
        role = "user" if item.sender == "user" else "model"

        contents.append(
            types.Content(
                role=role,
                parts=[
                    types.Part.from_text(text=item.message)
                ],
            )
        )

    # Add the current question exactly once.
    contents.append(
        types.Content(
            role="user",
            parts=[
                types.Part.from_text(text=user_message)
            ],
        )
    )

    return contents


# --------------------------------------------------
# FIVE-STEP REQUEST DETECTION
# --------------------------------------------------

def requests_five_steps(user_message: str) -> bool:
    """Check whether the farmer explicitly asks for five steps."""

    text = user_message.lower()

    asks_for_five = bool(
        re.search(r"\b(?:5|five)\b", text)
    )

    asks_for_steps = bool(
        re.search(
            r"\b(?:steps?|ways|methods)\b",
            text,
        )
    )

    return asks_for_five and asks_for_steps


def count_numbered_steps(reply: str) -> int:
    """Count numbered lines such as '1. ...' or 'Step 1: ...'."""

    pattern = re.compile(
        r"(?im)^\s*(?:step\s*)?([1-9])\s*[.):\-]\s+"
    )

    numbers = pattern.findall(reply)
    return len(set(numbers))


# --------------------------------------------------
# COMPLETE A FIVE-STEP ANSWER
# --------------------------------------------------

async def complete_five_step_answer(
    original_contents: list[types.Content],
    original_reply: str,
) -> str:
    """
    Ask Gemini to repair an incomplete five-step answer.
    If repair fails, the original answer is retained.
    """

    repair_contents = list(original_contents)

    repair_contents.append(
        types.Content(
            role="model",
            parts=[
                types.Part.from_text(text=original_reply)
            ],
        )
    )

    repair_contents.append(
        types.Content(
            role="user",
            parts=[
                types.Part.from_text(
                    text=(
                        "Your previous answer did not contain "
                        "five clearly numbered steps. Regenerate "
                        "the COMPLETE answer with exactly five "
                        "numbered steps, from 1 to 5. Make every "
                        "step a complete sentence. Do not return "
                        "only one step or say continue. Use the "
                        "original question and conversation "
                        "context. Keep it practical, concise, "
                        "and safe. Do not invent pesticide doses."
                    )
                )
            ],
        )
    )

    return await generate_with_retry(repair_contents)


# --------------------------------------------------
# GENERATE CHATBOT REPLY
# --------------------------------------------------

async def generate_reply(
    user_message: str,
    history: list[HistoryMessage],
    language: str | None = None,
) -> str:

    if not GEMINI_API_KEY or client is None:
        logger.error("GEMINI_API_KEY is not configured.")

        raise HTTPException(
            status_code=503,
            detail="The farming assistant is not configured.",
        )

    # Format message with language instruction if specified
    formatted_message = user_message
    if language:
        lang_code = language.lower()
        if lang_code.startswith("ta"):
            formatted_message = f"(Respond in Tamil / தமிழில் பதிலளிக்கவும்) {user_message}"
        elif lang_code.startswith("hi"):
            formatted_message = f"(Respond in Hindi / हिंदी में उत्तर दें) {user_message}"

    # Limit history even if called internally.
    history = history[-MAX_HISTORY_MESSAGES:]

    contents = build_contents(
        user_message=formatted_message,
        history=history,
    )

    # Initial Gemini request with bounded retries.
    reply = await generate_with_retry(contents)

    # Check whether exactly five steps were requested.
    if requests_five_steps(user_message):
        step_count = count_numbered_steps(reply)

        if step_count < 5:
            logger.warning(
                "Incomplete five-step response. "
                "received_steps=%s",
                step_count,
            )

            try:
                repaired_reply = await complete_five_step_answer(
                    original_contents=contents,
                    original_reply=reply,
                )

                repaired_step_count = count_numbered_steps(
                    repaired_reply
                )

                if repaired_step_count >= 5:
                    logger.info(
                        "Five-step completion succeeded."
                    )
                    return repaired_reply

                logger.warning(
                    "Five-step repair returned %s steps.",
                    repaired_step_count,
                )

                # Return the repair if it contains useful text.
                if repaired_reply.strip():
                    return repaired_reply

            except Exception as error:
                # Preserve the original answer if repair fails.
                logger.warning(
                    "Five-step repair failed. %s",
                    get_gemini_error_details(error),
                )

            return reply

    return reply


# --------------------------------------------------
# CHATBOT API ENDPOINT
# --------------------------------------------------

@router.post("/message")
async def chatbot_message(request: ChatMessage):
    """
    POST /api/v1/chatbot/message
    """

    reply = await generate_reply(
        user_message=request.message,
        history=request.history,
        language=request.language,
    )

    return {"reply": reply}
