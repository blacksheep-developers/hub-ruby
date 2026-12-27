"""A stand-in for the Hub, for testing the libraries: ``python server.py PORT``.

It knows the API description and refuses any request that does not fit it. Every answer is made
from the description too, so a library that reads one wrong fails its tests. A key ending in
``_empty`` gets null for everything that may be null.

Contacts 1 to 5 exist for paging, and a few numbers act up on purpose:
``GET 404`` is not there, ``GET 429`` is busy once, ``DELETE 502`` always fails and counts its
tries, and creating a contact called Flaky fails once and then wants the same key back.
"""

from __future__ import annotations

import json
import re
import sys
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
from typing import Any
from urllib.parse import parse_qsl, urlsplit

SPEC = json.loads((Path(__file__).parents[1] / "openapi.json").read_text(encoding="utf-8"))
BASE = "/api/developer/v1"
ROUTES = [(re.compile(re.sub(r"\{\w+\}", r"([^/]+)", path) + "$"), path, methods)
          for path, methods in SPEC["paths"].items()]
#: Fixed paths before ones with a number in them.
ROUTES.sort(key=lambda r: r[1].count("{"))
SEEN: dict[str, Any] = {}


def schema(raw: dict[str, Any]) -> dict[str, Any]:
    if "$ref" in raw:
        return SPEC["components"]["schemas"][raw["$ref"].rsplit("/", 1)[-1]]
    return raw


def sample(raw: dict[str, Any], empty: bool, name: str = "") -> Any:
    if "anyOf" in raw:
        if empty:
            return None
        raw = next(r for r in raw["anyOf"] if r.get("type") != "null")
    raw = schema(raw)
    if name == "next_cursor":
        return None
    if "const" in raw:
        return raw["const"]
    if raw.get("enum"):
        return raw["enum"][0]
    kind = raw.get("type")
    if kind == "array":
        return [] if empty else [sample(raw["items"], empty)]
    if kind == "object":
        return {k: sample(v, empty, k) for k, v in raw.get("properties", {}).items()}
    if kind == "string":
        return {"date": "2027-03-04", "date-time": "2027-03-04T15:30:00-06:00"}.get(
            raw.get("format", ""), "Zoë & Co")
    return {"integer": 7, "number": 1.5, "boolean": True}[kind]


def problem(value: Any, raw: dict[str, Any], where: str) -> str | None:
    """Why this value does not fit, or nothing."""
    if "anyOf" in raw:
        tries = [problem(value, r, where) for r in raw["anyOf"]]
        return None if None in tries else tries[0]
    raw = schema(raw)
    kind = raw.get("type")
    good = {"null": value is None, "string": isinstance(value, str),
            "integer": isinstance(value, int) and not isinstance(value, bool),
            "number": isinstance(value, int | float) and not isinstance(value, bool),
            "boolean": isinstance(value, bool), "array": isinstance(value, list),
            "object": isinstance(value, dict)}.get(str(kind), True)
    if not good:
        return f"{where} is not {kind}: {value!r}"
    if raw.get("enum") and value not in raw["enum"]:
        return f"{where} is not one of the choices: {value!r}"
    if raw.get("format") == "date-time" and not re.match(
            r"\d{4}-\d\d-\d\dT\d\d:\d\d(:\d\d(\.\d+)?)?(Z|[+-]\d\d:\d\d)$", value):
        return f"{where} is not a time with a zone: {value!r}"
    if raw.get("format") == "date" and not re.match(r"\d{4}-\d\d-\d\d$", value):
        return f"{where} is not a date: {value!r}"
    if kind == "array":
        found = [problem(v, raw["items"], f"{where}[]") for v in value]
        return next((f for f in found if f), None)
    if kind == "object" and "properties" in raw:
        for name in raw.get("required", ()):
            if name not in value:
                return f"{where}.{name} is missing"
        for name, inner in value.items():
            if name not in raw["properties"]:
                return f"{where}.{name} is not a value we know"
            if why := problem(inner, raw["properties"][name], f"{where}.{name}"):
                return why
    return None


def from_text(text: str, raw: dict[str, Any]) -> Any:
    kinds = {r.get("type") for r in raw.get("anyOf", [raw])}
    if "integer" in kinds and re.fullmatch(r"-?\d+", text):
        return int(text)
    if "boolean" in kinds and text in ("true", "false"):
        return text == "true"
    return text


