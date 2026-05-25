import jwt, time, requests, json

KEY_ID = "WDXGY9WX55"
ISSUER_ID = "2be0734f-943a-4d61-9dc9-5d9045c46fec"
KEY_PATH = "C:/Users/Windows/Downloads/AuthKey_WDXGY9WX55.p8"
APP_ID = ""  # ← App Store ConnectでApp作成後にIDを入れる
BASE = "https://api.appstoreconnect.apple.com/v1"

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

# Step 1: Get IDs
print("=== Step 1: Get IDs ===")
r = api("GET", f"/apps/{APP_ID}/appInfos?limit=5")
info_id = r.json()["data"][0]["id"]
print(f"  appInfo ID: {info_id}")

r = api("GET", f"/apps/{APP_ID}/appStoreVersions?limit=5")
versions = r.json()["data"]
version_id = versions[0]["id"] if versions else None
print(f"  version ID: {version_id}")

# Step 2: Category
print("\n=== Step 2: Category (UTILITIES) ===")
api("PATCH", f"/appInfos/{info_id}", json={"data": {
    "type": "appInfos", "id": info_id,
    "relationships": {"primaryCategory": {"data": {"type": "appCategories", "id": "UTILITIES"}}}
}})

# Step 3: Content Rights
print("\n=== Step 3: Content Rights ===")
api("PATCH", f"/apps/{APP_ID}", json={"data": {
    "type": "apps", "id": APP_ID,
    "attributes": {"contentRightsDeclaration": "DOES_NOT_USE_THIRD_PARTY_CONTENT"}
}})

# Step 4: Copyright
print("\n=== Step 4: Copyright ===")
if version_id:
    api("PATCH", f"/appStoreVersions/{version_id}", json={"data": {
        "type": "appStoreVersions", "id": version_id,
        "attributes": {"copyright": "2026 tokyonasu"}
    }})

# Step 5: Age Rating
print("\n=== Step 5: Age Rating ===")
r = api("GET", f"/appInfos/{info_id}/ageRatingDeclaration")
if r.status_code == 200:
    ard_id = r.json()["data"]["id"]
    api("PATCH", f"/ageRatingDeclarations/{ard_id}", json={"data": {
        "type": "ageRatingDeclarations", "id": ard_id,
        "attributes": {
            "sexualContentGraphicAndNudity": "NONE",
            "gamblingSimulated": "NONE",
            "violenceRealisticProlongedGraphicOrSadistic": "NONE",
            "matureOrSuggestiveThemes": "NONE",
            "alcoholTobaccoOrDrugUseOrReferences": "NONE",
            "medicalOrTreatmentInformation": "NONE",
            "contests": "NONE",
            "violenceRealistic": "NONE",
            "gunsOrOtherWeapons": "NONE",
            "violenceCartoonOrFantasy": "NONE",
            "sexualContentOrNudity": "NONE",
            "horrorOrFearThemes": "NONE",
            "profanityOrCrudeHumor": "NONE",
            "lootBox": False,
            "unrestrictedWebAccess": False,
            "gambling": False,
            "ageAssurance": False,
            "messagingAndChat": False,
            "parentalControls": False,
            "advertising": False,
            "healthOrWellnessTopics": False,
            "userGeneratedContent": False
        }
    }})

# Step 6: Privacy Policy URL
print("\n=== Step 6: Privacy Policy URL ===")
r = api("GET", f"/appInfos/{info_id}/appInfoLocalizations?limit=10")
for il in r.json().get("data", []):
    locale = il["attributes"]["locale"]
    api("PATCH", f"/appInfoLocalizations/{il['id']}", json={"data": {
        "type": "appInfoLocalizations", "id": il["id"],
        "attributes": {"privacyPolicyUrl": "https://snarfnet.github.io/"}
    }})

# Step 7: Version Localizations
print("\n=== Step 7: Version Localizations ===")

