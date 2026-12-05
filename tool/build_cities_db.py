"""Construit la base SQLite des villes embarquée dans l'application.

Source : GeoNames (https://www.geonames.org), licence CC BY 4.0.
  - cities15000.txt     : villes de plus de 15 000 habitants
  - countryInfo.txt     : liste des pays
  - admin1CodesASCII.txt: régions (pour distinguer les homonymes)
  - alternateNamesV2.txt: noms par langue (arabe, français)

Usage :
  pip install babel
  python tool/build_cities_db.py <dossier_geonames> assets/db/cities.db

Le dossier doit contenir les trois fichiers ci-dessus (cities15000.zip décompressé).
Les noms de pays en français, anglais et arabe viennent des données CLDR via Babel.

IMPORTANT : la normalisation du texte de recherche doit rester identique à celle
de `lib/shared/utils/text_normalizer.dart`.
"""

import os
import re
import sqlite3
import sys
import unicodedata

from babel import Locale

# Caractères que NFKD ne décompose pas : même table que côté Dart.
_SPECIAL = {
    "ø": "o", "ł": "l", "đ": "d", "ħ": "h", "ı": "i", "æ": "ae",
    "œ": "oe", "ß": "ss", "þ": "th", "ð": "d", "ŀ": "l", "ŧ": "t",
}
_NON_SEARCH = re.compile(r"[^a-z0-9ء-ي]+")
_ARABIC_ONLY = re.compile(r"^[ء-يً-ٰٟ \-]+$")
# Lettres propres au persan / ourdou / pachto : on les exclut pour garder un nom arabe.
_NON_ARABIC_LETTERS = set("پچژگکیٹڈڑںےۀۃټځڅډړږښګڼۍې")
_LATIN_ONLY = re.compile(r"^[a-z0-9 ]+$")


def normalize(text: str) -> str:
    """Minuscules, sans accents ni tashkil, ponctuation remplacée par des espaces."""
    text = text.lower()
    text = "".join(_SPECIAL.get(c, c) for c in text)
    text = unicodedata.normalize("NFKD", text)
    text = "".join(c for c in text if not unicodedata.combining(c))
    # Alef avec hamza / madda -> alef simple, ta marbuta -> ha, alef maqsura -> ya
    text = (text.replace("أ", "ا").replace("إ", "ا").replace("آ", "ا")
            .replace("ة", "ه").replace("ى", "ي"))
    text = _NON_SEARCH.sub(" ", text)
    return " ".join(text.split())


def pick_arabic_name(alternates):
    """Repli quand GeoNames n'a pas de nom étiqueté « ar »."""
    for name in alternates:
        if _ARABIC_ONLY.match(name) and not (set(name) & _NON_ARABIC_LETTERS):
            return name.strip()
    return None


def load_language_names(path, wanted_ids, languages=("ar", "fr")):
    """Lit alternateNamesV2.txt et garde le meilleur nom par (ville, langue).

    Priorité : nom préféré > nom court > premier nom ; on ignore les noms
    familiers et historiques.
    """
    best = {}
    with open(path, encoding="utf-8") as f:
        for line in f:
            p = line.rstrip("\n").split("\t")
            if len(p) < 8 or p[2] not in languages:
                continue
            gid = int(p[1])
            if gid not in wanted_ids or p[6] == "1" or p[7] == "1":
                continue
            score = (2 if p[4] == "1" else 0) + (1 if p[5] == "1" else 0)
            key = (gid, p[2])
            if key not in best or score > best[key][0]:
                best[key] = (score, p[3])
    return {k: v[1] for k, v in best.items()}


