# Dockerfile for DOCX_PDF_API with high-resolution Mermaid support
FROM python:3.11-slim

# Set working directory
WORKDIR /app

# Install system dependencies for Cairo and other libraries
# Handle different package names across Debian versions
RUN apt-get update && apt-get install -y \
    build-essential \
    libcairo2-dev \
    libpango1.0-dev \
    libffi-dev \
    shared-mime-info \
    pandoc \
    curl \
    && (apt-get install -y libgdk-pixbuf-2.0-dev || apt-get install -y libgdk-pixbuf2.0-dev || true) \
    && (apt-get install -y libpango-1.0-0 || apt-get install -y libpango1.0-0 || true) \
    && (apt-get install -y libharfbuzz0b || apt-get install -y libharfbuzz-dev || true) \
    && (apt-get install -y libpangoft2-1.0-0 || apt-get install -y libpangoft2-1.0-0 || true) \
    && rm -rf /var/lib/apt/lists/*

# Copy requirements first for better caching
COPY requirements.txt .

# Install Python dependencies
RUN pip install --no-cache-dir --upgrade pip && \
    pip install --no-cache-dir -r requirements.txt

# Copy application code
COPY api.py .

# Create non-root user for security
RUN useradd -m -u 1000 appuser && chown -R appuser:appuser /app
USER appuser

# Expose port
EXPOSE 8000

# Health check
HEALTHCHECK --interval=30s --timeout=30s --start-period=5s --retries=3 \
    CMD curl -f http://localhost:8000/health || exit 1

# Start the application
CMD ["python", "-m", "uvicorn", "api:app", "--host", "0.0.0.0", "--port", "8000"]
