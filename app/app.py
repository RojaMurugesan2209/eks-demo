import hashlib, os, socket, time
from flask import Flask, Response, jsonify, request
from prometheus_client import Counter, Histogram, generate_latest, CONTENT_TYPE_LATEST

app = Flask(__name__)
REQS = Counter("http_requests_total", "Requests", ["path", "status"])
LAT = Histogram("http_request_duration_seconds", "Latency", ["path"])

@app.before_request
def start():
    request.start = time.time()

@app.after_request
def record(resp):
    path = request.url_rule.rule if request.url_rule else "other"
    if path not in ("/metrics", "/healthz"):
        REQS.labels(path, resp.status_code).inc()
        LAT.labels(path).observe(time.time() - request.start)
    return resp

@app.get("/")
def home():
    return jsonify(message="Hello from EKS", pod=socket.gethostname(),
                   version=os.getenv("APP_VERSION", "dev"))

@app.get("/work")
def work():
    hashlib.pbkdf2_hmac("sha256", b"load", b"salt", 50_000)
    return jsonify(pod=socket.gethostname())

@app.get("/healthz")
def health():
    return "ok"

@app.get("/metrics")
def metrics():
    return Response(generate_latest(), mimetype=CONTENT_TYPE_LATEST)
