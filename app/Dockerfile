FROM python:3.12-slim
WORKDIR /app
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt
COPY app.py .
USER 10001
EXPOSE 8080
# one worker keeps Prometheus counters consistent
CMD ["gunicorn","-b","0.0.0.0:8080","-w","1","--threads","8","app:app"]
