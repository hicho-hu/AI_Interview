"""Read explicit company headings/labels; never infer a company from a technical answer."""

import re

from app.modules.question_bank import clean_text, hash_text, question_candidates


def company_evidence(text, companies):
    candidates = {hash_text(question): question for question in question_candidates(text)}
    found = {}
    active = []
    block_question = None
    fence = None

    def names(value):
        matches = []
        for company in companies:
            aliases = [company["name"], company["code"], *company["aliases_json"]]
            for alias in aliases:
                pattern = re.escape(alias)
                if alias.isascii():
                    pattern = r"(?<![a-z0-9])" + pattern + r"(?![a-z0-9])"
                if re.search(pattern, value, flags=re.I):
                    matches.append(company["name"])
                    break
        return matches

    for line in text.splitlines():
        marker = re.match(r"^\s*(`{3,}|~{3,})", line)
        if fence:
            if marker and marker[1][0] == fence[0] and len(marker[1]) >= len(fence):
                fence = None
            continue
        if marker:
            fence = marker[1]
            continue
        heading = re.match(r"^\s*(#{1,6})\s+(.+)$", line)
        if heading and len(heading[1]) <= 2:
            active = names(heading[2])
            block_question = None
        numbered = re.match(r"^\s*#{1,6}\s+Q\s*\d+\s*[:：.·-]\s*(.+)$", line, flags=re.I)
        cleaned = clean_text(numbered[1] if numbered else line)
        digest = hash_text(cleaned)
        if numbered:
            block_question = digest if digest in candidates else None
        if digest in candidates and active:
            found[digest] = {"companies": active, "association_type": "PUBLIC_REPORT"}
        if block_question and re.search(r"高频公司|关联公司|面经公司", line):
            if re.search(r"未提供|不标注|无依据|未建立", line):
                continue
            declared = names(line)
            if declared:
                found[block_question] = {"companies": declared, "association_type": "UNVERIFIED"}
    return found
