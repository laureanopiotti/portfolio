import os, json, time
import redis

r = redis.Redis(host=os.environ["REDIS_HOST"], port=6379, decode_responses=True)
delay = float(os.environ.get("PROCESS_SECONDS", "2"))
print("worker started", flush=True)

while True:
    _, raw = r.brpop("orders:queue")          # waits until an order arrives
    order = json.loads(raw)
    r.hset(f"order:{order['id']}", "status", "processing")
    time.sleep(delay)                         # pretend to do work
    r.hset(f"order:{order['id']}", "status", "done")
    print(f"processed {order['id']} ({order['item']})", flush=True)