import unittest

from hashlib import sha256
from unittest.mock import patch

from fastapi.testclient import TestClient

from Backend.main import app

from Backend.prompts.prompt_loader import load_prompt

from Backend.services.request_validator import (
    enforce_request_rules,
    AIRequestValidationError
)

from Backend.services.response_validator import (
    enforce_regeneration_rules,
    AIResponseValidationError
)


class TestSafeguards(unittest.TestCase):

    # MARK: - Input Validation

    def test_empty_input(self):

        with self.assertRaises(AIRequestValidationError):

            enforce_request_rules(
                "situation",
                {"situation": ""}
            )

    def test_whitespace_input(self):

        with self.assertRaises(AIRequestValidationError):

            enforce_request_rules(
                "message",
                {"message": "    "}
            )

    def test_excessive_input(self):

        with self.assertRaises(AIRequestValidationError):

            enforce_request_rules(
                "emotion",
                {"free_text": "x" * 20000}
            )

    def test_valid_input(self):

        enforce_request_rules(
            "response",
            {"user_intention": "أبي أطلب توضيح."}
        )

    # MARK: - Privacy

    def test_validation_does_not_echo_input(self):

        private_text = "PRIVATE_TEST_INFORMATION"

        with TestClient(app) as client:

            response = client.post(
                "/reflection",
                json={
                    "situation": [private_text]
                }
            )

        self.assertEqual(response.status_code, 422)

        self.assertNotIn(
            private_text,
            response.text
        )

    def test_invalid_input_does_not_call_groq(self):

        with patch("Backend.main.GroqService") as mock:

            with TestClient(app) as client:

                response = client.post(
                    "/message",
                    json={"message": ""}
                )

            self.assertEqual(response.status_code, 422)

            mock.assert_not_called()

    # MARK: - Regeneration

    def test_rejected_reading_is_not_repeated(self):

        response = {
            "status": "ok",
            "readings": [
                {"text": "ربما شعرت بالإحراج."}
            ]
        }

        with self.assertRaises(AIResponseValidationError):

            enforce_regeneration_rules(
                response,
                ["ربما شعرت بالإحراج"]
            )

    def test_new_reading_is_allowed(self):

        response = {
            "status": "ok",
            "readings": [
                {"text": "ربما ساهم ضياع الفكرة في انزعاجك."}
            ]
        }

        enforce_regeneration_rules(
            response,
            ["ربما انزعجت بسبب عدم حصولك على فرصة للتعبير."]
        )

    # MARK: - Prompt Integrity

    def test_original_prompt_hashes(self):

        expected_hashes = {

            "situation":
                "8180e9004003daba7a74596192cb7c7dfc380516b05ac92e79540ff9963b5776",

            "message":
                "8e7d11bbdc538997eddab17f11eee6c05bc7057899dcd991f8b9b0be826598b9",

            "emotion":
                "0dc753fd4b1712b1cedd4608ad5a0df4b56cedf8df89e3d6e947c4cd3a0fc374",

            "response":
                "0579393e2c9a796b73b4b42b318d6ec7bcdfcdd23e1aa0c3c959fee7eca0a94a"
        }

        for task, expected_hash in expected_hashes.items():

            with self.subTest(task=task):

                system_prompt, _ = load_prompt(task, {})

                actual_hash = sha256(
                    system_prompt.encode("utf-8")
                ).hexdigest()

                self.assertEqual(
                    actual_hash,
                    expected_hash
                )

    def test_invalid_prompt_task(self):

        with self.assertRaises(ValueError):

            load_prompt("unknown_task", {})


if __name__ == "__main__":
    unittest.main()
