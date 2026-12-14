FROM node:24-slim AS frontend

WORKDIR /src/Frontend

RUN npm i -g pnpm@12.10.1

COPY Frontend/package.json Frontend/pnpm-lock.yaml ./
RUN pnpm install --frozen-lockfile

COPY Frontend/ ./
RUN pnpm build


FROM python:3.12-slim

ENV PYTHONUNBUFFERED=1

RUN pip install --no-cache-dir uv

WORKDIR /app/Backend-API

COPY Backend-API/pyproject.toml Backend-API/uv.lock ./
RUN uv sync --frozen --no-dev

COPY Backend-API/ ./
COPY --from=frontend /src/Frontend/dist /app/Frontend/dist

ENV PATH="/app/Backend-API/.venv/bin:$PATH"

EXPOSE 8000

CMD ["sh", "-c", "uvicorn app.main:app --host 0.0.0.0 --port ${PORT:-8000}"]
