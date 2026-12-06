"""Fast, deterministic resume indexing. Every extracted value remains source-backed."""

import re
import unicodedata

from app.core.filenames import normalized_filename
from app.schemas.contracts import ResumeStructure

HEADINGS = {
    "work_experience": (
        "工作经历",
        "工作经验",
        "任职经历",
        "职业经历",
        "实习经历",
        "work experience",
        "employment history",
        "professional experience",
    ),
    "projects": ("项目经历", "项目经验", "项目介绍", "project experience", "projects"),
    "skills": ("专业技能", "技能清单", "技术栈", "技能特长", "skills", "technical skills"),
    "education": ("教育背景", "教育经历", "学历信息", "education"),
    "achievements": ("工作成果", "个人成就", "获奖经历", "achievements", "awards"),
}
DATE = re.compile(r"(19\d{2}|20\d{2})(?:[年./-](0?[1-9]|1[0-2]))?")
COMPANY = re.compile(
    r"([\u4e00-\u9fffA-Za-z0-9·&（）() .-]{2,80}?(?:有限公司|集团|公司|Inc\.?|Ltd\.?|Corporation))", re.I
)


def resume_facts(text):
    lines = [line.strip() for line in text.splitlines() if line.strip()]
    sections = {key: [] for key in HEADINGS}
    section = None
    for line in lines:
        heading = unicodedata.normalize("NFKC", line).strip(" :：•·-0123456789.、").casefold()
        matched = next((key for key, names in HEADINGS.items() if heading in names), None)
        if matched:
            section = matched
        elif section:
            sections[section].append(line)
    work = sections["work_experience"] or [
        line for line in lines if DATE.search(line) or COMPANY.search(line)
    ]
    employment = []
    offsets = []
    for index, line in enumerate(work):
        match = COMPANY.search(line)
        if (
            not match
            or len(line) > 180
            or re.search(r"负责|参与|协助|我们|本公司|该公司", line[: match.end()])
        ):
            continue
        company = re.sub(
            r"^(?:19|20)\d{2}(?:[年./-]\d{1,2}月?)?(?:\s*[-—–~至]+\s*(?:(?:19|20)\d{2}(?:[年./-]\d{1,2}月?)?|今|present))?\s*",
            "",
            match.group(1),
            flags=re.I,
        ).strip(" |｜-—")
        if not company or company not in line:
            continue
        dates = list(DATE.finditer(line))
        date_values = [m.group(1) + ("-" + m.group(2).zfill(2) if m.group(2) else "") for m in dates]
        employment.append(
            {
                "company": company,
                "role": re.sub(r"(?:19|20)\d{2}(?:[年./-]\d{1,2}月?)?|至今|present|current", "", line[match.end():], flags=re.I).strip(" |｜-—~至"),
                "start_date": date_values[0] if date_values else None,
                "end_date": date_values[1] if len(date_values) > 1 else None,
                "is_current": bool(re.search(r"至今|在职|present|current", line, re.I)),
                "evidence": [line],
            }
        )
        offsets.append(index)
    for position, item in enumerate(employment):
        end = offsets[position + 1] if position + 1 < len(offsets) else len(work)
        item["evidence"] = work[offsets[position]:end][:10]
    facts = {
        "summary": "\n".join((work or lines)[:8])[:1200],
        **{key: values[:50] for key, values in sections.items()},
        "work_experience": work[:60],
        "responsibilities": work[:20],
        "strengths": [],
        "evidence": (work or lines)[:20],
        "employment_history": employment[:30],
        "parse_source": "local",
    }
    return ResumeStructure.model_validate(facts).model_dump()


def recent_employment(structure):
    history = structure.get("employment_history") or []
    ordered = sorted(
        enumerate(history),
        key=lambda pair: (
            bool(pair[1].get("is_current")),
            pair[1].get("end_date") or pair[1].get("start_date") or "",
            -pair[0],
        ),
        reverse=True,
    )
    result, seen = [], set()
    for _, item in ordered:
        company = item["company"].strip()
        key = normalized_filename(company)
        if key not in seen:
            result.append(item)
            seen.add(key)
        if len(result) == 2:
            break
    return result
