# Projekt-Manifest (Auftrag für Qwen4-35B)

Jede Zeile: **Projekt · Pfad · Status · Richtige Tools · Anleitung**

| # | Projekt | Pfad | Status | Tools | Anleitung / Referenz |
|---|---|---|---|---|---|
| 1 | **UE5 MMORPG (LivingWorld)** | `~/LivingWorldMMO-code` (Branch `feat/code`), Doku hier | 🟢 Schritte 01–13 abgeschlossen (T-01..T-03 committed, UBT OK, `qa.sh` 6/6); Smoke-Test/Assets/Merge manuell offen (F-016: kein Merge per User-Entscheid) | `build-ue5.sh`, UBT, `UnrealEditor`, `git worktree` | `ABSCHLUSSBERICHT.md`, `MMORPG-Plan.md` §26/§51, `CHECKLISTEN.md` D/F, `logs/sandbox/step-13/ERGEBNIS.md` |
| 2 | **UE5 Source-Build** | `~/UnrealEngine` | ✅ fertig (7547 Module) | `build-ue5.sh`, `~/ue5-build.log` | `README.md`, `build-ue5.sh` |
| 3 | **Blender Laufender Mensch** | `~/Dokumente/vscodium/blender-laufender-mensch` | ✅ Rig+RunCycle fertig, Erweiterungen offen | `blender --background`, `build_figur.py`, `animiere_lauf.py` | `docs/architektur.md`, `README.md` |
| 4 | **OpenCode + llama Setup-Doku** | `~/opencode-llama-tutorial`, `~/Dokumente/vscodium/Wie-der-KI-Assistent-gestartet-wird.md` | ✅ dokumentiert, aktualisierbar | `opencode`, `llama-server`, `~/.config/opencode/opencode.jsonc` | `01-opencode.md` … `04-dokumentation.md` |
| 5 | **NeHe OpenGL Tutorials** | `tutorials/nehe-opengl/` | ✅ geklont (MIT), nicht kompiliert | `g++`, `cmake`, `freeglut/GLFW` | `tutorials/nehe-opengl/README`, https://github.com/gamedev-net/nehe-opengl |
| 6 | **ComfyUI / Stable Diffusion** | `~/AI/ComfyUI`, `~/AI/stable-diffusion-webui-neo` | 🟢 Dienst läuft, Assets optional | `~/AI/start-comfyui.sh`, `http://127.0.0.1:8188` | `TOOLS-UND-RESSOURCEN.md` §2/§5, `ai-rotate.sh comfy` |
| 7 | **DDNSS Website** | `www.service` (`unicbda.ddnss.de:8443`) | ✅ aktiv | `systemctl --user`, `~/www-ufw.sh` | `TOOLS-UND-RESSOURCEN.md` §1 |
| 8 | **Asset-Bibliothek (CC0/HF)** | `~/.cache/huggingface`, `~/AI/models`, Poly Haven | 🟢 geladen, Bedarfsliste offen | `hf`, `ollama pull`, `https://api.polyhaven.com/files/<id>` | `TOOLS-UND-RESSOURCEN.md` §5, `CHECKLISTEN.md` E |
| 9 | **GitHub-Repos (`unicbda-droid`)** | `~/Dokumente/vscodium`, `~/UnrealEngine`, `~/AI/*`, … | 🟢 lokal + remote; Doku-Repo `ue5-mmorpg-ki-manager` synchronisiert (Stand 13/13) | `gh repo list`, `git` | `TOOLS-UND-RESSOURCEN.md` §6 |
| 10 | **Thunderbird / Krita / GIMP / Docker** | System | ✅ installiert | `/usr/bin/thunderbird`, `krita`, `gimp`, `docker` | `TOOLS-UND-RESSOURCEN.md` §2 |

Legende: ✅ fertig · 🟢 betriebsbereit · 🔄 offen (Arbeit)

## Ziel des Auftrags
Alle 🔄-Punkte abarbeiten, 🟢-Punkte nach Bedarf vervollständigen, ✅-Punkte nicht regressieren — mit Qualitätskontrolle (`./scripts/qa.sh`) vor jedem „fertig“.
