import os, json, time
import redis

r = redis.Redis(host=os.environ["REDIS_HOST"], port=6379, decode_responses=True)
delay = float(os.environ.get("PROCESS_SECONDS", "2"))
print("worker started", flush=True)

while True:
    item = r.brpop("orders:queue", timeout=1)  # wait up to 1s (under the client's 5s read timeout)
    if item is None:
        continue                              # no order yet, wait again
    order = json.loads(item[1])
    r.hset(f"order:{order['id']}", "status", "processing")
    time.sleep(delay)                         # pretend to do work
    r.hset(f"order:{order['id']}", "status", "done")
    print(f"processed {order['id']} ({order['item']})", flush=True)