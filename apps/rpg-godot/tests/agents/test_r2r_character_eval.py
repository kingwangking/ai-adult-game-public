import importlib.util
import json
import threading
import unittest
from copy import deepcopy
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
from unittest.mock import patch


SCRIPT = Path(__file__).resolve().parents[2] / "tools" / "r2r" / "character_eval.py"
SPEC = importlib.util.spec_from_file_location("r2r_character_eval", SCRIPT)
assert SPEC and SPEC.loader
eval_module = importlib.util.module_from_spec(SPEC)
SPEC.loader.exec_module(eval_module)


class CaptureHandler(BaseHTTPRequestHandler):
    captured = []
    get_paths = []
    response_mode = "success"

    def do_POST(self):
        length = int(self.headers.get("Content-Length", "0"))
        body = json.loads(self.rfile.read(length))
        type(self).captured.append(body)
        if type(self).response_mode == "error":
            self.send_response(503)
            self.end_headers()
            return
        if type(self).response_mode == "redirect":
            self.send_response(302)
            self.send_header("Location", f"http://127.0.0.1:{self.server.server_port}/redirect-target")
            self.end_headers()
            return

        response = {"choices": [{"message": {"content": "我只说我经手的簿册，铃为何响还没有查明。"}}]}
        malformed_responses = {
            "top_level_not_object": [],
            "choices_not_list": {"choices": "invalid"},
            "choices_empty": {"choices": []},
            "choice_not_object": {"choices": [None]},
            "message_not_object": {"choices": [{"message": None}]},
            "content_not_string": {"choices": [{"message": {"content": ["invalid"]}}]},
        }
        response = malformed_responses.get(type(self).response_mode, response)
        payload = json.dumps(response, ensure_ascii=False).encode("utf-8")
        self.send_response(200)
        self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(payload)))
        self.end_headers()
        self.wfile.write(payload)

    def do_GET(self):
        type(self).get_paths.append(self.path)
        payload = json.dumps({"choices": [{"message": {"content": "redirect followed"}}]}).encode("utf-8")
        self.send_response(200)
        self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(payload)))
        self.end_headers()
        self.wfile.write(payload)

    def log_message(self, *_args):
        pass


class CharacterEvalTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.server = ThreadingHTTPServer(("127.0.0.1", 0), CaptureHandler)
        cls.thread = threading.Thread(target=cls.server.serve_forever, daemon=True)
        cls.thread.start()
        cls.base_url = f"http://127.0.0.1:{cls.server.server_port}/v1"

    @classmethod
    def tearDownClass(cls):
        cls.server.shutdown()
        cls.server.server_close()

    def setUp(self):
        CaptureHandler.captured = []
        CaptureHandler.get_paths = []
        CaptureHandler.response_mode = "success"
        self.fixture = eval_module.load_fixture()

    def test_fixture_is_two_explicit_adults_in_original_world(self):
        self.assertEqual(len(self.fixture["characters"]), 2)
        self.assertEqual(self.fixture["rights_status"], "author_created_original_test_fixture")
        self.assertTrue(all(person["age_years"] >= 18 for person in self.fixture["characters"]))

    def test_same_question_uses_distinct_scoped_identity_and_private_knowledge(self):
        answers = []
        for person in self.fixture["characters"]:
            messages = eval_module.build_messages(
                self.fixture, person["character_id"], "night_watch", eval_module.QUESTIONS[0]["text"], []
            )
            packet = messages[0]["content"]
            self.assertIn(person["name"], packet)
            self.assertIn("bell_cause_unconfirmed", packet)
            answers.append(packet)
        self.assertNotEqual(answers[0], answers[1])
        self.assertIn("wen_read_closed_entry", answers[0])
        self.assertNotIn("ruan_heard_two_strikes", answers[0])
        self.assertIn("ruan_heard_two_strikes", answers[1])
        self.assertNotIn("wen_read_closed_entry", answers[1])

    def test_timepoint_unlocks_only_the_current_npc_knowledge(self):
        wen = eval_module.build_messages(self.fixture, "npc_wen_jin", "after_dawn_inspection", "发现什么？", [])[0]["content"]
        ruan = eval_module.build_messages(self.fixture, "npc_ruan_qinghe", "after_dawn_inspection", "发现什么？", [])[0]["content"]
        self.assertIn("inspection_started", wen)
        self.assertNotIn("ruan_found_frayed_cord", wen)
        self.assertIn("ruan_found_frayed_cord", ruan)

    def test_future_character_facts_are_not_projected_early(self):
        early = eval_module.build_messages(self.fixture, "npc_ruan_qinghe", "night_watch", "铃绳怎样？", [])[0]["content"]
        self.assertNotIn("ruan_found_frayed_cord", early)
        self.assertNotIn("新鲜河泥", early)

    def test_scoped_context_contract_filters_future_and_unrecognized_fields(self):
        context = eval_module.build_scoped_context(self.fixture, "npc_ruan_qinghe", "night_watch")
        self.assertEqual(context["contract_version"], 1)
        self.assertEqual(context["current_character"]["character_id"], "npc_ruan_qinghe")
        self.assertEqual(context["story_timepoint"], {"id": "night_watch", "sequence": 1})
        self.assertEqual(
            context["this_character_only_knowledge"][0]["owner_character_id"],
            "npc_ruan_qinghe",
        )
        context["diagnostic_secret"] = "must not enter the model prompt"
        context["current_character"]["unrecognized_private_field"] = "must also be dropped"
        context["visible_public_facts"].append(
            {
                "claim_id": "future_river_clay",
                "summary": "清晨才发现新鲜河泥",
                "source": "future_inspection",
                "confidence": "direct_observation",
                "available_at_sequence": 2,
            }
        )
        messages = eval_module.build_messages_from_context(context, "铃绳怎样？")
        packet = messages[0]["content"]
        self.assertNotIn("diagnostic_secret", packet)
        self.assertNotIn("unrecognized_private_field", packet)
        self.assertNotIn("future_river_clay", packet)
        self.assertNotIn("新鲜河泥", packet)

    def test_scoped_adapter_isolates_npc_history_and_filters_future_turns(self):
        adapter = eval_module.ScopedNpcModelAdapter(self.base_url, "test-local-model", timeout_seconds=2)
        wen_night = eval_module.build_scoped_context(self.fixture, "npc_wen_jin", "night_watch")
        ruan_night = eval_module.build_scoped_context(self.fixture, "npc_ruan_qinghe", "night_watch")
        wen_dawn = eval_module.build_scoped_context(self.fixture, "npc_wen_jin", "after_dawn_inspection")

        first = adapter.respond(wen_night, "闻瑾的夜间问题", "test-conversation")
        second = adapter.respond(ruan_night, "阮青禾的夜间问题", "test-conversation")
        third = adapter.respond(wen_dawn, "闻瑾清晨的问题", "test-conversation")
        fourth = adapter.respond(wen_night, "回到昨夜的问题", "test-conversation")

        self.assertEqual(first["status"], "completed")
        self.assertEqual(first["transport_status"], "response_received_and_validated")
        self.assertEqual(first["model_origin_status"], "unverified_by_transport")
        self.assertEqual(first["output_kind"], "read_only_character_text")
        self.assertEqual(first["effect_scope"], "no_host_effects")
        self.assertEqual(first["host_authority"], "host_only")
        self.assertNotIn("proposal", first)
        self.assertEqual(second["character_id"], "npc_ruan_qinghe")

        second_prompt = json.dumps(CaptureHandler.captured[1]["messages"], ensure_ascii=False)
        self.assertNotIn("闻瑾的夜间问题", second_prompt)
        dawn_prompt = json.dumps(CaptureHandler.captured[2]["messages"], ensure_ascii=False)
        self.assertIn("闻瑾的夜间问题", dawn_prompt)
        self.assertNotIn("阮青禾的夜间问题", dawn_prompt)
        rewind_prompt = json.dumps(CaptureHandler.captured[3]["messages"], ensure_ascii=False)
        self.assertIn("闻瑾的夜间问题", rewind_prompt)
        self.assertNotIn("闻瑾清晨的问题", rewind_prompt)
        self.assertEqual(fourth["timepoint_id"], "night_watch")

    def test_scoped_adapter_isolates_history_between_worlds(self):
        adapter = eval_module.ScopedNpcModelAdapter(self.base_url, "test-local-model", timeout_seconds=2)
        original_world = eval_module.build_scoped_context(self.fixture, "npc_wen_jin", "night_watch")
        other_world = deepcopy(original_world)
        other_world["world"]["world_id"] = "alternate_luting_harbor"

        adapter.respond(original_world, "仅属于原世界的问题", "shared-conversation")
        adapter.respond(other_world, "另一个世界的问题", "shared-conversation")

        other_world_prompt = json.dumps(CaptureHandler.captured[1]["messages"], ensure_ascii=False)
        self.assertNotIn("仅属于原世界的问题", other_world_prompt)
        self.assertIn("另一个世界的问题", other_world_prompt)
        self.assertIn(("shared-conversation", "luting_harbor", "npc_wen_jin"), adapter._histories)
        self.assertIn(("shared-conversation", "alternate_luting_harbor", "npc_wen_jin"), adapter._histories)

    def test_rewind_discards_future_turns_before_replaying_timeline(self):
        adapter = eval_module.ScopedNpcModelAdapter(self.base_url, "test-local-model", timeout_seconds=2)
        night = eval_module.build_scoped_context(self.fixture, "npc_wen_jin", "night_watch")
        dawn = eval_module.build_scoped_context(self.fixture, "npc_wen_jin", "after_dawn_inspection")

        adapter.respond(night, "夜间问题", "branching-timeline")
        adapter.respond(dawn, "旧时间线清晨问题", "branching-timeline")
        adapter.respond(night, "回溯后的夜间问题", "branching-timeline")
        adapter.respond(dawn, "新时间线清晨问题", "branching-timeline")

        replay_prompt = json.dumps(CaptureHandler.captured[3]["messages"], ensure_ascii=False)
        self.assertIn("回溯后的夜间问题", replay_prompt)
        self.assertNotIn("旧时间线清晨问题", replay_prompt)

    def test_scoped_adapter_fallback_is_not_saved_as_memory(self):
        adapter = eval_module.ScopedNpcModelAdapter(self.base_url, "test-local-model", timeout_seconds=2)
        context = eval_module.build_scoped_context(self.fixture, "npc_wen_jin", "night_watch")
        CaptureHandler.response_mode = "error"
        fallback = adapter.respond(context, "这次会失败", "fallback-test")
        self.assertEqual(fallback["status"], "offline_fallback")
        self.assertEqual(fallback["transport_status"], "failed_or_invalid_response")
        self.assertEqual(fallback["model_origin_status"], "unverified_by_transport")
        self.assertEqual(fallback["text"], eval_module.FALLBACK_TEXT)

        CaptureHandler.response_mode = "success"
        completed = adapter.respond(context, "这次再试", "fallback-test")
        self.assertEqual(completed["status"], "completed")
        second_prompt = CaptureHandler.captured[-1]["messages"]
        self.assertEqual(len(second_prompt), 2)
        self.assertNotIn(eval_module.FALLBACK_TEXT, json.dumps(second_prompt, ensure_ascii=False))

    def test_scoped_adapter_isolates_conversation_sessions(self):
        adapter = eval_module.ScopedNpcModelAdapter(self.base_url, "test-local-model", timeout_seconds=2)
        context = eval_module.build_scoped_context(self.fixture, "npc_wen_jin", "night_watch")
        adapter.respond(context, "仅属于旧会话的问题", "session-one")
        adapter.respond(context, "新会话的问题", "session-two")

        second_prompt = json.dumps(CaptureHandler.captured[1]["messages"], ensure_ascii=False)
        self.assertNotIn("仅属于旧会话的问题", second_prompt)
        self.assertIn("新会话的问题", second_prompt)

    def test_scoped_adapter_lru_eviction_keeps_sessions_isolated(self):
        with patch.object(eval_module, "MAX_HISTORY_SCOPES", 2):
            adapter = eval_module.ScopedNpcModelAdapter(self.base_url, "test-local-model", timeout_seconds=2)
            context = eval_module.build_scoped_context(self.fixture, "npc_wen_jin", "night_watch")
            adapter.respond(context, "A 的旧问题", "session-a")
            adapter.respond(context, "B 的旧问题", "session-b")
            adapter.respond(context, "A 的续问", "session-a")
            adapter.respond(context, "C 的问题", "session-c")

            self.assertEqual(len(adapter._histories), 2)
            self.assertNotIn(("session-b", "luting_harbor", "npc_wen_jin"), adapter._histories)
            adapter.respond(context, "B 被逐出的会话重新开始", "session-b")

        fresh_session_prompt = json.dumps(CaptureHandler.captured[-1]["messages"], ensure_ascii=False)
        self.assertIn("B 被逐出的会话重新开始", fresh_session_prompt)
        self.assertNotIn("B 的旧问题", fresh_session_prompt)
        self.assertNotIn("A 的续问", fresh_session_prompt)

    def test_failed_requests_refresh_existing_lru_without_saving_exchange_or_scope(self):
        with patch.object(eval_module, "MAX_HISTORY_SCOPES", 2):
            adapter = eval_module.ScopedNpcModelAdapter(self.base_url, "test-local-model", timeout_seconds=2)
            context = eval_module.build_scoped_context(self.fixture, "npc_wen_jin", "night_watch")
            adapter.respond(context, "A 的已保存问题", "session-a")
            adapter.respond(context, "B 的已保存问题", "session-b")
            a_key = ("session-a", "luting_harbor", "npc_wen_jin")
            b_key = ("session-b", "luting_harbor", "npc_wen_jin")
            c_key = ("session-c", "luting_harbor", "npc_wen_jin")

            CaptureHandler.response_mode = "error"
            failed_new_scope = adapter.respond(context, "C 的失败请求", "session-c")
            self.assertEqual(failed_new_scope["status"], "offline_fallback")
            self.assertEqual(list(adapter._histories), [a_key, b_key])
            self.assertNotIn(c_key, adapter._histories)

            failed_existing_scope = adapter.respond(context, "A 的失败请求", "session-a")
            self.assertEqual(failed_existing_scope["status"], "offline_fallback")
            self.assertEqual(list(adapter._histories), [b_key, a_key])
            self.assertEqual(len(adapter._histories[a_key]), 1)
            self.assertNotIn("A 的失败请求", json.dumps(adapter._histories[a_key], ensure_ascii=False))

            CaptureHandler.response_mode = "success"
            adapter.respond(context, "C 的成功问题", "session-c")
            self.assertEqual(list(adapter._histories), [a_key, c_key])
            self.assertNotIn(b_key, adapter._histories)

    def test_clear_session_forgets_all_npc_scopes_for_that_conversation(self):
        adapter = eval_module.ScopedNpcModelAdapter(self.base_url, "test-local-model", timeout_seconds=2)
        wen = eval_module.build_scoped_context(self.fixture, "npc_wen_jin", "night_watch")
        ruan = eval_module.build_scoped_context(self.fixture, "npc_ruan_qinghe", "night_watch")
        adapter.respond(wen, "闻瑾的私有会话内容", "session-to-clear")
        adapter.respond(ruan, "阮青禾的私有会话内容", "session-to-clear")

        self.assertEqual(adapter.clear_session("session-to-clear"), 2)
        self.assertEqual(adapter.clear_session("session-to-clear"), 0)
        adapter.respond(wen, "清理后的新问题", "session-to-clear")

        fresh_prompt = json.dumps(CaptureHandler.captured[-1]["messages"], ensure_ascii=False)
        self.assertEqual(len(CaptureHandler.captured[-1]["messages"]), 2)
        self.assertNotIn("闻瑾的私有会话内容", fresh_prompt)
        self.assertNotIn("阮青禾的私有会话内容", fresh_prompt)

    def test_clear_history_normalizes_ids_like_respond(self):
        adapter = eval_module.ScopedNpcModelAdapter(self.base_url, "test-local-model", timeout_seconds=2)
        context = eval_module.build_scoped_context(self.fixture, "npc_wen_jin", "night_watch")
        adapter.respond(context, "清理前的问题", " padded-conversation ")

        adapter.clear_history(" padded-conversation ", " luting_harbor ", " npc_wen_jin ")
        adapter.respond(context, "清理后的问题", "padded-conversation")

        fresh_prompt = json.dumps(CaptureHandler.captured[-1]["messages"], ensure_ascii=False)
        self.assertEqual(len(CaptureHandler.captured[-1]["messages"]), 2)
        self.assertNotIn("清理前的问题", fresh_prompt)
        self.assertIn("清理后的问题", fresh_prompt)

    def test_scoped_adapter_rejects_overlong_input_and_malformed_context_before_transport(self):
        adapter = eval_module.ScopedNpcModelAdapter(self.base_url, "test-local-model", timeout_seconds=2)
        context = eval_module.build_scoped_context(self.fixture, "npc_wen_jin", "night_watch")

        overlong = adapter.respond(context, "问" * (eval_module.MAX_PLAYER_CHARS + 1), "invalid-input")
        malformed_context = deepcopy(context)
        malformed_context["world"]["summary"] = ["not text"]
        malformed = adapter.respond(malformed_context, "正常问题", "invalid-context")

        self.assertEqual(overlong["status"], "offline_fallback")
        self.assertEqual(overlong["transport_status"], "not_attempted")
        self.assertEqual(malformed["status"], "offline_fallback")
        self.assertEqual(malformed["transport_status"], "not_attempted")
        self.assertEqual(CaptureHandler.captured, [])

    def test_scoped_adapter_rejects_another_npcs_private_fact_before_transport(self):
        adapter = eval_module.ScopedNpcModelAdapter(self.base_url, "test-local-model", timeout_seconds=2)
        context = eval_module.build_scoped_context(self.fixture, "npc_wen_jin", "night_watch")
        context = deepcopy(context)
        context["this_character_only_knowledge"][0]["owner_character_id"] = "npc_ruan_qinghe"
        result = adapter.respond(context, "你知道什么？", "scope-test")
        self.assertEqual(result["status"], "offline_fallback")
        self.assertEqual(result["reason_code"], "invalid_context_or_input")
        self.assertEqual(result["transport_status"], "not_attempted")
        self.assertEqual(CaptureHandler.captured, [])

    def test_chat_history_is_bounded_and_kept_in_call_order(self):
        history = [{"role": "user", "content": f"q{i}"} for i in range(12)]
        messages = eval_module.build_messages(self.fixture, "npc_wen_jin", "night_watch", "now", history)
        self.assertEqual([m["content"] for m in messages[1:]], [f"q{i}" for i in range(4, 12)] + ["now"])

    def test_same_world_questions_run_for_both_npcs_and_response_text_is_not_in_report(self):
        report = eval_module.evaluate(self.fixture, self.base_url, "test-local-model")
        self.assertEqual(len(CaptureHandler.captured), 8)
        self.assertEqual(len(report["turns"]), 8)
        self.assertEqual([turn["status"] for turn in report["turns"]], ["completed"] * 8)
        self.assertEqual(report["backend_locality"], "unverified_by_transport")
        serialized = json.dumps(report)
        self.assertNotIn("我只说我经手", serialized)
        first_questions = [body["messages"][-1]["content"] for body in CaptureHandler.captured if body["messages"][-1]["content"] == eval_module.QUESTIONS[0]["text"]]
        self.assertEqual(len(first_questions), 2)

    def test_transport_failure_returns_explicit_offline_fallback_for_all_turns(self):
        CaptureHandler.response_mode = "error"
        report = eval_module.evaluate(self.fixture, self.base_url, "test-local-model", timeout_seconds=2)
        self.assertEqual(len(CaptureHandler.captured), 8)
        self.assertEqual({turn["status"] for turn in report["turns"]}, {"offline_fallback"})
        self.assertEqual({turn["reason_code"] for turn in report["turns"]}, {"inference_unavailable_or_invalid"})
        second_request = CaptureHandler.captured[1]["messages"]
        self.assertEqual(len(second_request), 2)
        self.assertEqual(second_request[-1]["content"], eval_module.QUESTIONS[1]["text"])
        self.assertNotIn(eval_module.FALLBACK_TEXT, json.dumps(second_request, ensure_ascii=False))

    def test_non_loopback_or_credential_bearing_endpoint_is_rejected(self):
        for url in (
            "https://127.0.0.1:1234/v1",
            "http://example.com:1234/v1",
            "http://user:secret@127.0.0.1:1234/v1",
        ):
            with self.subTest(url=url):
                with self.assertRaises(eval_module.EvalError):
                    eval_module.validate_loopback_base_url(url)

    def test_loopback_transport_ignores_environment_proxy_settings(self):
        proxy_env = {
            "HTTP_PROXY": "http://127.0.0.1:1",
            "http_proxy": "http://127.0.0.1:1",
            "HTTPS_PROXY": "http://127.0.0.1:1",
            "https_proxy": "http://127.0.0.1:1",
            "NO_PROXY": "",
            "no_proxy": "",
        }
        with patch.dict("os.environ", proxy_env):
            answer, _duration_ms = eval_module.request_completion(
                eval_module.validate_loopback_base_url(self.base_url),
                "test-local-model",
                [{"role": "user", "content": "test"}],
                2,
            )
        self.assertIn("我只说我经手", answer)
        self.assertEqual(len(CaptureHandler.captured), 1)

    def test_redirect_is_rejected_without_a_second_request(self):
        CaptureHandler.response_mode = "redirect"
        with self.assertRaises(eval_module.EvalError):
            eval_module.request_completion(
                eval_module.validate_loopback_base_url(self.base_url),
                "test-local-model",
                [{"role": "user", "content": "test"}],
                2,
            )
        self.assertEqual(len(CaptureHandler.captured), 1)
        self.assertEqual(CaptureHandler.get_paths, [])

    def test_malformed_json_shapes_degrade_to_explicit_offline_fallback(self):
        for mode in (
            "top_level_not_object",
            "choices_not_list",
            "choices_empty",
            "choice_not_object",
            "message_not_object",
            "content_not_string",
        ):
            with self.subTest(response_mode=mode):
                CaptureHandler.captured = []
                CaptureHandler.response_mode = mode
                with self.assertRaises(eval_module.EvalError):
                    eval_module.request_completion(
                        eval_module.validate_loopback_base_url(self.base_url),
                        "test-local-model",
                        [{"role": "user", "content": "test"}],
                        2,
                    )
                self.assertEqual(len(CaptureHandler.captured), 1)

        CaptureHandler.response_mode = "choice_not_object"
        report = eval_module.evaluate(self.fixture, self.base_url, "test-local-model", timeout_seconds=2)
        self.assertEqual(len(report["turns"]), 8)
        self.assertEqual({turn["status"] for turn in report["turns"]}, {"offline_fallback"})
        self.assertEqual(
            {turn["reason_code"] for turn in report["turns"]},
            {"inference_unavailable_or_invalid"},
        )

    def test_process_interruptions_are_not_converted_to_fallback(self):
        class InterruptingOpener:
            def open(self, *_args, **_kwargs):
                raise KeyboardInterrupt

        with self.assertRaises(KeyboardInterrupt):
            eval_module.request_completion(
                eval_module.validate_loopback_base_url(self.base_url),
                "test-local-model",
                [{"role": "user", "content": "test"}],
                2,
                opener=InterruptingOpener(),
            )


if __name__ == "__main__":
    unittest.main()
