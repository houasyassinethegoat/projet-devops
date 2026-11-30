ARG PYTHON_VERSION=3.12

# ---------- Étape 1 : build + tests ----------
FROM python:${PYTHON_VERSION}-slim AS build
WORKDIR /app
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt
COPY app ./app
COPY tests ./tests
RUN python -m pytest -q

# ---------- Étape 2 : image finale ----------
FROM python:${PYTHON_VERSION}-slim
ARG APP_VERSION=1.0.0
ENV PYTHONUNBUFFERED=1 APP_VERSION=${APP_VERSION}
WORKDIR /app
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt
COPY app ./app
COPY tests ./tests
COPY scripts/smoke_test.py ./smoke_test.py
RUN useradd -m appuser && chown -R appuser /app
USER appuser
EXPOSE 3000
CMD ["python", "-m", "app.main"]