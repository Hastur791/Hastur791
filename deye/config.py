"""Configuration loading for the Deye Cloud client.

Reads credentials from environment variables, optionally via a `.env`
file. Never hardcode real credentials here -- see .env.example.
"""
from __future__ import annotations

import os
from dataclasses import dataclass

try:
    from dotenv import load_dotenv

    load_dotenv()
except ImportError:
    pass  # python-dotenv is optional; env vars can be set another way

REGION_HOSTS = {
    "eu": "https://eu1-developer.deyecloud.com/v1.0",
    "us": "https://us1-developer.deyecloud.com/v1.0",
}

REQUIRED_ENV_VARS = ("DEYE_APP_ID", "DEYE_APP_SECRET", "DEYE_EMAIL", "DEYE_PASSWORD")


@dataclass
class DeyeConfig:
    app_id: str
    app_secret: str
    email: str
    password: str
    company_id: str = "0"
    region: str = "eu"

    @property
    def base_url(self) -> str:
        try:
            return REGION_HOSTS[self.region]
        except KeyError:
            raise ValueError(
                f"Unknown DEYE_REGION '{self.region}', expected one of {list(REGION_HOSTS)}"
            ) from None

    @classmethod
    def from_env(cls) -> "DeyeConfig":
        missing = [name for name in REQUIRED_ENV_VARS if not os.environ.get(name)]
        if missing:
            raise RuntimeError(
                "Missing required environment variables: "
                + ", ".join(missing)
                + ". Copy .env.example to .env and fill them in."
            )
        return cls(
            app_id=os.environ["DEYE_APP_ID"],
            app_secret=os.environ["DEYE_APP_SECRET"],
            email=os.environ["DEYE_EMAIL"],
            password=os.environ["DEYE_PASSWORD"],
            company_id=os.environ.get("DEYE_COMPANY_ID", "0"),
            region=os.environ.get("DEYE_REGION", "eu").strip().lower(),
        )
