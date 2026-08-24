"""Thin client for the Deye Cloud Open API (https://developer.deyecloud.com).

Covers auth (token fetch + on-disk caching) and the station/device
endpoints this project's analysis needs. Endpoints and payload shapes
follow Deye's official sample code:
https://github.com/DeyeCloudDevelopers/deye-openapi-client-sample-code
"""
from __future__ import annotations

import hashlib
import json
import time
from pathlib import Path
from typing import Any

import requests

from .config import DeyeConfig

DEFAULT_TOKEN_CACHE = Path(".deye_token.json")


class DeyeAPIError(RuntimeError):
    def __init__(self, status_code: int, payload: Any):
        self.status_code = status_code
        self.payload = payload
        super().__init__(f"Deye API error (HTTP {status_code}): {payload}")


class DeyeClient:
    def __init__(self, config: DeyeConfig, token_cache_path: Path = DEFAULT_TOKEN_CACHE):
        self.config = config
        self.token_cache_path = token_cache_path
        self._token: str | None = None
        self._token_expires_at: float = 0.0

    # -- auth -----------------------------------------------------------

    def _hashed_password(self) -> str:
        return hashlib.sha256(self.config.password.encode("utf-8")).hexdigest()

    def _load_cached_token(self) -> bool:
        if not self.token_cache_path.exists():
            return False
        try:
            cached = json.loads(self.token_cache_path.read_text())
        except (json.JSONDecodeError, OSError):
            return False
        if cached.get("expires_at", 0) - 60 <= time.time():
            return False
        self._token = cached.get("token")
        self._token_expires_at = cached.get("expires_at", 0)
        return bool(self._token)

    def _store_token(self, token: str, expires_in: int | None) -> None:
        self._token = token
        self._token_expires_at = time.time() + (expires_in or 3600)
        self.token_cache_path.write_text(
            json.dumps({"token": token, "expires_at": self._token_expires_at})
        )

    def _fetch_token(self) -> str:
        url = f"{self.config.base_url}/account/token?appId={self.config.app_id}"
        body = {
            "appSecret": self.config.app_secret,
            "email": self.config.email,
            "companyId": self.config.company_id,
            "password": self._hashed_password(),
        }
        resp = requests.post(url, headers={"Content-Type": "application/json"}, json=body, timeout=30)
        payload = resp.json()
        token = payload.get("accessToken") or payload.get("access_token")
        if not resp.ok or not token:
            raise DeyeAPIError(resp.status_code, payload)
        expires_in = payload.get("expiresIn") or payload.get("expires_in")
        self._store_token(token, expires_in)
        return token

    def _ensure_token(self) -> str:
        if self._token and self._token_expires_at - 60 > time.time():
            return self._token
        if self._load_cached_token():
            return self._token
        return self._fetch_token()

    # -- low-level request ------------------------------------------------

    def _post(self, path: str, body: dict, retry_on_auth_error: bool = True) -> dict:
        token = self._ensure_token()
        url = f"{self.config.base_url}{path}"
        headers = {"Content-Type": "application/json", "Authorization": f"Bearer {token}"}
        resp = requests.post(url, headers=headers, json=body, timeout=30)
        payload = resp.json()
        auth_failed = resp.status_code in (401, 403) or str(payload.get("code")) in ("1002", "1003")
        if auth_failed and retry_on_auth_error:
            self._token = None
            self.token_cache_path.unlink(missing_ok=True)
            return self._post(path, body, retry_on_auth_error=False)
        if not resp.ok:
            raise DeyeAPIError(resp.status_code, payload)
        return payload

    # -- station endpoints --------------------------------------------------

    def station_list(self, page: int = 1, size: int = 50) -> dict:
        return self._post("/station/list", {"page": page, "size": size})

    def station_list_with_device(self, device_type: str, page: int = 1, size: int = 50) -> dict:
        """device_type: INVERTER, MICRO_INVERTER, COLLECTOR, BATTERY, MECD,
        METER, RELAY_BOX, OPTIMIZER, or PV_MODULE."""
        return self._post(
            "/station/listWithDevice", {"page": page, "size": size, "deviceType": device_type}
        )

    def station_latest(self, station_id: int) -> dict:
        return self._post("/station/latest", {"stationId": station_id})

    def station_history(self, station_id: int, granularity: int, start_at: str, end_at: str) -> dict:
        """granularity: 1=frame (startAt='yyyy-MM-dd'), 2=day (up to 31 days),
        3=month (up to 12 months, 'yyyy-MM'), 4=year ('yyyy')."""
        return self._post(
            "/station/history",
            {
                "stationId": station_id,
                "granularity": granularity,
                "startAt": start_at,
                "endAt": end_at,
            },
        )

    def station_devices(self, station_ids: list[int], page: int = 1, size: int = 50) -> dict:
        return self._post("/station/device", {"page": page, "size": size, "stationIds": station_ids})

    # -- device endpoints ----------------------------------------------------

    def device_list(self, page: int = 1, size: int = 50) -> dict:
        return self._post("/device/list", {"page": page, "size": size})

    def device_latest(self, device_sns: list[str]) -> dict:
        """Up to 10 device serial numbers per call."""
        return self._post("/device/latest", {"deviceList": device_sns[:10]})

    def device_measure_points(self, device_sn: str) -> dict:
        return self._post("/device/measurePoints", {"deviceSn": device_sn})

    def device_history(
        self,
        device_sn: str,
        granularity: int,
        start_at: str,
        end_at: str | None = None,
        measure_points: list[str] | None = None,
    ) -> dict:
        """granularity 1 (frame, single day) requires measure_points, obtained
        from device_measure_points(). 2/3/4 behave like station_history."""
        body: dict[str, Any] = {"deviceSn": device_sn, "granularity": granularity, "startAt": start_at}
        if end_at:
            body["endAt"] = end_at
        if measure_points:
            body["measurePoints"] = measure_points
        return self._post("/device/history", body)
