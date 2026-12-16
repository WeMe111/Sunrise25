"""꿈땅tv에 새로 올라온 수업 영상을 web/videos.json 맨 앞에 더한다.

유튜브가 공개하는 채널 피드(최근 15개)를 쓰므로 API 키가 필요 없다.
피드는 가끔 오류를 내므로 몇 번 다시 시도하고, 그래도 안 되면 기존 목록을 그대로 둔다.
"""
import json
import re
import sys
import time
import urllib.error
import urllib.parse
import urllib.request
import xml.etree.ElementTree as ET
from pathlib import Path

FEED = "https://www.youtube.com/feeds/videos.xml?channel_id=UCKDa_wyGnDGIi0hWtKS1O_A"
NS = {"a": "http://www.w3.org/2005/Atom", "y": "http://www.youtube.com/xml/schemas/2015"}
COUNT = 24
CLASS = re.compile(r"교실|수업|문해|스포츠|체조|체험|요리|치료|산책")
NOT_CLASS = re.compile(r"선교|여행|연수|투어|나들이|코레일|자원봉사|사역|#shorts", re.I)
SOURCE = Path("web/videos.json")
BUILT = Path("build/web/videos.json")


def get(url):
    with urllib.request.urlopen(url, timeout=30) as response:
        return response.read()


def fetch_feed(tries=6):
    for attempt in range(tries):
        try:
            return get(FEED)
        except (urllib.error.URLError, TimeoutError) as error:
            print(f"{attempt + 1}번째 시도 실패: {error}")
            time.sleep(20)
    sys.exit("::error::유튜브 피드를 받지 못해 기존 목록을 유지합니다.")


def clean_title(title):
    """앞쪽 이모지와 '|' 뒤 설명을 뗀다."""
    title = title.split("|")[0]
    return re.sub(r"^[^0-9A-Za-z가-힣'\"(\[]+", "", title).strip()


def class_videos(feed):
    videos = []
    for entry in ET.fromstring(feed).findall("a:entry", NS):
        title = entry.find("a:title", NS).text or ""
        link = entry.find("a:link", NS).get("href")
        if "/shorts/" in link or not CLASS.search(title) or NOT_CLASS.search(title):
            continue
        videos.append({"id": entry.find("y:videoId", NS).text, "title": clean_title(title)})
    return videos


def available(video_id):
    """지웠거나 비공개로 바꾼 영상인지 확인한다."""
    query = urllib.parse.urlencode({"format": "json", "url": f"https://www.youtube.com/watch?v={video_id}"})
    try:
        get(f"https://www.youtube.com/oembed?{query}")
    except urllib.error.HTTPError as error:
        return error.code not in (400, 401, 403, 404)
    except (urllib.error.URLError, TimeoutError):
        pass
    return True


def merge(existing, latest):
    titles = {v["id"]: v["title"] for v in latest}
    known = {v["id"] for v in existing}
    kept = [v | {"title": titles.get(v["id"], v["title"])} for v in existing]
    return [v for v in latest if v["id"] not in known] + kept


def main():
    videos = merge(json.loads(SOURCE.read_text(encoding="utf-8")), class_videos(fetch_feed()))
    videos = [v for v in videos[:COUNT] if available(v["id"])]
    if not videos:
        sys.exit("::error::보여줄 영상이 없어 기존 목록을 유지합니다.")
    text = "[\n" + ",\n".join("  " + json.dumps(v, ensure_ascii=False) for v in videos) + "\n]\n"
    SOURCE.write_text(text, encoding="utf-8")
    if BUILT.parent.exists():
        BUILT.write_text(text, encoding="utf-8")
    print(f"영상 {len(videos)}개")


if __name__ == "__main__":
    main()
