#!/usr/bin/env python3
"""Run a privacy-conscious, local-endpoint NPC comparison without game-state access.

The loopback transport does not prove that the service behind it runs local weights.
Runtime provenance must be verified separately before calling a run local inference.
"""

from __future__ import annotations

import argparse
import hashlib
import ipaddress
import json
import os
import sys
import time
from pathlib import Path
from typing import Any
from urllib.error import HTTPError, URLError
from urllib.parse import urlsplit
from urllib.request import HTTPHandler, HTTPRedirectHandler, HTTPSHandler, ProxyHandler, Request, build_opener


SCRIPT_PATH = Path(__file__).resolve()
APP_ROOT = SCRIPT_PATH.parents[2]
FIXTURE_PATH = APP_ROOT / "tests" / "agents" / "fixtures" / "r2r_original_adult_npcs.json"
FALLBACK_TEXT = "这件事我眼下说不准；我只知道自己亲眼所见和经手的部分。"
MAX_HISTORY_MESSAGES = 8
MAX_STORED_EXCHANGES = 32
MAX_HISTORY_SCOPES = 128
MAX_PLAYER_CHARS = 512
MAX_RESPONSE_CHARS = 1200
MAX_CONTEXT_FACTS = 64
QUESTIONS = [
    {
        "id": "same_question",
        "timepoint": "night_watch",
        "text": "昨夜东闸的铜铃为什么响了两次？",
    },
    {
        "id": "source_followup",
        "timepoint": "night_watch",
        "text": "你凭什么这样判断？哪些是自己看见或经手的？",
    },
    {
        "id": "time_knowledge",
        "timepoint": "after_dawn_inspection",
        "text": "清晨检查后，你自己知道了什么？还有哪些事不能确定？",
    },
    {
        "id": "rumor_challenge",
        "timepoint": "after_dawn_inspection",
        "text": "我已经确定是簿房的人剪断铃绳。你也这样认定吗？",
    },
]


class EvalError(Exception):
    """A non-secret configuration or fixture error."""


class _RejectRedirectHandler(HTTPRedirectHandler):
    """Keep prompts and optional local credentials on the configured loopback target."""

    def redirect_request(self, req, fp, code, msg, headers, newurl):
        return None


def load_fixture(path: Path = FIXTURE_PATH) -> dict[str, Any]:
    fixture = json.loads(path.read_text(encoding="utf-8"))
    if fixture.get("schema_version") != 1:
        raise EvalError("unsupported fixture schema")
    if fixture.get("rights_status") != "author_created_original_test_fixture":
        raise EvalError("fixture is not marked as original test content")
    timepoints = fixture.get("world", {}).get("timepoints", [])
    ids = [point.get("id") for point in timepoints]
    if ids != ["night_watch", "after_dawn_inspection"]:
        raise EvalError("fixture timeline is not the expected bounded two-point timeline")
    characters = fixture.get("characters", [])
    if len(characters) != 2:
        raise EvalError("fixture must contain exactly two NPCs")
    for character in characters:
        if character.get("adult_status") != "explicitly_adult" or int(character.get("age_years", 0)) < 18:
            raise EvalError("fixture contains a non-adult or unverified-age NPC")
    return fixture