class Hub(BaseHTTPRequestHandler):
    protocol_version = "HTTP/1.1"

    def log_message(self, *_args: Any) -> None:
        pass

    def answer(self, status: int, body: Any = None, **headers: str) -> None:
        raw = b"" if body is None else json.dumps(body, ensure_ascii=False).encode()
        self.send_response(status)
        for name, value in {"Content-Length": str(len(raw)), "X-Request-Id": "req_mock",
                            "Content-Type": "application/json"} .items():
            if status != 204 or name == "X-Request-Id":
                self.send_header(name, value)
        for name, value in headers.items():
            self.send_header(name.replace("_", "-"), value)
        self.end_headers()
        self.wfile.write(raw)

    def refuse(self, status: int, code: str, message: str, field: str | None = None,
               **headers: str) -> None:
        self.answer(status, {"error": {"code": code, "message": message, "field": field,
                                       "request_id": "req_mock"}}, **headers)

    def handle_any(self) -> None:
        raw = self.rfile.read(int(self.headers.get("Content-Length") or 0))
        url = urlsplit(self.path)
        key = (self.headers.get("Authorization") or "").removeprefix("Bearer ")
        if not key.startswith("bsk_test_"):
            return self.refuse(401, "unauthenticated", "That key does not work.")
        if not self.headers.get("User-Agent", "").startswith("blacksheep-hub-"):
            return self.refuse(422, "validation_failed", "No library name was sent.")
        path = url.path.removeprefix(BASE)
        verb = self.command.lower()
        for pattern, name, methods in ROUTES:
            found = pattern.match(path)
            if found and verb in methods:
                return self.act(methods[verb], name, list(found.groups()), url.query, raw, key)
        return self.refuse(404, "not_found", f"No {self.command} {path}.")

    def act(self, op: dict[str, Any], name: str, ids: list[str], query: str, raw: bytes,
            key: str) -> None:
        params = {(p["in"], p["name"]): p for p in op.get("parameters", [])}
        for value in ids:
            if not value.isdigit():
                return self.refuse(422, "validation_failed", f"{value!r} is not a number.")
        asked = dict(parse_qsl(query, keep_blank_values=True))
        for param, text in asked.items():
            if ("query", param) not in params:
                return self.refuse(422, "validation_failed", f"No {param} to ask for.", param)
            rules = params["query", param]["schema"]
            if why := problem(from_text(text, rules), rules, param):
                return self.refuse(422, "validation_failed", why, param)
        idem = self.headers.get("Idempotency-Key")
        if ("header", "Idempotency-Key") in params and not idem:
            return self.refuse(422, "validation_failed", "No Idempotency-Key was sent.")
        body: Any = None
        if "requestBody" in op:
            body = json.loads(raw or b"null")
            rules = op["requestBody"]["content"]["application/json"]["schema"]
            if why := problem(body, rules, "body"):
                return self.refuse(422, "validation_failed", why, "body")
        elif raw:
            return self.refuse(422, "validation_failed", "A body was sent where none belongs.")
        if name.startswith("/contacts") and self.special(ids, asked, body, idem):
            return None
        status, good = next((int(s), r) for s, r in op["responses"].items() if s[0] == "2")
        shape = good.get("content", {}).get("application/json", {}).get("schema")
        return self.answer(status, sample(shape, key.endswith("_empty")) if shape else None)

    def special(self, ids: list[str], asked: dict[str, str], body: Any, idem: str | None) -> bool:
        """The contacts that behave. True when it answered."""
        shape = {"$ref": "#/components/schemas/Contact"}
        what = f"{self.command} {ids[0] if ids else ''}".strip()
        if what == "GET 404":
            self.refuse(404, "not_found", "We could not find that contact.", "contact_id")
        elif what == "GET 429" and not SEEN.pop("busy", False):
            SEEN["busy"] = True
            self.refuse(429, "rate_limited", "Too many calls.", Retry_After="1")
        elif what == "DELETE 502":
            SEEN["tries"] = SEEN.get("tries", 0) + 1
            self.refuse(502, "server_error", f"try {SEEN['tries']}")
            if SEEN["tries"] > 1:
                sys.stderr.write("DELETE was sent again\n")
        elif what == "POST" and body.get("first_name") == "Flaky" and "flaky" not in SEEN:
            SEEN["flaky"] = idem
            self.refuse(502, "server_error", "Lost it.")
        elif what == "POST" and body.get("first_name") == "Flaky" and SEEN.pop("flaky") != idem:
            self.refuse(422, "validation_failed", "The second try had another key.")
        elif what == "POST" or (what.startswith("PATCH") and ids[0] == "3"):
            # What was sent comes back, so a test can see what arrived.
            self.answer(201 if what == "POST" else 200, {**sample(shape, False), **body, "id": 3})
        elif what == "GET" and self.path.split("?")[0].endswith("/contacts"):
            size, start = int(asked.get("limit", 2)), int(asked.get("cursor", 0))
            rows = [{**sample(shape, False), "id": i} for i in range(1, 6)][start:start + size]
            more = str(start + size) if start + size < 5 else None
            self.answer(200, {"data": rows, "next_cursor": more})
        else:
            return False
        return True

    do_GET = do_POST = do_PATCH = do_DELETE = do_PUT = handle_any  # noqa: N815


if __name__ == "__main__":
    ThreadingHTTPServer(("127.0.0.1", int(sys.argv[1])), Hub).serve_forever()
