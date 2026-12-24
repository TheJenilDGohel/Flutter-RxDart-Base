"""Check the built static Pages subtree, real links/anchors, and search coverage."""
from html.parser import HTMLParser
from pathlib import Path
from urllib.parse import urljoin, urlsplit, unquote
import json
import sys
import xml.etree.ElementTree as ET

root = Path(sys.argv[1] if len(sys.argv) > 1 else "site").resolve()
base = "https://thejenildgohel.github.io/Flutter-RxDart-Base/"
prefix = urlsplit(base).path

class Document(HTMLParser):
    def __init__(self):
        super().__init__()
        self.ids = set()
        self.links = []
        self.images = []
        self.viewport = False
        self.meta = {}
        self.canonicals = []
        self.in_title = False
        self.title = ""

    def handle_starttag(self, tag, attrs):
        a = dict(attrs)
        if a.get("id"):
            self.ids.add(a["id"])
        if tag == "title":
            self.in_title = True
        if tag == "meta":
            key = a.get("name", a.get("property"))
            if key:
                self.meta.setdefault(key, []).append(a.get("content", ""))
        if tag == "link" and a.get("rel") == "canonical":
            self.canonicals.append(a.get("href"))
        if tag == "meta" and a.get("name") == "viewport":
            self.viewport = True
        for key in ("href", "src"):
            if a.get(key):
                self.links.append(a[key])
        if tag == "img":
            self.images.append(a)

    def handle_endtag(self, tag):
        if tag == "title":
            self.in_title = False

    def handle_data(self, data):
        if self.in_title:
            self.title += data

docs = {}
for html in root.rglob("*.html"):
    p = Document()
    p.feed(html.read_text(encoding="utf-8"))
    docs[html.resolve()] = p

errors = []
count = 0
for path, doc in docs.items():
    rel = path.relative_to(root).as_posix()
    page = base + (rel[:-10] if rel.endswith("index.html") else rel)
    if not doc.viewport:
        errors.append(f"{rel}: missing viewport")
    for img in doc.images:
        if "alt" not in img:
            errors.append(f"{rel}: image missing alt attribute")
    for link in doc.links:
        if link.startswith(("mailto:", "tel:", "data:", "javascript:")) or link == "#":
            continue
        url = urlsplit(urljoin(page, link))
        if (url.scheme, url.netloc) != ("https", "thejenildgohel.github.io"):
            continue
        if not url.path.startswith(prefix):
            errors.append(f"{rel}: internal link escapes Pages subpath: {link}")
            continue
        target = (root / unquote(url.path[len(prefix):])).resolve()
        if not target.is_relative_to(root):
            errors.append(f"{rel}: link escapes build: {link}")
            continue
        if target.is_dir():
            target = target / "index.html"
        if not target.is_file():
            errors.append(f"{rel}: missing target: {link}")
            continue
        count += 1
        if url.fragment and target in docs and unquote(url.fragment) not in docs[target].ids:
            errors.append(f"{rel}: missing anchor: {link}")

# Existing public deep routes must remain present, with no redirects required.
legacy = ["", "architecture/", "bricks/project/", "bricks/bloc/", "bricks/harness/",
          "packages/adaptive_units/", "packages/redux_rxdart_lints/", "packages/snap_logger/",
          "ai-harness-rnd/", "roadmap/", "contributing/"]
for route in legacy:
    if not (root / route / "index.html").is_file():
        errors.append(f"Former public route missing: {route}")
home_ids = docs[(root / "index.html").resolve()].ids
for anchor in ["flutter-rxdart-base", "quick-start", "whats-in-the-box", "the-architecture-in-one-minute",
               "the-opinionated-ai-agent-setup-harness-v310", "1-progressive-disclosure-skills-path-scoped-rules",
               "2-flutter-native-testing-test-integration_test", "3-production-repository-recipes",
               "4-git-tracked-task-specs-specs", "upgrading-the-harness-in-an-app", "documentation", "contributing"]:
    if anchor not in home_ids:
        errors.append(f"Former home anchor missing: {anchor}")

index = json.loads((root / "search/search_index.json").read_text(encoding="utf-8"))["docs"]
for route in legacy + ["getting-started/", "compatibility/", "guides/state/", "guides/networking/",
                      "guides/first-feature/", "guides/recipes/", "guides/troubleshooting/"]:
    if not any(d["location"] == route for d in index):
        errors.append(f"Search page missing: {route}")
for phrase, route in [("logcat", "packages/snap_logger/"), ("cancel", "guides/networking/"),
                      ("showcase", "getting-started/"), ("golden", "packages/redux_rxdart_lints/")]:
    if not any(d["location"].startswith(route) and phrase in d.get("text", "").lower() for d in index):
        errors.append(f"Search content missing: {phrase} on {route}")

# Search and social metadata must be page-specific, not a global title/description.
titles = set()
descriptions = set()
canonicals = set()
for path, doc in docs.items():
    rel = path.relative_to(root).as_posix()
    if rel == "404.html":
        if doc.canonicals or not any("noindex" in value for value in doc.meta.get("robots", [])):
            errors.append("404 must be nonindexable and lack a canonical")
        continue
    expected_url = base + rel.removesuffix("index.html")
    if doc.canonicals != [expected_url]:
        errors.append(f"{rel}: missing or incorrect canonical: {doc.canonicals}")
    canonicals.add(expected_url)
    title = doc.title.strip()
    desc = doc.meta.get("description", [])
    if not title or title in titles:
        errors.append(f"{rel}: missing or duplicate title")
    titles.add(title)
    if len(desc) != 1 or not desc[0].strip() or desc[0] in descriptions:
        errors.append(f"{rel}: missing or duplicated meta description")
    if desc:
        descriptions.add(desc[0])
    if any("noindex" in value for value in doc.meta.get("robots", [])):
        errors.append(f"{rel}: unexpectedly nonindexable")
    for key, expected in {"og:title": [title], "og:description": desc, "og:url": [expected_url],
                          "og:type": ["website"], "og:image": [base + "assets/base_logo.png"],
                          "twitter:card": ["summary"], "twitter:title": [title],
                          "twitter:description": desc,
                          "twitter:image": [base + "assets/base_logo.png"]}.items():
        if doc.meta.get(key) != expected:
            errors.append(f"{rel}: {key} missing or incorrect")

sitemap = ET.parse(root / "sitemap.xml")
ns = {"s": "http://www.sitemaps.org/schemas/sitemap/0.9"}
locations = [e.text for e in sitemap.findall("s:url/s:loc", ns)]
if len(locations) != len(canonicals) or set(locations) != canonicals:
    errors.append("Sitemap must contain each canonical content route exactly once")
if sitemap.findall("s:url/s:lastmod", ns):
    errors.append("Sitemap must not advertise fabricated build-time lastmod dates")

if errors:
    print("\n".join(errors))
    sys.exit(1)
print(f"Checked {len(docs)} built HTML routes, {count} internal links/assets, {len(legacy)} legacy routes, "
      f"12 legacy home anchors and {len(index)} searchable entries.")

print(f"SEO: {len(titles)} unique titles, {len(descriptions)} unique descriptions, {len(canonicals)} canonicals and matching sitemap entries; social tags and 404 noindex checked.")
