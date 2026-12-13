psql -f ./queries.sql

BI_URL="${BI_URL:-http://127.0.0.1:18082}"
BI_USER="${BI_USER:?missing BI_USER}"
BI_PASS="${BI_PASS:?missing BI_PASS}"

python3 - "$BI_URL" "$BI_USER" "$BI_PASS" "user_team02_amtarkhanov_taxi" <<'PY'
import http.cookiejar, json, sys, urllib.error, urllib.parse, urllib.request

bi_url, user, password, dash_title = sys.argv[1:5]
opener = urllib.request.build_opener(urllib.request.HTTPCookieProcessor(http.cookiejar.CookieJar()))

def req(method, path, body=None, headers=None):
    hdrs = dict(headers or {})
    data = json.dumps(body).encode() if body is not None else None
    if data is not None:
        hdrs["Content-Type"] = "application/json"
    r = urllib.request.Request(bi_url.rstrip("/") + path, data=data, headers=hdrs, method=method)
    try:
        with opener.open(r) as resp:
            return json.loads(resp.read().decode())
    except urllib.error.HTTPError as e:
        sys.stderr.write(f"{method} {path} -> {e.code}: {e.read().decode(errors='replace')}\n")
        raise

token = req("POST", "/api/v1/security/login", {"username": user, "password": password, "provider": "db"})["access_token"]
auth = {"Authorization": f"Bearer {token}", "Referer": bi_url.rstrip("/") + "/"}
auth["X-CSRFToken"] = req("GET", "/api/v1/security/csrf_token/", headers=auth)["result"]

dbs = req("GET", "/api/v1/database/?q=(page_size:100)", headers=auth)["result"]
db_id = next((d["id"] for d in dbs if "idp" in (d.get("database_name") or "").lower()), dbs[0]["id"])

def find_one(endpoint, col, val):
    q = urllib.parse.quote(json.dumps({"filters": [{"col": col, "opr": "eq", "value": val}]}))
    res = req("GET", f"{endpoint}?q={q}", headers=auth)["result"]
    return res[0]["id"] if res else None

ds_id = find_one("/api/v1/dataset/", "table_name", "team02_amtarkhanov_daily") or req(
    "POST", "/api/v1/dataset/",
    {"database": db_id, "schema": "team02", "table_name": "team02_amtarkhanov_daily"},
    headers=auth,
)["id"]

dash_id = find_one("/api/v1/dashboard/", "dashboard_title", dash_title) or req(
    "POST", "/api/v1/dashboard/",
    {"dashboard_title": dash_title, "published": True},
    headers=auth,
)["id"]

chart_name = "user_team02_amtarkhanov_daily_stats"
if not find_one("/api/v1/chart/", "slice_name", chart_name):
    req(
        "POST", "/api/v1/chart/",
        {
            "slice_name": chart_name,
            "viz_type": "table",
            "datasource_id": ds_id,
            "datasource_type": "table",
            "dashboards": [dash_id],
            "params": json.dumps({"all_columns": ["pickup_day", "trips", "revenue", "avg_dist"]}),
        },
        headers=auth,
    )
PY