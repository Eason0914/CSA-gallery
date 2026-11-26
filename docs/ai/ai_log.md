# AI Engineering & Prompt Archive (`ai_log.md`)

> Records substantive AI-assisted tasks, key prompts, referenced skills/docs, and human/agent decisions as required engineering evidence for AP CSA Unit 3 Lab 4 Capstone.

---

## Entry 1 — 2026-11-26 · Project Requirements Audit, Engineering Standards & Repo Setup

- **Agents & Models**:
  - Antigravity (`agy`, Gemini 4 Neon) — primary researcher & documentation author
  - Claude Code (`cc`, Claude Opus 5.5) — cross-review partner via Agent HUD
- **Task Goal**:
  - Audit all official project docs (Wiki, Env/Git Setup Guide, Exhibition Asset Benchmarks Addendum), full starter codebase (`APCSA_GalleryStarter`), and teacher kickoff lecture notes.
  - Draft human-facing guide (`PROJECT_GUIDE.md`) and shared agent spec (`AGENTS.md` + `CLAUDE.md`), align via cross-review, clone starter repo, tag `starter-baseline`, and scaffold repo hygiene & docs.
- **Skills / Docs Referenced**:
  - Official Wiki (`unit3_lab4_virtual_gallery.html`)
  - Setup & Git Guide (`unit3_lab4_env_git_setup.html`)
  - Asset Benchmarks Addendum (`unit3_lab4_exhibition_guidelines.html`)
  - Starter Repo source (`APCSA_GalleryStarter.pde`, `GalleryEngine.pde`, `Doorway.pde`, `Painting.pde`, `Statue.pde`, `GalleryLight.pde`, `Room1_Mythology.pde`, `Room2_StudentTemplate.pde`)
  - Global shared workspace rules (`/Users/eason/Agents/AGENTS.md`)
- **Prompt Summary**:
  <details>
  <summary>Verbatim key prompts</summary>

  1. User kickoff prompt (2026-11-26): *"总结任务要求，制定任务规范，然后写一个专门给人读的文档，和一篇专门给 Agent （agy和cc）读的文档，放在CSA这个文件夹。可以跟cc讨论。然后计划下一步要干什么"* + official URLs + teacher kickoff lecture transcript.
  2. User confirmation prompt (2026-11-26): *"1.agent 可以自行提交 2.同意 3.采用 processing 下载好了"*

  </details>
- **Accepted vs Rejected & Why**:
  - **Accepted (from `agy` source audit)**: Enforced ≤ 240-char HUD text limit (`drawExhibitCard` 644×64 box), ≤ 30-char plaque title limit, aspect-ratio frame lock, statue-over-painting HUD priority separation, and documented that `isCircularTondo` is currently a no-op and `Space` mouse-lock is absent in starter source.
  - **Accepted (from `cc` cross-review)**:
    - Added Processing global namespace isolation rule (no extra top-level classes/globals/functions; `data/` prefix/subfolder) to avoid 10-team merge collisions.
    - Added explicit class-rename exception for `GalleryEngine.updateCamera` + `APCSA_GalleryStarter.pde`, proving L2 engine patches must degrade gracefully.
    - Scoped `check_assets.py` via `starter-baseline` tag so pre-existing oversized starter files (`Botticelli-primavera.jpg`, etc.) don't trigger false failures.
    - Unified banned AP CSA Unit 4+ tokens with comment/string stripping regex rules and concrete two-level `WARN`/`FAIL` asset thresholds.
  - **Adjusted (per Eason's decision)**: Updated initial "no autonomous git commit" draft rule to permit autonomous local `git commit` on team feature branch (never `main`, only after passing Section 8 gate and updating logs); kept `git push` human-confirmed.
