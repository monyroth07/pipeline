# Start with slim Python 3.13 image
FROM python:3.13.18-slim

# Copy uv binary from official uv image (multi-stage build pattern)
COPY --from=ghcr.io/astral-sh/uv:latest /uv /bin/

# Set working directory
WORKDIR /app

# Add virtual environment to PATH so we can use installed packages
ENV PATH="/app/.venv/bin:$PATH"

# Copy dependency files first (better layer caching)
COPY "pyproject.toml" "uv.lock" ".python-version" ./
# Install dependencies first without building the project package
RUN uv sync --locked --no-install-project

# Copy the files needed to build and run the project
COPY README.md ./
COPY pipeline.py ./
COPY src ./src

# Install the project from the copied source
RUN uv sync --locked

# Set entry point
ENTRYPOINT ["uv", "run", "python", "pipeline.py"]