# Multi-stage build for FastAPI backend
FROM python:3.11-slim AS base

# Set environment variables
ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PYTHONPATH=/app

# Install system dependencies
RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        gcc \
        postgresql-client \
        dumb-init \
    && rm -rf /var/lib/apt/lists/*

# Create working directory
WORKDIR /app


FROM base AS dependencies

# Copy requirements file
COPY requirements.txt .

# Upgrade pip and install dependencies
RUN pip install --upgrade pip && \
    pip install --no-cache-dir -r requirements.txt


FROM base AS runtime

# Copy dependencies from the dependencies stage
COPY --from=dependencies /usr/local/lib/python3.11/site-packages /usr/local/lib/python3.11/site-packages

# Copy source code
COPY . .

# Create non-root user
RUN useradd --create-home --shell /bin/bash --uid 1001 nextjs

# Change ownership of the app directory
RUN chown -R nextjs:nextjs /app
USER nextjs

# Expose port
EXPOSE 8000

# Add dumb-init as entrypoint for proper signal handling
ENTRYPOINT ["dumb-init", "--"]

# Run the application using Python module
CMD ["python", "-m", "uvicorn", "main:app", "--host", "0.0.0.0", "--port", "8000"]