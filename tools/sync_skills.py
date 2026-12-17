"""Instalador rápido y determinista de Skills para `Mageia Realms` (.agents/skills/).

1. Copia las skills de ingeniería, diseño visual y proceso validadas desde `std agent`.
2. Descarga vía HTTPS en paralelo los `SKILL.md` de los 3 repositorios líderes de Roblox:
   - `gamedev-skills/awesome-gamedev-agent-skills` (13.5K stars)
   - `tabooharmony/roblox-brain` (246 stars)
   - `el4cteo/roblox-skills` (189 stars)
3. Genera `skills-lock.json` con SHA-256 verificable de cada skill.
"""

from __future__ import annotations

import concurrent.futures
import hashlib
import json
import shutil
import urllib.request
from pathlib import Path

REPO_ROOT = Path(__file__).resolve().parent.parent
SKILLS_DIR = REPO_ROOT / ".agents" / "skills"
STD_AGENT_SKILLS = Path(r"C:\Users\USER\Desktop\TRABAJOS DIOCEBAR\programacion\std agent\.agents\skills")

LOCAL_SKILLS_TO_COPY: list[tuple[str, str, str]] = [
    ("clean-code", "local/std-agent", "skills/clean-code/SKILL.md"),
    ("design-taste-frontend", "leonxlnx/taste-skill", "skills/taste-skill/SKILL.md"),
    ("error-memory-guard", "local/std-agent", "skills/error-memory-guard/SKILL.md"),
    ("find-skills", "vercel-labs/skills", "skills/find-skills/SKILL.md"),
    ("frontend-design", "anthropics/skills", "skills/frontend-design/SKILL.md"),
    ("grill-me", "mattpocock/skills", "skills/productivity/grill-me/SKILL.md"),
    ("grill-with-docs", "mattpocock/skills", "skills/engineering/grill-with-docs/SKILL.md"),
    ("grilling", "mattpocock/skills", "skills/productivity/grilling/SKILL.md"),
    ("handoff", "mattpocock/skills", "skills/productivity/handoff/SKILL.md"),
    ("implement", "mattpocock/skills", "skills/engineering/implement/SKILL.md"),
    ("implement-spec", "mattpocock/skills", "skills/engineering/implement-spec/SKILL.md"),
    ("owasp-audit", "briiirussell/cybersecurity-skills", "skills/owasp-audit/SKILL.md"),
    ("replay-learnings", "rohitg00/pro-workflow", "skills/replay-learnings/SKILL.md"),
    ("secrets-audit", "briiirussell/cybersecurity-skills", "skills/secrets-audit/SKILL.md"),
    ("to-questionnaire", "mattpocock/skills", "skills/productivity/to-questionnaire/SKILL.md"),
    ("to-spec", "mattpocock/skills", "skills/engineering/to-spec/SKILL.md"),
    ("to-tickets", "mattpocock/skills", "skills/engineering/to-tickets/SKILL.md"),
    ("token-efficiency", "local/std-agent", "skills/token-efficiency/SKILL.md"),
    ("ui-ux-pro-max", "nextlevelbuilder/ui-ux-pro-max-skill", "skills/ui-ux-pro-max/SKILL.md"),
]

