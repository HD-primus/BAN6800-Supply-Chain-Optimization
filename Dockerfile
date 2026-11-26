
FROM python:3.12-slim

WORKDIR /app

# Install Python dependencies
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# Copy application files
COPY api.py .
COPY app.py .
COPY models/ ./models/
COPY reports/ ./reports/

# Expose application ports
EXPOSE 8000
EXPOSE 8501

# Default command: run the prediction API
CMD ["uvicorn", "api:app", "--host", "0.0.0.0", "--port", "8000"]
