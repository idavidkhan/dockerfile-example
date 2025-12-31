# =========================
# Stage 1: Builder
# =========================
FROM python:3.9-slim AS builder

WORKDIR /app/backend

# System dependencies needed to build mysqlclient
RUN apt-get update \
    && apt-get install -y gcc default-libmysqlclient-dev pkg-config \
    && rm -rf /var/lib/apt/lists/*

# Copy dependency file first (cache friendly)
COPY requirements.txt .

# Install Python dependencies into a virtual directory
RUN pip install --no-cache-dir --prefix=/install -r requirements.txt


# =========================
# Stage 2: Runtime
# =========================
FROM python:3.9-slim

WORKDIR /app/backend

# Install only runtime OS deps (NO gcc)
RUN apt-get update \
    && apt-get install -y default-libmysqlclient-dev \
    && rm -rf /var/lib/apt/lists/*

# Copy installed Python packages from builder
COPY --from=builder /install /usr/local

# Copy application code
COPY . .

EXPOSE 8000

CMD ["python", "manage.py", "runserver", "0.0.0.0:8000"]
