import os, json, uuid
import redis
from fastapi import FastAPI, HTTPException
from prometheus_fastapi_instrumentator import Instrumentator

r = redis.Redis(host=os.environ["REDIS_HOST"], port=6379, decode_responses=True,
                socket_connect_timeout=1, socket_timeout=1)   # fail fast, don't hang
app = FastAPI()
Instrumentator().instrument(app).expose(app)   # GET /metrics: request count, errors, latency per route

@app.get("/healthz")            # liveness: process alive
def healthz():
    return {"ok": True}

@app.get("/ready")              # readiness: app started (no dependency check)
def ready():
    return {"ready": True}

@app.post("/orders")
def create_order(item: str = "book"):
    try:
        oid = uuid.uuid4().hex[:8]
        r.hset(f"order:{oid}", mapping={"item": item, "status": "queued"})
        r.lpush("orders:queue", json.dumps({"id": oid, "item": item}))
        return {"id": oid, "status": "queued"}
    except redis.exceptions.RedisError:
        raise HTTPException(status_code=503, detail="queue unavailable, try again")

@app.get("/orders/{oid}")
def get_order(oid: str):
    try:
        return r.hgetall(f"order:{oid}") or {"error": "not found"}
    except redis.exceptions.RedisError:
        raise HTTPException(status_code=503, detail="store unavailable, try again")

@app.get("/fail")               # demo only: always fails, so `make break` can fire the error alert
def fail():
    raise HTTPException(status_code=500, detail="simulated failure")