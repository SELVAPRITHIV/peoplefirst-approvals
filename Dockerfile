FROM python:3.12-slim
 
# Application directory
WORKDIR /app
 
# Build information
ARG GIT_SHA=local
ENV GIT_SHA=${GIT_SHA}
ENV PORT=8080
ENV PYTHONDONTWRITEBYTECODE=1
ENV PYTHONUNBUFFERED=1
 
# Install dependencies
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt
 
# Copy application source
COPY app/ .
 
# Create non-root user
RUN useradd --create-home --uid 10001 appuser \
&& chown -R appuser:appuser /app
 
USER appuser
 
# Application port
EXPOSE 8080
 
# Health check
HEALTHCHECK --interval=30s --timeout=5s --start-period=10s --retries=3 \
    CMD python -c "import urllib.request; urllib.request.urlopen('http://127.0.0.1:8080/health', timeout=3)" || exit 1
 
# Start FastAPI
CMD ["sh", "-c", "uvicorn main:app --host 0.0.0.0 --port ${PORT}"]
