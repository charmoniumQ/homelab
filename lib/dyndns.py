import sys
import pathlib
import json
import logging
import retry
import requests

logging.basicConfig()
requests_get = retry.retry(exceptions=requests.exceptions.RequestException, tries=10, delay=10)(requests.get)

cfg = json.loads(pathlib.Path(sys.argv[1]).read_text())
ip = requests_get(cfg["ipProvider"]).text.strip()
if cfg["protocol"] == "namecheap":
    password = pathlib.Path(cfg["passwordFile"]).read_text()
    for host in cfg["hosts"]:
        print(f"Updating {host}.{cfg['domain']} @ {cfg['server']} -> {ip} with {cfg['protocol']}")
        print(requests_get(
            f"https://{cfg['server']}/update",
            params={
                "host": host,
                "domain": cfg["domain"],
                "password": password,
                "ip": ip,
            },
        ).text)
else:
    raise NotImplementedError(f"{cfg['protocol']} is not implemented")
