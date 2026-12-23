import unittest

from unittest.mock import patch
from fastapi.testclient import TestClient
from pydantic import ValidationError

from Backend.main import app

from Backend.schemas.ai_models import (
    AIReflectionResponse
)

from Backend.services.response_validator import (
    validate_application_rules,
    enforce_application_rules,
    AIResponseValidationError
)


class TestResponseValidator(unittest.TestCase):

    # MARK: - Normal Response

    def test_valid_normal_response(self):

        response = {
            "status": "ok",
            "user_notice": "",
            "response_type": "reply",
            "suggested_response": "شكرًا على دعوتك."
        }

        self.assertEqual(
            validate_application_rules(response, "response"),
            []
        )

    # MARK: - Invalid Status

    def test_invalid_status(self):

        response = {
            "status": "success"
        }

        errors = validate_application_rules(
            response,
            "situation"
        )

        self.assertIn(
            "Invalid response status",
            errors
        )

    # MARK: - Insufficient Information

    def test_missing_information_notice(self):

        response = {
            "status": "insufficient_information",
            "user_notice": ""
        }

        with self.assertRaises(AIResponseValidationError):

            enforce_application_rules(
                response,
                "message"
            )

    def test_valid_insufficient_information(self):

        response = {
            "status": "insufficient_information",
            "user_notice": "المعلومات غير كافية.",
            "readings": []
        }

        self.assertEqual(
            validate_application_rules(response, "message"),
            []
        )

    # MARK: - Safety Responses

    def test_valid_safety_response(self):

        response = {
            "status": "safety_support",
            "user_notice": "الأولوية الآن للدعم البشري المناسب.",
            "readings": []
        }

        self.assertEqual(
            validate_application_rules(response, "situation"),
            []
        )

    def test_safety_response_with_readings(self):

        response = {
            "status": "safety_support",
            "user_notice": "الأولوية للدعم المناسب.",
            "readings": [
                {"text": "Ordinary interpretation"}
            ]
        }

        with self.assertRaises(AIResponseValidationError):

            enforce_application_rules(
                response,
                "situation"
            )

    def test_safety_response_with_reply(self):

        response = {
            "status": "safety_support",
            "user_notice": "الأولوية للدعم المناسب.",
            "response_type": "reply",
            "suggested_response": "Ordinary reply"
        }

        with self.assertRaises(AIResponseValidationError):

            enforce_application_rules(
                response,
                "response"
            )

    # MARK: - Suggested Response

    def test_empty_suggested_response(self):

        response = {
            "status": "ok",
            "response_type": "reply",
            "suggested_response": " "
        }

        with self.assertRaises(AIResponseValidationError):

            enforce_application_rules(
                response,
                "response"
            )

    def test_normal_response_with_type_none(self):

        response = {
            "status": "ok",
            "response_type": "none",
            "suggested_response": ""
        }

        with self.assertRaises(AIResponseValidationError):

            enforce_application_rules(
                response,
                "response"
            )

    def test_valid_non_normal_response(self):

        response = {
            "status": "insufficient_information",
            "user_notice": "أحتاج معلومات إضافية.",
            "response_type": "none",
            "suggested_response": ""
        }

        self.assertEqual(
            validate_application_rules(response, "response"),
            []
        )

    # MARK: - Schema Validation

    def test_schema_rejects_invalid_status(self):

        with self.assertRaises(ValidationError):

            AIReflectionResponse.model_validate({
                "status": "completed",
                "limitations": [],
                "user_notice": "",
                "summary": "Test summary",
                "readings": []
            })

    # MARK: - API-Level Validation

    def test_endpoint_rejects_invalid_application_response(self):

        with patch(
            "Backend.main.GroqService",
            autospec=True
        ) as mock_service:

            mock_service.return_value.generate_json.return_value = {
                "status": "insufficient_information",
                "limitations": [],
                "user_notice": "",
                "summary": "",
                "readings": []
            }

            with TestClient(app) as client:

                response = client.post(
                    "/reflection",
                    json={
                        "situation": "موقف غير واضح"
                    }
                )

            self.assertEqual(response.status_code, 502)


if __name__ == "__main__":
    unittest.main()