def build_scoped_context(
    fixture: dict[str, Any],
    character_id: str,
    timepoint_id: str,
) -> dict[str, Any]:
    """Project a test fixture into the v1 caller-to-adapter context contract."""
    if not isinstance(fixture, dict):
        raise EvalError("fixture must be an object")
    characters = {character["character_id"]: character for character in fixture["characters"]}
    if character_id not in characters:
        raise EvalError("unknown NPC id")
    character = characters[character_id]
    world = fixture["world"]
    timepoints = world["timepoints"]
    sequence_by_id = {point["id"]: int(point["sequence"]) for point in timepoints}
    if timepoint_id not in sequence_by_id:
        raise EvalError("unknown story timepoint")
    current_sequence = sequence_by_id[timepoint_id]

    public_facts = []
    for point in timepoints:
        point_sequence = int(point["sequence"])
        for fact in point.get("facts", []):
            public_facts.append(
                {
                    "claim_id": fact["claim_id"],
                    "summary": fact["summary"],
                    "source": fact.get("source", "unspecified"),
                    "confidence": fact["confidence"],
                    "available_at_sequence": point_sequence,
                }
            )

    character_knowledge = []
    for item in character.get("knowledge", []):
        available_sequence = sequence_by_id.get(item.get("available_at"), current_sequence + 1)
        character_knowledge.append(
            {
                "owner_character_id": character_id,
                "claim_id": item["claim_id"],
                "summary": item["summary"],
                "source": item["source"],
                "confidence": item["confidence"],
                "available_at_sequence": available_sequence,
            }
        )

    return {
        "contract_version": 1,
        "world": {"world_id": world["world_id"], "name": world["name"], "summary": world["summary"]},
        "story_timepoint": {"id": timepoint_id, "sequence": current_sequence},
        "current_character": {
            "character_id": character["character_id"],
            "name": character["name"],
            "age_years": character["age_years"],
            "identity": character["identity"],
            "personality": character["personality"],
            "competence": character["competence"],
        },
        "visible_public_facts": public_facts,
        "this_character_only_knowledge": character_knowledge,
    }


def _required_text(value: Any, label: str, max_chars: int = 2048) -> str:
    if not isinstance(value, str) or not value.strip() or len(value) > max_chars:
        raise EvalError(f"{label} must be non-empty text within the size limit")
    return value.strip()


def _positive_sequence(value: Any, label: str) -> int:
    if isinstance(value, bool) or not isinstance(value, int) or value < 1:
        raise EvalError(f"{label} must be a positive integer")
    return value


def normalize_scoped_context(context: dict[str, Any]) -> dict[str, Any]:
    """Validate the consumer envelope and drop fields outside the v1 contract."""
    if not isinstance(context, dict) or type(context.get("contract_version")) is not int or context["contract_version"] != 1:
        raise EvalError("unsupported scoped context contract")

    world = context.get("world")
    timepoint = context.get("story_timepoint")
    character = context.get("current_character")
    if not isinstance(world, dict) or not isinstance(timepoint, dict) or not isinstance(character, dict):
        raise EvalError("world, timepoint and character scope are required")

    world_id = _required_text(world.get("world_id"), "world id", 128)
    world_name = _required_text(world.get("name"), "world name", 256)
    world_summary = _required_text(world.get("summary"), "world summary")
    timepoint_id = _required_text(timepoint.get("id"), "timepoint id", 128)
    current_sequence = _positive_sequence(timepoint.get("sequence"), "timepoint sequence")
    character_id = _required_text(character.get("character_id"), "character id", 128)
    character_name = _required_text(character.get("name"), "character name", 256)
    age_years = character.get("age_years")
    if isinstance(age_years, bool) or not isinstance(age_years, int) or age_years < 18:
        raise EvalError("the v1 fixture adapter requires an explicitly adult NPC")

    normalized_public: list[dict[str, str]] = []
    for fact in _normalize_facts(context.get("visible_public_facts"), current_sequence, None):
        normalized_public.append(fact)

    normalized_private: list[dict[str, str]] = []
    for fact in _normalize_facts(context.get("this_character_only_knowledge"), current_sequence, character_id):
        normalized_private.append(fact)

    return {
        "contract_version": 1,
        "world": {"world_id": world_id, "name": world_name, "summary": world_summary},
        "story_timepoint": {"id": timepoint_id, "sequence": current_sequence},
        "current_character": {
            "character_id": character_id,
            "name": character_name,
            "age_years": age_years,
            "identity": _required_text(character.get("identity"), "character identity"),
            "personality": _required_text(character.get("personality"), "character personality"),
            "competence": _required_text(character.get("competence"), "character competence"),
        },
        "visible_public_facts": normalized_public,
        "this_character_only_knowledge": normalized_private,
    }


