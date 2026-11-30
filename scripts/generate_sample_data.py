"""Generate a small, synthetic sample of the Kaggle YouTube Statistics files.

The real dataset is not committed (size and licence). This sample has the same
file layout so `dbt build` runs on a fresh clone and in CI, and it deliberately
contains the edge cases the staging models must handle:

* a video listed under two keywords with identical stats (dedupe tie-break)
* a video with zero views (filtered out)
* a comment with no text (filtered out)
* exact duplicate comments on one video (comment_id must stay unique + stable)
* sentiment encoded as in the source: 0 = negative, 1 = neutral, 2 = positive

Run from the project root:  python scripts/generate_sample_data.py
"""

import csv
import random
from datetime import date, timedelta
from pathlib import Path

OUT = Path(__file__).resolve().parent.parent / "data" / "sample"
KEYWORDS = ["tech", "music", "cooking", "gaming"]
COMMENTS = ["Great video", "Not for me", "Thanks for sharing", "first!", "Meh", "Loved it"]

rng = random.Random(42)
OUT.mkdir(parents=True, exist_ok=True)

videos = []
for i in range(1, 25):
    views = rng.randint(1_000, 2_000_000)
    videos.append({
        "Title": f"Sample video {i:02d}",
        "Video ID": f"vid{i:03d}",
        "Published At": (date(2022, 1, 1) + timedelta(days=rng.randint(0, 300))).isoformat(),
        "Keyword": KEYWORDS[i % len(KEYWORDS)],
        "Likes": float(int(views * rng.uniform(0.005, 0.08))),
        "Comments": float(int(views * rng.uniform(0.0005, 0.005))),
        "Views": float(views),
    })
# same video under a second keyword with identical stats
videos.append({**videos[0], "Keyword": "tech"})
# zero-view video
videos.append({**videos[1], "Video ID": "vid999", "Title": "Zero views", "Views": 0.0})

with open(OUT / "videos-stats.csv", "w", newline="", encoding="utf-8") as f:
    w = csv.writer(f)
    w.writerow(["", "Title", "Video ID", "Published At", "Keyword", "Likes", "Comments", "Views"])
    for n, v in enumerate(videos):
        w.writerow([n, *v.values()])

rows = []
for v in videos[:24]:
    for _ in range(rng.randint(3, 8)):
        rows.append([v["Video ID"], rng.choice(COMMENTS), float(rng.randint(0, 500)), float(rng.choice([0, 1, 2]))])
rows.append(["vid001", "first!", 3.0, 1.0])
rows.append(["vid001", "first!", 3.0, 1.0])  # exact duplicate
rows.append(["vid002", "", 0.0, 1.0])  # empty comment -> null

with open(OUT / "comments.csv", "w", newline="", encoding="utf-8") as f:
    w = csv.writer(f)
    w.writerow(["", "Video ID", "Comment", "Likes", "Sentiment"])
    for n, r in enumerate(rows):
        w.writerow([n, *r])

print(f"wrote {len(videos)} videos and {len(rows)} comments to {OUT}")
