import os
import time

from fastapi import FastAPI, HTTPException
from prometheus_client import Counter, Histogram, generate_latest, CONTENT_TYPE_LATEST
from starlette.responses import Response

app = FastAPI(title="Self-Healing Cloud Platform", version="1.0.0")

REQUEST_COUNT = Counter(
    "http_requests_total",
    "Total HTTP requests",
    ["method", "endpoint", "status"]
)

REQUEST_LATENCY = Histogram(
    "http_request_duration_seconds",
    "HTTP request latency"
)


@app.middleware("http")
async def monitor_requests(request, call_next):
    start = time.time()

    response = await call_next(request)

    REQUEST_COUNT.labels(
        request.method,
        request.url.path,
        response.status_code
    ).inc()

    REQUEST_LATENCY.observe(time.time() - start)

    return response


@app.get("/")
def home():
    return {
        "project": "Self-Healing Cloud Platform",
        "status": "running",
        "version": "1.0.0"
    }


@app.get("/health")
def health():
    return {"status": "healthy"}


@app.get("/metrics")
def metrics():
    return Response(
        generate_latest(),
        media_type=CONTENT_TYPE_LATEST
    )


@app.post("/simulate-crash")
def simulate_crash():
    if os.getenv("ENABLE_FAILURE_INJECTION") != "true":
        raise HTTPException(status_code=403, detail="Failure injection disabled")

    os._exit(1)