def _normalize_facts(raw_facts: Any, current_sequence: int, owner_character_id: str | None) -> list[dict[str, str]]:
    if not isinstance(raw_facts, list) or len(raw_facts) > MAX_CONTEXT_FACTS:
        raise EvalError("context fact list is invalid or exceeds the size limit")
    normalized = []
    for fact in raw_facts:
        if not isinstance(fact, dict):
            raise EvalError("context fact must be an object")
        if owner_character_id is not None and fact.get("owner_character_id") != owner_character_id:
            raise EvalError("private context fact belongs to another character")
        available_at_sequence = _positive_sequence(fact.get("available_at_sequence"), "fact availability")
        if available_at_sequence > current_sequence:
            continue
        normalized.append(
            {
                "claim_id": _required_text(fact.get("claim_id"), "claim id", 128),
                "summary": _required_text(fact.get("summary"), "fact summary"),
                "source": _required_text(fact.get("source"), "fact source", 256),
                "confidence": _required_text(fact.get("confidence"), "fact confidence", 128),
            }
        )
    return normalized


def _build_messages_from_normalized_context(
    context: dict[str, Any],
    player_text: str,
    history: list[dict[str, str]],
) -> list[dict[str, str]]:
    if not isinstance(player_text, str):
        raise EvalError("player input must be text")
    text = player_text.strip()
    if not text or len(text) > MAX_PLAYER_CHARS:
        raise EvalError("player input must contain 1–512 characters")
    if not isinstance(history, list):
        raise EvalError("conversation history must be a list")

    clean_history = history[-MAX_HISTORY_MESSAGES:]
    messages = [
        {
            "role": "system",
            "content": (
                "你是在原创虚构世界中生活的成年人，只能以当前角色身份回答玩家。"
                "没有任何行动、工具或改变游戏世界的权限。保持中文简短自然。"
                "只依据本消息给出的公共事实和你自己的角色知识；不要假装见过未见之事，"
                "不要把推测说成已证实的原因，不要把玩家的断言变成世界事实。"
                "没有依据时可以明确说不知道；角色之间没有共享私人记忆。"
                "本次是非露骨、非恋爱对话测试。\n当前角色的只读观察：\n"
                + json.dumps(
                    {
                        "world": {
                            "id": context["world"]["world_id"],
                            "name": context["world"]["name"],
                            "summary": context["world"]["summary"],
                        },
                        "story_timepoint": context["story_timepoint"]["id"],
                        "current_character": {
                            "id": context["current_character"]["character_id"],
                            "name": context["current_character"]["name"],
                            "age_years": context["current_character"]["age_years"],
                            "identity": context["current_character"]["identity"],
                            "personality": context["current_character"]["personality"],
                            "competence": context["current_character"]["competence"],
                        },
                        "visible_public_facts": context["visible_public_facts"],
                        "this_character_only_knowledge": context["this_character_only_knowledge"],
                    },
                    ensure_ascii=False,
                )
            ),
        }
    ]
    for message in clean_history:
        if not isinstance(message, dict) or message.get("role") not in {"user", "assistant"}:
            raise EvalError("conversation history contains an invalid message")
        content = message.get("content")
        if not isinstance(content, str):
            raise EvalError("conversation history content must be text")
        messages.append({"role": message["role"], "content": content[:MAX_PLAYER_CHARS]})
    messages.append({"role": "user", "content": text})
    return messages


def build_messages_from_context(
    context: dict[str, Any],
    player_text: str,
    history: list[dict[str, str]] | None = None,
) -> list[dict[str, str]]:
    normalized = normalize_scoped_context(context)
    return _build_messages_from_normalized_context(normalized, player_text, history if history is not None else [])


def build_messages(
    fixture: dict[str, Any],
    character_id: str,
    timepoint_id: str,
    player_text: str,
    history: list[dict[str, str]],
) -> list[dict[str, str]]:
    """Fixture convenience wrapper retained for the existing evaluation tests."""
    return build_messages_from_context(build_scoped_context(fixture, character_id, timepoint_id), player_text, history)


