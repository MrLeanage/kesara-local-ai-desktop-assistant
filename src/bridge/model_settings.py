"""Explicit user-controlled model selection; credentials stay in process environment."""
import os
import model_router

def status():
    config = model_router.configuration()
    provider, model = model_router.chosen_model(config)
    return {"provider": provider, "model": model,
            "nvidia_key_available": bool(os.environ.get("NVIDIA_API_KEY", "").strip()),
            "fallback": config["fallback"] and config["fallback_provider"] == "ollama"}

def select(provider, consent=False, fallback=False):
    if provider not in ("ollama", "nvidia"):
        raise ValueError("Unsupported workspace engine")
    config = model_router.configuration()
    if provider == "nvidia":
        if consent is not True:
            raise ValueError("Explicit cloud consent required")
        if not os.environ.get("NVIDIA_API_KEY", "").strip():
            raise ValueError("Set NVIDIA_API_KEY in your local environment and restart Kesara")
        config["models"]["nvidia"] = model_router.DEFAULT_MODELS["nvidia"]
    config.update(provider=provider, cloud_consent=provider == "nvidia",
                  fallback=provider == "nvidia" and fallback is True,
                  fallback_provider="ollama")
    model_router.save_configuration(config)
    return status()