ja_desc = (
    "スタッドファインダー（間柱検出器）は、iPhoneのマイクを使って壁の内部構造を音響的に推定するツールです。\n\n"
    "壁をノックしたときの音には、壁の裏側に何があるかによって明確な違いが生まれます。"
    "空洞の部分では音が反響して高い周波数で素早く減衰します。"
    "間柱がある部分では木材が振動を吸収し、中程度の周波数で鈍い音になります。"
    "コンクリートなどの固い壁では低い周波数でゆっくりと減衰します。"
    "このアプリは、その音の違いをリアルタイムで数値化します。\n\n"

    "【音響分析エンジン】\n"
    "内蔵マイクで録音したノック音に対して、以下の4つの音響パラメータをリアルタイムで計算します。\n\n"
    "1. ピーク周波数 — FFT（高速フーリエ変換）でノック音のスペクトルを分析し、"
    "最もエネルギーが集中している周波数帯を特定します。"
    "空洞部は800Hz以上、間柱部は400〜800Hz、コンクリートは400Hz以下という特性があります。\n\n"
    "2. 減衰率 — ノック音が時間とともにどれだけ速く消えるかをdB/秒で測定します。"
    "空洞では音が内部で反射するため減衰が速く、固い素材では振動が長く持続するため減衰が遅くなります。"
    "前半と後半のRMS（二乗平均平方根）を比較して減衰率を算出します。\n\n"
    "3. スペクトル重心 — 周波数スペクトル全体の「重心」を計算します。"
    "各周波数ビンのエネルギーで加重平均を取ることで、音の「明るさ」を数値化します。"
    "空洞は明るく（高い値）、詰まった壁は暗い（低い値）音になります。\n\n"
    "4. 音圧レベル — ノック音全体のRMSをデシベルに変換して表示します。"
    "同じ力でノックしても、壁の内部構造によって音圧が変わります。\n\n"

    "【DSP処理の詳細】\n"
    "すべての信号処理はApple Accelerateフレームワーク（vDSP）で実行されます。"
    "44,100HzでサンプリングしたPCMデータに対してハニング窓関数を適用し、"
    "FFTで周波数領域に変換してマグニチュードスペクトルを算出します。"
    "ゼロパディングなしの4096ポイントFFTで、周波数分解能は約10.8Hzです。\n\n"

    "【判定アルゴリズム】\n"
    "ピーク周波数・減衰率・スペクトル重心の3パラメータにスコアを割り当て、"
    "空洞・間柱・コンクリートの3カテゴリで加重投票を行います。"
    "最高スコアのカテゴリを結果として表示し、確信度をパーセントで示します。\n\n"

    "【使い方】\n"
    "- スキャンボタンをタップしてマイクを起動\n"
    "- iPhoneを壁面に近づけ、指の関節で壁をノック\n"
    "- 結果がリアルタイムで表示される\n"
    "- 壁に沿って30cm間隔でノックすると、間柱の位置を特定できる\n\n"

    "【精度を上げるコツ】\n"
    "- 静かな環境で使用する\n"
    "- 毎回同じくらいの力でノックする\n"
    "- マイクを壁面に近づける\n"
    "- 同じ壁で複数箇所を比較する（相対比較が最も正確）\n\n"

    "※このアプリは参考ツールです。壁への施工・配線作業の前に、専門のスタッドセンサーや専門家に確認してください。"
)

en_desc = (
    "StudFinder is an acoustic wall stud detector that uses your iPhone's microphone to estimate what's behind your walls.\n\n"
    "When you knock on a wall, the sound tells a story about what's inside. "
    "A hollow section resonates at higher frequencies and decays quickly. "
    "A stud absorbs vibration, producing a mid-frequency dull thud. "
    "Concrete and solid walls produce low-frequency sounds that linger. "
    "This app captures those differences in real-time and turns them into numbers.\n\n"

    "HOW THE ACOUSTIC ENGINE WORKS\n"
    "The built-in microphone records each knock and runs four acoustic measurements instantly:\n\n"
    "1. Peak Frequency — An FFT (Fast Fourier Transform) breaks down the knock sound into its frequency components. "
    "The app finds where the most energy is concentrated. "
    "Hollow areas typically show peaks above 800 Hz. Studs sit between 400-800 Hz. "
    "Concrete falls below 400 Hz.\n\n"
    "2. Decay Rate — Measures how fast the knock sound fades, in dB per second. "
    "The app compares the RMS (root mean square) energy of the first half vs. the second half of each knock. "
    "Hollow spaces decay fast because sound bounces around inside. "
    "Solid materials sustain vibration longer, so decay is slower.\n\n"
    "3. Spectral Centroid — Calculates the \"center of gravity\" of the entire frequency spectrum. "
    "It's a weighted average of all frequency bins by their energy. "
    "Think of it as the \"brightness\" of the sound. "
    "Hollow walls sound bright (high centroid). Dense walls sound dark (low centroid).\n\n"
    "4. Sound Level — Converts the overall RMS of the knock to decibels. "
    "Even with the same knocking force, different wall structures produce different volume levels.\n\n"

    "UNDER THE HOOD: DSP DETAILS\n"
    "All signal processing runs on Apple's Accelerate framework (vDSP) for native performance. "
    "PCM audio sampled at 44,100 Hz goes through a Hanning window function, "
    "then a 4096-point FFT transforms it to the frequency domain. "
    "This gives a frequency resolution of about 10.8 Hz. "
    "Magnitude spectrum is computed from the complex FFT output for peak detection and centroid calculation.\n\n"

    "CLASSIFICATION ALGORITHM\n"
    "Each of the three parameters (peak frequency, decay rate, spectral centroid) "
    "casts a weighted vote for one of three categories: Hollow, Stud, or Concrete. "
    "The category with the highest total score wins. "
    "A confidence percentage shows how strongly the evidence points to that result.\n\n"

    "HOW TO USE\n"
    "- Tap the scan button to activate the microphone\n"
    "- Hold your iPhone close to the wall and knock with your knuckle\n"
    "- Results appear instantly on screen\n"
    "- Knock along the wall every 30 cm (12 inches) to map out stud locations\n\n"

    "TIPS FOR BEST RESULTS\n"
    "- Use in a quiet room — background noise reduces accuracy\n"
    "- Knock with consistent force each time\n"
    "- Keep the microphone close to the wall surface\n"
    "- Compare multiple spots on the same wall — relative comparison is the most reliable method\n\n"

    "This app is a reference tool. Before any construction or wiring work, verify with a dedicated stud sensor or a professional."
)

