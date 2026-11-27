# ==========================================
# STAGE 1: Builder (Dependencies install & compile)
# ==========================================
FROM ghcr.io/astral-sh/uv:python3.11-bookworm-slim AS builder

# 1. Bytecode compile karein (faster startup) aur copy mode set karein (Docker cache ke liye)
ENV UV_COMPILE_BYTECODE=1 \
    UV_LINK_MODE=copy

WORKDIR /app

# 2. Pehle sirf lockfile aur pyproject.toml mount karke dependencies install karein
# Isse agar aap sirf main.py edit karein, toh Docker dependencies dobara download nahi karega
RUN --mount=type=cache,target=/root/.cache/uv \
    --mount=type=bind,source=uv.lock,target=uv.lock \
    --mount=type=bind,source=pyproject.toml,target=pyproject.toml \
    uv sync --frozen --no-install-project --no-dev

# 3. Ab apna actual application code copy karein
COPY main.py /app/

# ==========================================
# STAGE 2: Runtime (Clean, Secure, Lightweight)
# ==========================================
FROM python:3.11-slim-bookworm AS runtime

# Security: Root user par app kabhi mat chalayein
RUN groupadd --system --gid 999 appgroup \
    && useradd --system --gid 999 --uid 999 --create-home appuser

WORKDIR /app

# Sirf ready .venv aur app code builder stage se copy karein
COPY --from=builder --chown=appuser:appgroup /app /app

# Virtual environment ko default PATH mein daalein (ab 'uv run' ki zaroorat nahi)
ENV PATH="/app/.venv/bin:$PATH"

# Non-root user par switch karein
USER appuser

EXPOSE 8000

# Production command (0.0.0.0 zaroori hai taaki container ke bahar se traffic aa sake)
CMD ["uvicorn", "main:app", "--host", "0.0.0.0", "--port", "8000"]