def main(src: str, out: str) -> None:
    loc_fr, loc_en, loc_ar = Locale("fr"), Locale("en"), Locale("ar")

    admin1 = {}
    with open(os.path.join(src, "admin1CodesASCII.txt"), encoding="utf-8") as f:
        for line in f:
            parts = line.rstrip("\n").split("\t")
            if len(parts) >= 3:
                admin1[parts[0]] = parts[2]

    countries = {}
    with open(os.path.join(src, "countryInfo.txt"), encoding="utf-8") as f:
        for line in f:
            if line.startswith("#"):
                continue
            parts = line.rstrip("\n").split("\t")
            code = parts[0]
            countries[code] = {
                "en": loc_en.territories.get(code, parts[4]),
                "fr": loc_fr.territories.get(code, parts[4]),
                "ar": loc_ar.territories.get(code, parts[4]),
            }

    if os.path.exists(out):
        os.remove(out)
    os.makedirs(os.path.dirname(out), exist_ok=True)
    db = sqlite3.connect(out)
    db.executescript(
        """
        CREATE TABLE countries (
          code TEXT PRIMARY KEY,
          name_en TEXT NOT NULL,
          name_fr TEXT NOT NULL,
          name_ar TEXT NOT NULL,
          search TEXT NOT NULL
        );
        CREATE TABLE cities (
          id INTEGER PRIMARY KEY,
          name TEXT NOT NULL,
          name_fr TEXT,
          name_ar TEXT,
          country TEXT NOT NULL,
          admin1 TEXT,
          lat REAL NOT NULL,
          lng REAL NOT NULL,
          tz TEXT NOT NULL,
          population INTEGER NOT NULL,
          is_district INTEGER NOT NULL,  -- 1 = quartier d'une ville (PPLX)
          search TEXT NOT NULL
        );
        """
    )

    with open(os.path.join(src, "cities15000.txt"), encoding="utf-8") as f:
        lines = [line.rstrip("\n").split("\t") for line in f]
    lang_names = load_language_names(
        os.path.join(src, "alternateNamesV2.txt"), {int(p[0]) for p in lines})

    used_countries = set()
    rows = []
    for p in lines:
        geoname_id, name, ascii_name, alt = int(p[0]), p[1], p[2], p[3]
        lat, lng, cc, adm1, pop, tz = float(p[4]), float(p[5]), p[8], p[10], int(p[14] or 0), p[17]
        feature = p[7]
        # Lieux historiques, abandonnés ou détruits : inutiles ici.
        if not tz or not cc or feature in ("PPLH", "PPLQ", "PPLW"):
            continue
        alternates = [a for a in alt.split(",") if a]
        name_ar = lang_names.get((geoname_id, "ar")) or pick_arabic_name(alternates)
        name_fr = lang_names.get((geoname_id, "fr"))
        search_parts = []
        for candidate in [name, ascii_name] + ([name_fr] if name_fr else []) + alternates:
            n = normalize(candidate)
            if n and _LATIN_ONLY.match(n) and n not in search_parts:
                search_parts.append(n)
        if name_ar:
            search_parts.append(normalize(name_ar))
        # On borne la taille pour garder une base légère.
        search = " | ".join(search_parts)[:400]
        rows.append((geoname_id, name, name_fr, name_ar, cc, admin1.get(f"{cc}.{adm1}"),
                     lat, lng, tz, pop, 1 if feature == "PPLX" else 0, " " + search))
        used_countries.add(cc)

    db.executemany("INSERT INTO cities VALUES (?,?,?,?,?,?,?,?,?,?,?,?)", rows)
    for code in sorted(used_countries):
        names = countries.get(code, {"en": code, "fr": code, "ar": code})
        search = " " + " | ".join(dict.fromkeys(
            [normalize(names["fr"]), normalize(names["en"]), normalize(names["ar"]), code.lower()]))
        db.execute("INSERT INTO countries VALUES (?,?,?,?,?)",
                   (code, names["en"], names["fr"], names["ar"], search))

    db.executescript(
        """
        CREATE INDEX idx_cities_country ON cities(country, population DESC);
        CREATE INDEX idx_cities_lat ON cities(lat);
        CREATE TABLE meta (key TEXT PRIMARY KEY, value TEXT);
        INSERT INTO meta VALUES ('source', 'GeoNames cities15000 (CC BY 4.0)');
        INSERT INTO meta VALUES ('schema_version', '3');
        """
    )
    db.commit()
    db.execute("VACUUM")
    db.close()
    print(f"{len(rows)} villes, {len(used_countries)} pays -> {out}")


if __name__ == "__main__":
    main(sys.argv[1], sys.argv[2])
