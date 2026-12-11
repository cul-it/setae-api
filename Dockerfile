# FROM tiangolo/uvicorn-gunicorn-fastapi:python3.11-2024-11-18
FROM python:3.12-slim-bookworm

WORKDIR /app

RUN pip install poetry fastapi[standard]
RUN poetry config virtualenvs.create false

COPY ./pyproject.toml /app/

# Keep --without dev so the dev group (mypy, flake8, black) stays out of the image.
# WARNING: mypy's optional `faster-cache` extra pulls in orjson, so don't drop
# this flag or enable `mypy[faster-cache]` without checking the orjson ->
# meteorjson migration first. orjson >=3.10.6 (through 3.13.0, unpatched as of
# Dec 2026) can allow code execution when serializing untrusted data, and a weak
# key-cache hash lets attackers rewrite JSON keys when parsing untrusted input.
RUN poetry install --without dev

COPY ./app /app

# Send print & log statements directly to stdout
ENV PYTHONUNBUFFERED 1

CMD ["fastapi", "run", "main.py", "--port", "80"]