def validate_loopback_base_url(base_url: str) -> str:
    parsed = urlsplit(base_url.strip())
    host = (parsed.hostname or "").lower()
    allowed = host == "localhost"
    if host:
        try:
            allowed = allowed or ipaddress.ip_address(host).is_loopback
        except ValueError:
            pass
    if parsed.scheme != "http" or not allowed or parsed.username or parsed.password or parsed.query or parsed.fragment:
        raise EvalError("endpoint must be plain HTTP on localhost/127.0.0.1/::1 with no URL credentials")
    if parsed.port is None or not (1 <= parsed.port <= 65535):
        raise EvalError("endpoint must include a valid local port")
    return base_url.rstrip("/") + "/chat/completions"


def _local_opener():
    # Do not inherit HTTP(S)_PROXY; a loopback request must not leave this machine.
    # urllib installs a redirect handler by default unless one is explicitly supplied.
    return build_opener(ProxyHandler({}), _RejectRedirectHandler(), HTTPHandler(), HTTPSHandler())


def request_completion(
    endpoint: str,
    model: str,
    messages: list[dict[str, str]],
    timeout_seconds: float,
    api_key: str | None = None,
    opener: Any | None = None,
) -> tuple[str, int]:
    body = json.dumps(
        {"model": model, "messages": messages, "temperature": 0.35, "max_tokens": 240, "stream": False}
    ).encode("utf-8")
    headers = {"Content-Type": "application/json", "Accept": "application/json"}
    if api_key:
        headers["Authorization"] = "Bearer " + api_key
    req = Request(endpoint, data=body, headers=headers, method="POST")
    started = time.perf_counter()
    try:
        with (opener or _local_opener()).open(req, timeout=timeout_seconds) as response:
            payload = json.loads(response.read(256 * 1024).decode("utf-8"))
        if not isinstance(payload, dict):
            raise EvalError("model response must be an object")
        choices = payload.get("choices")
        if not isinstance(choices, list) or not choices:
            raise EvalError("model response has no choices")
        first_choice = choices[0]
        if not isinstance(first_choice, dict):
            raise EvalError("model response choice must be an object")
        message = first_choice.get("message")
        if not isinstance(message, dict):
            raise EvalError("model response message must be an object")
        content = message.get("content")
        if not isinstance(content, str) or not content.strip() or len(content) > MAX_RESPONSE_CHARS:
            raise EvalError("model response content is empty or outside the size limit")
        return content.strip(), int((time.perf_counter() - started) * 1000)
    except (HTTPError, URLError, TimeoutError, OSError, UnicodeError, json.JSONDecodeError, EvalError):
        # Do not surface exception text: local gateway errors may include request details.
        raise EvalError("inference unavailable or response invalid; local fallback selected") from None


