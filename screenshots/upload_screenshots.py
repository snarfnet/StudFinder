import jwt, time, requests, os, hashlib

KEY_ID = "WDXGY9WX55"
ISSUER_ID = "2be0734f-943a-4d61-9dc9-5d9045c46fec"
KEY_PATH = "C:/Users/Windows/Downloads/AuthKey_WDXGY9WX55.p8"
BASE = "https://api.appstoreconnect.apple.com/v1"
VERSION_ID = ""  # ← setup_asc.py実行後にversion_idを入れる

with open(KEY_PATH) as f:
    key = f.read()

def get_token():
    return jwt.encode(
        {"iss": ISSUER_ID, "iat": int(time.time()), "exp": int(time.time()) + 1200, "aud": "appstoreconnect-v1"},
        key, algorithm="ES256", headers={"kid": KEY_ID}
    )

def api(method, path, **kwargs):
    url = f"{BASE}{path}" if path.startswith("/") else path
    headers = {"Authorization": f"Bearer {get_token()}", "Content-Type": "application/json"}
    r = requests.request(method, url, headers=headers, **kwargs)
    print(f"  {method} {path} -> {r.status_code}")
    if r.status_code >= 400:
        print(f"    ERROR: {r.text[:500]}")
    return r

def upload_set(loc_id, display_type, prefix):
    print(f"\n=== Create Screenshot Set ({display_type}) for {loc_id} ===")
    r = api("POST", "/appScreenshotSets", json={"data": {
        "type": "appScreenshotSets",
        "attributes": {"screenshotDisplayType": display_type},
        "relationships": {
            "appStoreVersionLocalization": {
                "data": {"type": "appStoreVersionLocalizations", "id": loc_id}
            }
        }
    }})
    if r.status_code != 201:
        return
    set_id = r.json()["data"]["id"]
    print(f"  Set ID: {set_id}")

    screenshots_dir = "C:/Users/Windows/StudFinder/screenshots"
    files = sorted([f for f in os.listdir(screenshots_dir) if f.startswith(prefix) and f.endswith(".png")])

    for fname in files:
        filepath = os.path.join(screenshots_dir, fname)
        filesize = os.path.getsize(filepath)
        with open(filepath, "rb") as f:
            data = f.read()
        checksum = hashlib.md5(data).hexdigest()

        print(f"\n  Upload {fname} ({filesize} bytes)")
        r = api("POST", "/appScreenshots", json={"data": {
            "type": "appScreenshots",
            "attributes": {"fileName": fname, "fileSize": filesize},
            "relationships": {
                "appScreenshotSet": {"data": {"type": "appScreenshotSets", "id": set_id}}
            }
        }})
        if r.status_code != 201:
            continue

        ss_data = r.json()["data"]
        ss_id = ss_data["id"]
        upload_ops = ss_data["attributes"]["uploadOperations"]

        for op in upload_ops:
            url = op["url"]
            offset = op["offset"]
            length = op["length"]
            req_headers = {h["name"]: h["value"] for h in op["requestHeaders"]}
            chunk = data[offset:offset + length]
            r2 = requests.put(url, headers=req_headers, data=chunk)
            print(f"    PUT chunk offset={offset} -> {r2.status_code}")

        api("PATCH", f"/appScreenshots/{ss_id}", json={"data": {
            "type": "appScreenshots", "id": ss_id,
            "attributes": {"uploaded": True, "sourceFileChecksum": checksum}
        }})

# Get localization IDs
r = api("GET", f"/appStoreVersions/{VERSION_ID}/appStoreVersionLocalizations?limit=10")
locs = r.json()["data"]
ja_loc = None
en_loc = None
for loc in locs:
    locale = loc["attributes"]["locale"]
    if "ja" in locale: ja_loc = loc["id"]
    if "en" in locale: en_loc = loc["id"]

print(f"JA loc: {ja_loc}")
print(f"EN loc: {en_loc}")

# Upload for JA
if ja_loc:
    upload_set(ja_loc, "APP_IPHONE_67", "hq_iphone_")
    upload_set(ja_loc, "APP_IPAD_PRO_129", "hq_ipad_")
    upload_set(ja_loc, "APP_IPAD_PRO_3GEN_129", "hq_ipad_")

# Upload for EN
if en_loc:
    upload_set(en_loc, "APP_IPHONE_67", "hq_iphone_")
    upload_set(en_loc, "APP_IPAD_PRO_129", "hq_ipad_")
    upload_set(en_loc, "APP_IPAD_PRO_3GEN_129", "hq_ipad_")

print("\n=== All screenshots uploaded! ===")