REMOTE_ROBLOX_SKILLS: list[tuple[str, str, str]] = [
    ("roblox-luau", "gamedev-skills/awesome-gamedev-agent-skills", "skills/other-engines/roblox-luau/SKILL.md"),
    ("roblox-ui", "gamedev-skills/awesome-gamedev-agent-skills", "skills/other-engines/roblox-ui/SKILL.md"),
    ("roblox-networking", "gamedev-skills/awesome-gamedev-agent-skills", "skills/other-engines/roblox-networking/SKILL.md"),
    ("roblox-datastores", "gamedev-skills/awesome-gamedev-agent-skills", "skills/other-engines/roblox-datastores/SKILL.md"),
    ("roblox-characters", "gamedev-skills/awesome-gamedev-agent-skills", "skills/other-engines/roblox-characters/SKILL.md"),
    ("roblox-physics", "gamedev-skills/awesome-gamedev-agent-skills", "skills/other-engines/roblox-physics/SKILL.md"),
    ("roblox-studio-workflow", "gamedev-skills/awesome-gamedev-agent-skills", "skills/other-engines/roblox-studio-workflow/SKILL.md"),
    ("roblox-architecture", "tabooharmony/roblox-brain", "skills/core/roblox-architecture/SKILL.md"),
    ("roblox-security", "tabooharmony/roblox-brain", "skills/core/roblox-security/SKILL.md"),
    ("roblox-performance", "tabooharmony/roblox-brain", "skills/core/roblox-performance/SKILL.md"),
    ("roblox-animation-vfx", "tabooharmony/roblox-brain", "skills/gameplay/roblox-animation-vfx/SKILL.md"),
    ("roblox-audio", "tabooharmony/roblox-brain", "skills/gameplay/roblox-audio/SKILL.md"),
    ("roblox-camera", "tabooharmony/roblox-brain", "skills/gameplay/roblox-camera/SKILL.md"),
    ("roblox-input", "tabooharmony/roblox-brain", "skills/gameplay/roblox-input/SKILL.md"),
    ("roblox-studio-mcp", "tabooharmony/roblox-brain", "skills/tools/roblox-studio-mcp/SKILL.md"),
    ("roblox-publish-checklist", "tabooharmony/roblox-brain", "skills/tools/roblox-publish-checklist/SKILL.md"),
    ("roblox-testing", "el4cteo/roblox-skills", "skills/roblox-testing/SKILL.md"),
    ("roblox-code-review", "el4cteo/roblox-skills", "skills/roblox-code-review/SKILL.md"),
    ("roblox-game-systems", "el4cteo/roblox-skills", "skills/roblox-game-systems/SKILL.md"),
]


def _fetch_remote_skill(entry: tuple[str, str, str]) -> tuple[str, str, str, str]:
    skill_name, repo, skill_path = entry
    url = f"https://raw.githubusercontent.com/{repo}/main/{skill_path}"
    req = urllib.request.Request(url, headers={"User-Agent": "mageia-realms-skill-installer/1.0"})
    with urllib.request.urlopen(req, timeout=30) as resp:
        data = resp.read()
    dest_dir = SKILLS_DIR / skill_name
    dest_dir.mkdir(parents=True, exist_ok=True)
    dest_file = dest_dir / "SKILL.md"
    dest_file.write_bytes(data)
    digest = hashlib.sha256(data).hexdigest()
    return skill_name, repo, skill_path, digest


def main() -> int:
    SKILLS_DIR.mkdir(parents=True, exist_ok=True)
    lock_entries: dict[str, dict[str, str]] = {}

    for skill_name, source_repo, skill_path in LOCAL_SKILLS_TO_COPY:
        src_dir = STD_AGENT_SKILLS / skill_name
        dest_dir = SKILLS_DIR / skill_name
        if src_dir.is_dir():
            if dest_dir.exists():
                shutil.rmtree(dest_dir)
            shutil.copytree(src_dir, dest_dir)
            skill_md = dest_dir / "SKILL.md"
            digest = hashlib.sha256(skill_md.read_bytes()).hexdigest() if skill_md.is_file() else ""
            lock_entries[skill_name] = {
                "source": source_repo,
                "sourceType": "github" if "/" in source_repo and not source_repo.startswith("local/") else "local",
                "skillPath": skill_path,
                "computedHash": digest,
            }

    with concurrent.futures.ThreadPoolExecutor(max_workers=8) as pool:
        futures = [pool.submit(_fetch_remote_skill, item) for item in REMOTE_ROBLOX_SKILLS]
        for fut in concurrent.futures.as_completed(futures):
            skill_name, repo, skill_path, digest = fut.result()
            lock_entries[skill_name] = {
                "source": repo,
                "sourceType": "github",
                "skillPath": skill_path,
                "computedHash": digest,
            }

    prompt_craft_md = SKILLS_DIR / "prompt-craft" / "SKILL.md"
    if prompt_craft_md.is_file():
        lock_entries["prompt-craft"] = {
            "source": "local/mageia-realms-claude-prompting",
            "sourceType": "local",
            "skillPath": ".agents/skills/prompt-craft/SKILL.md",
            "computedHash": hashlib.sha256(prompt_craft_md.read_bytes()).hexdigest(),
        }

    ordered = dict(sorted(lock_entries.items(), key=lambda kv: kv[0]))
    lock_payload = {"version": 2, "skills": ordered}
    (REPO_ROOT / "skills-lock.json").write_text(
        json.dumps(lock_payload, indent=2, ensure_ascii=False) + "\n",
        encoding="utf-8",
    )
    print(f"[OK] Instaladas y bloqueadas {len(ordered)} skills en .agents/skills/ y skills-lock.json")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
