import json
import unittest
import tempfile
from pathlib import Path
from unittest.mock import patch
import model_router as router
from src.bridge import model_settings

class NvidiaTest(unittest.TestCase):
    def test_api_request(self):
        response={"choices":[{"message":{"content":json.dumps({"action":"answer","text":"hello"})}}]}
        with patch.dict("os.environ",{"NVIDIA_API_KEY":"fixture"}), patch.object(router,"_post",return_value=response) as post:
            result=router.call_cloud("nvidia",router.DEFAULT_MODELS["nvidia"],[],{"cloud_consent":True})
        self.assertEqual(json.loads(result)["text"],"hello")
        url,body,headers=post.call_args.args
        self.assertEqual(url,"https://integrate.api.nvidia.com/v1/chat/completions")
        self.assertEqual(body["model"],"nvidia/nemotron-3-ultra-550b-a55b")
        self.assertTrue(body["chat_template_kwargs"]["force_nonempty_content"])
        self.assertEqual(headers["Authorization"],"Bearer fixture")

    def test_consent_required(self):
        with patch.object(router,"_post") as post:
            with self.assertRaises(router.ModelError):
                router.call_cloud("nvidia","test",[],{"cloud_consent":False})
            post.assert_not_called()

    def test_selection(self):
        with tempfile.TemporaryDirectory() as folder, patch.object(router,"SETTINGS",Path(folder)/"settings.json"), patch.dict("os.environ",{"NVIDIA_API_KEY":"fixture"}):
            with self.assertRaises(ValueError):
                model_settings.select("nvidia")
            result=model_settings.select("nvidia",True,True)
            self.assertEqual(result["provider"],"nvidia")
            self.assertEqual(router.cloud_candidates(),["nvidia","ollama"])
            self.assertNotIn("fixture",router.SETTINGS.read_text())
            self.assertEqual(model_settings.select("ollama")["provider"],"ollama")
            self.assertFalse(router.configuration()["cloud_consent"])

    def test_missing_key(self):
        with patch.dict("os.environ",{"NVIDIA_API_KEY":""}):
            with self.assertRaisesRegex(ValueError,"NVIDIA_API_KEY"):
                model_settings.select("nvidia",True)