ja_kw = "間柱,スタッド,壁,検出,ノック,DIY,リフォーム,建築,音響,センサー,工具,内装,周波数,探知"
en_kw = "stud,finder,wall,knock,detect,DIY,renovation,acoustic,sensor,tool,construction,scan,frequency"

if version_id:
    r = api("GET", f"/appStoreVersions/{version_id}/appStoreVersionLocalizations?limit=10")
    locs = r.json().get("data", [])

    has_en = any("en" in loc["attributes"]["locale"] for loc in locs)

    if not has_en:
        print("  Creating en-US localization...")
        api("POST", "/appStoreVersionLocalizations", json={"data": {
            "type": "appStoreVersionLocalizations",
            "attributes": {
                "locale": "en-US",
                "description": en_desc,
                "keywords": en_kw,
                "supportUrl": "https://snarfnet.github.io/",
                "marketingUrl": "https://snarfnet.github.io/"
            },
            "relationships": {
                "appStoreVersion": {"data": {"type": "appStoreVersions", "id": version_id}}
            }
        }})

    # Refresh
    r = api("GET", f"/appStoreVersions/{version_id}/appStoreVersionLocalizations?limit=10")
    locs = r.json().get("data", [])

    for loc in locs:
        locale = loc["attributes"]["locale"]
        print(f"  Setting localization for: {locale}")
        if "ja" in locale:
            attrs = {
                "description": ja_desc,
                "keywords": ja_kw,
                "supportUrl": "https://snarfnet.github.io/",
                "marketingUrl": "https://snarfnet.github.io/"
            }
        else:
            attrs = {
                "description": en_desc,
                "keywords": en_kw,
                "supportUrl": "https://snarfnet.github.io/",
                "marketingUrl": "https://snarfnet.github.io/"
            }
        api("PATCH", f"/appStoreVersionLocalizations/{loc['id']}", json={"data": {
            "type": "appStoreVersionLocalizations", "id": loc["id"],
            "attributes": attrs
        }})

# Step 8: Review Detail
print("\n=== Step 8: Review Detail ===")
if version_id:
    api("POST", "/appStoreReviewDetails", json={"data": {
        "type": "appStoreReviewDetails",
        "attributes": {
            "contactFirstName": "Tokyo",
            "contactLastName": "Nasu",
            "contactEmail": "snarfnet@gmail.com",
            "contactPhone": "+14155550000",
            "demoAccountRequired": False,
            "demoAccountName": "",
            "demoAccountPassword": "",
            "notes": "This app uses the iPhone microphone to analyze knock sounds on walls via FFT spectral analysis (Accelerate/vDSP). It classifies wall sections as hollow, stud, or solid based on peak frequency, decay rate, and spectral centroid. Requires microphone access. No network required."
        },
        "relationships": {
            "appStoreVersion": {"data": {"type": "appStoreVersions", "id": version_id}}
        }
    }})

# Step 9: Pricing (Tier 1 = ~100 JPY)
print("\n=== Step 9: Pricing (Tier 1) ===")
r = api("GET", f"/apps/{APP_ID}/appPriceSchedule/baseTerritory")
print(f"  Base territory: {r.status_code}")

r = api("GET", f"/apps/{APP_ID}/appPriceSchedule/manualPrices?include=appPricePoint&limit=5")
print(f"  Current prices: {r.status_code}")

api("POST", "/appPriceSchedules", json={
    "data": {
        "type": "appPriceSchedules",
        "relationships": {
            "app": {"data": {"type": "apps", "id": APP_ID}},
            "baseTerritory": {"data": {"type": "territories", "id": "USA"}},
            "manualPrices": {"data": [{"type": "appPrices", "id": "${usa-tier1}"}]}
        }
    },
    "included": [{
        "type": "appPrices",
        "id": "${usa-tier1}",
        "attributes": {"startDate": None, "endDate": None},
        "relationships": {
            "territory": {"data": {"type": "territories", "id": "USA"}},
            "appPricePoint": {"data": {"type": "appPricePoints", "id": "eyJzIjoiNjc3Mjk4NTAzMiIsInQiOiJVU0EiLCJwIjoiMTAwMDEifQ"}}
        }
    }]
})

# Step 10: Build check
print("\n=== Step 10: Build check ===")
r = api("GET", f"/apps/{APP_ID}/builds?limit=5&sort=-uploadedDate")
builds = r.json().get("data", [])
if builds:
    build = builds[0]
    build_id = build["id"]
    build_ver = build["attributes"].get("version", "?")
    print(f"  Latest build: {build_id} (v{build_ver})")
    enc = build["attributes"].get("usesNonExemptEncryption")
    if enc is None:
        print("  Setting usesNonExemptEncryption = false")
        api("PATCH", f"/builds/{build_id}", json={"data": {
            "type": "builds", "id": build_id,
            "attributes": {"usesNonExemptEncryption": False}
        }})
else:
    print("  No builds found yet!")

print("\n=== All Done! ===")