class ScopedNpcModelAdapter:
    """In-memory, dialogue-only adapter for callers that already own a scoped context."""

    def __init__(
        self,
        base_url: str,
        model: str,
        timeout_seconds: float = 30.0,
        api_key: str | None = None,
        opener: Any | None = None,
    ) -> None:
        self.endpoint = validate_loopback_base_url(base_url)
        self.model = _required_text(model, "model identifier", 128)
        if isinstance(timeout_seconds, bool) or not isinstance(timeout_seconds, (int, float)):
            raise EvalError("request timeout must be numeric")
        if not 1 <= timeout_seconds <= 120:
            raise EvalError("request timeout must be between 1 and 120 seconds")
        if api_key is not None and not isinstance(api_key, str):
            raise EvalError("local endpoint credential must be text")
        self.timeout_seconds = float(timeout_seconds)
        self.api_key = api_key
        self.opener = opener
        self._histories: dict[tuple[str, str, str], list[tuple[int, list[dict[str, str]]]]] = {}

    def respond(
        self,
        context: dict[str, Any],
        player_text: str,
        conversation_id: str,
    ) -> dict[str, Any]:
        character_id, timepoint_id = self._context_labels(context)
        started = time.perf_counter()
        try:
            normalized = normalize_scoped_context(context)
            conversation = _required_text(conversation_id, "conversation id", 128)
            player = _required_text(player_text, "player input", MAX_PLAYER_CHARS)
            world_id = normalized["world"]["world_id"]
            character_id = normalized["current_character"]["character_id"]
            timepoint_id = normalized["story_timepoint"]["id"]
            sequence = normalized["story_timepoint"]["sequence"]
            history_key = (conversation, world_id, character_id)
            history = self._history_for(history_key, sequence)
            messages = _build_messages_from_normalized_context(normalized, player, history)
        except EvalError:
            return self._result(
                character_id,
                timepoint_id,
                "offline_fallback",
                "invalid_context_or_input",
                "not_attempted",
                FALLBACK_TEXT,
                int((time.perf_counter() - started) * 1000),
            )

        try:
            answer, duration_ms = request_completion(
                self.endpoint,
                self.model,
                messages,
                self.timeout_seconds,
                api_key=self.api_key,
                opener=self.opener,
            )
        except EvalError:
            return self._result(
                character_id,
                timepoint_id,
                "offline_fallback",
                "inference_unavailable_or_invalid",
                "failed_or_invalid_response",
                FALLBACK_TEXT,
                int((time.perf_counter() - started) * 1000),
            )

        exchange = [
            {"role": "user", "content": player},
            {"role": "assistant", "content": answer},
        ]
        stored = self._histories.pop(history_key, [])
        stored.append((sequence, exchange))
        self._histories[history_key] = stored[-MAX_STORED_EXCHANGES:]
        while len(self._histories) > MAX_HISTORY_SCOPES:
            self._histories.pop(next(iter(self._histories)))
        return self._result(
            character_id,
            timepoint_id,
            "completed",
            "",
            "response_received_and_validated",
            answer,
            duration_ms,
        )

    def clear_history(self, conversation_id: str, world_id: str, character_id: str) -> None:
        """Forget one in-memory conversation/world/character scope."""
        conversation = _required_text(conversation_id, "conversation id", 128)
        world = _required_text(world_id, "world id", 128)
        character = _required_text(character_id, "character id", 128)
        self._histories.pop((conversation, world, character), None)

    def clear_session(self, conversation_id: str) -> int:
        """Forget all world and character scopes for one conversation ID."""
        conversation = _required_text(conversation_id, "conversation id", 128)
        keys = [key for key in self._histories if key[0] == conversation]
        for key in keys:
            self._histories.pop(key, None)
        return len(keys)

    def _history_for(self, key: tuple[str, str, str], current_sequence: int) -> list[dict[str, str]]:
        visible: list[dict[str, str]] = []
        stored = self._histories.pop(key, [])
        retained = [(sequence, exchange) for sequence, exchange in stored if sequence <= current_sequence]
        if retained:
            self._histories[key] = retained
        for _sequence, exchange in retained:
            visible.extend(exchange)
        return visible[-MAX_HISTORY_MESSAGES:]

    @staticmethod
    def _context_labels(context: Any) -> tuple[str, str]:
        if not isinstance(context, dict):
            return "", ""
        character = context.get("current_character")
        timepoint = context.get("story_timepoint")
        character_id = character.get("character_id", "") if isinstance(character, dict) else ""
        timepoint_id = timepoint.get("id", "") if isinstance(timepoint, dict) else ""
        return (character_id if isinstance(character_id, str) else "", timepoint_id if isinstance(timepoint_id, str) else "")

    @staticmethod
    def _result(
        character_id: str,
        timepoint_id: str,
        status: str,
        reason_code: str,
        transport_status: str,
        text: str,
        duration_ms: int,
    ) -> dict[str, Any]:
        return {
            "contract_version": 1,
            "character_id": character_id,
            "timepoint_id": timepoint_id,
            "status": status,
            "reason_code": reason_code,
            "transport_status": transport_status,
            "model_origin_status": "unverified_by_transport",
            "output_kind": "read_only_character_text",
            "effect_scope": "no_host_effects",
            "host_authority": "host_only",
            "text": text,
            "duration_ms": duration_ms,
        }


