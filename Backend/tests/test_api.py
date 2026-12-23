import unittest

from unittest.mock import patch

from fastapi.testclient import TestClient

from Backend.main import app


class TestRevisitAPI(unittest.TestCase):

    def setUp(self):

        self.client = TestClient(app)
        self.addCleanup(self.client.close)

        patcher = patch(
            "Backend.main.GroqService",
            autospec=True
        )

        self.mock_service = patcher.start()
        self.addCleanup(patcher.stop)

        self.mock_generate = (
            self.mock_service.return_value.generate_json
        )

    # MARK: - Health Check

    def test_health(self):

        response = self.client.get("/health")

        self.assertEqual(response.status_code, 200)
        self.assertEqual(response.json()["status"], "ok")

    # MARK: - Situation Reflection

    def test_reflection(self):

        self.mock_generate.return_value = {
            "status": "ok",
            "limitations": [],
            "user_notice": "",
            "summary": "تغيرت الخطة فجأة.",
            "readings": [
                {
                    "text": "قد يكون التغيير سببًا للانزعاج.",
                    "supporting_factors": ["تغيير الخطة"],
                    "perspective": "التوقعات"
                }
            ]
        }

        response = self.client.post(
            "/reflection",
            json={
                "situation": "تغيرت الخطة فجأة"
            }
        )

        self.assertEqual(response.status_code, 200)
        self.assertEqual(len(response.json()["readings"]), 1)
        self.mock_generate.assert_awaited_once()

    # MARK: - Regeneration

    def test_regeneration(self):

        self.mock_generate.return_value = {
            "status": "ok",
            "limitations": [],
            "user_notice": "قراءة بديلة",
            "summary": "تمت إعادة استكشاف الموقف.",
            "readings": [
                {
                    "text": "ربما ساهم فقدان الفكرة في الانزعاج.",
                    "supporting_factors": ["ضياع الفكرة"],
                    "perspective": "معالجة الأفكار"
                }
            ]
        }

        response = self.client.post(
            "/reflection",
            json={
                "situation": "زميلتي قاطعتني.",
                "rejected_readings": ["التفسير السابق"],
                "user_feedback": "ضاعت فكرتي."
            }
        )

        self.assertEqual(response.status_code, 200)

        sent_input = self.mock_generate.await_args.kwargs[
            "user_input"
        ]

        self.assertEqual(
            sent_input["rejected_readings"],
            ["التفسير السابق"]
        )

        self.assertEqual(
            sent_input["user_feedback"],
            "ضاعت فكرتي."
        )

    # MARK: - Message Analysis

    def test_message(self):

        self.mock_generate.return_value = {
            "status": "ok",
            "limitations": [],
            "user_notice": "",
            "literal_meaning": "طلب مناقشة موضوع.",
            "possible_tones": ["محايدة"],
            "readings": []
        }

        response = self.client.post(
            "/message",
            json={
                "message": "بكرا أبي أكلمك."
            }
        )

        self.assertEqual(response.status_code, 200)
        self.assertIn("literal_meaning", response.json())

    # MARK: - Emotion Analysis

    def test_emotion(self):

        self.mock_generate.return_value = {
            "status": "ok",
            "limitations": [],
            "user_notice": "",
            "summary": "مشاعر مختلطة.",
            "reported_emotions": ["فرح", "ضيق"],
            "possible_emotions": [],
            "reported_physical_sensations": [],
            "related_factors": ["الأصوات"],
            "possible_needs": ["هدوء"],
            "readings": []
        }

        response = self.client.post(
            "/emotion",
            json={
                "free_text": "كنت مبسوطة ومتضايقة.",
                "emotions": ["فرح", "ضيق"]
            }
        )

        self.assertEqual(response.status_code, 200)

        self.assertEqual(
            response.json()["reported_emotions"],
            ["فرح", "ضيق"]
        )

    # MARK: - Response Generation

    def test_response_generation(self):

        self.mock_generate.return_value = {
            "status": "ok",
            "limitations": [],
            "user_notice": "",
            "understood_intention": "رفض الدعوة",
            "response_type": "refusal",
            "tone": "ودي",
            "suggested_response": "شكرًا على دعوتك، ما أقدر أطلع اليوم."
        }

        response = self.client.post(
            "/response",
            json={
                "user_intention": "أبي أرفض الدعوة.",
                "preferred_tone": "ودي"
            }
        )

        self.assertEqual(response.status_code, 200)
        self.assertIn("suggested_response", response.json())

    # MARK: - Request Validation

    def test_invalid_request(self):

        response = self.client.post(
            "/reflection",
            json={}
        )

        self.assertEqual(response.status_code, 422)
        self.mock_generate.assert_not_awaited()

    # MARK: - Response Validation

    def test_invalid_ai_response(self):

        self.mock_generate.return_value = {
            "status": "ok"
        }

        response = self.client.post(
            "/reflection",
            json={
                "situation": "تغيرت الخطة."
            }
        )

        self.assertEqual(response.status_code, 502)

    # MARK: - Service Error Handling

    def test_service_failure(self):

        self.mock_generate.side_effect = RuntimeError(
            "Simulated service failure"
        )

        response = self.client.post(
            "/reflection",
            json={
                "situation": "تغيرت الخطة."
            }
        )

        self.assertEqual(response.status_code, 502)


if __name__ == "__main__":
    unittest.main()
