FROM python:3.12-slim AS builder
WORKDIR /app
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt
COPY . .
RUN useradd -ms /bin/bash appuser && chown -R appuser:appuser /app

FROM python:3.12-alpine
WORKDIR /app
COPY --from=builder /app /app
RUN chown -R appuser:appuser /app
USER appuser
EXPOSE 5000
HEALTHCHECK --interval=30s --timeout=5s --retries=3 CMD curl --fail http://localhost:5000/ || exit 1
CMD [ "uvicorn","main:app","--host","0.0.0.0","--port","5000"]