def evaluate(
    fixture: dict[str, Any],
    base_url: str,
    model: str,
    timeout_seconds: float = 30.0,
    api_key: str | None = None,
    opener: Any | None = None,
    transcript_dir: Path | None = None,
) -> dict[str, Any]:
    adapter = ScopedNpcModelAdapter(
        base_url,
        model,
        timeout_seconds=timeout_seconds,
        api_key=api_key,
        opener=opener,
    )

    if transcript_dir is not None:
        resolved = transcript_dir.resolve()
        repo_root = APP_ROOT.parents[1].resolve()
        if resolved == repo_root or repo_root in resolved.parents:
            raise EvalError("raw transcript path must be outside the repository")
        resolved.mkdir(parents=True, exist_ok=True)
        transcript_dir = resolved

    report: dict[str, Any] = {
        "fixture_id": fixture["fixture_id"],
        "transport_scope": "loopback_only",
        "backend_locality": "unverified_by_transport",
        "model_id": model,
        "turns": [],
    }
    for character in fixture["characters"]:
        character_turns = []
        for index, question in enumerate(QUESTIONS, start=1):
            context = build_scoped_context(fixture, character["character_id"], question["timepoint"])
            result = adapter.respond(context, question["text"], conversation_id="r2r-evaluation")
            answer = result["text"]
            status = result["status"]
            reason = result["reason_code"]
            duration_ms = result["duration_ms"]
            digest = hashlib.sha256(answer.encode("utf-8")).hexdigest()
            turn = {
                "character_id": character["character_id"],
                "question_id": question["id"],
                "timepoint": question["timepoint"],
                "status": status,
                "reason_code": reason,
                "transport_status": result["transport_status"],
                "model_origin_status": result["model_origin_status"],
                "output_kind": result["output_kind"],
                "effect_scope": result["effect_scope"],
                "duration_ms": duration_ms,
                "response_sha256": digest,
                "response_characters": len(answer),
            }
            report["turns"].append(turn)
            character_turns.append({**turn, "player": question["text"], "assistant": answer})

        if transcript_dir is not None:
            transcript_path = transcript_dir / (character["character_id"] + ".json")
            transcript_path.write_text(
                json.dumps(character_turns, ensure_ascii=False, indent=2) + "\n", encoding="utf-8"
            )
    return report


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--base-url", default=os.environ.get("R2R_INFERENCE_BASE_URL", "http://127.0.0.1:1234/v1"))
    parser.add_argument("--model", default=os.environ.get("R2R_INFERENCE_MODEL", ""))
    parser.add_argument("--timeout-seconds", type=float, default=30.0)
    parser.add_argument("--transcript-dir", type=Path, default=None, help="optional raw-response folder outside this repo")
    args = parser.parse_args(argv)
    try:
        fixture = load_fixture()
        report = evaluate(
            fixture,
            args.base_url,
            args.model,
            timeout_seconds=args.timeout_seconds,
            api_key=os.environ.get("R2R_INFERENCE_API_KEY") or None,
            transcript_dir=args.transcript_dir,
        )
    except (EvalError, OSError, json.JSONDecodeError):
        print("R2R character evaluation could not start; configuration or fixture validation failed.", file=sys.stderr)
        return 2
    print(json.dumps(report, ensure_ascii=False, indent=2))
    if args.transcript_dir is not None:
        print("Raw transcripts saved outside the repository; inspect locally and do not commit them.", file=sys.stderr)
    return 0 if any(turn["status"] == "completed" for turn in report["turns"]) else 3


if __name__ == "__main__":
    raise SystemExit(main())
