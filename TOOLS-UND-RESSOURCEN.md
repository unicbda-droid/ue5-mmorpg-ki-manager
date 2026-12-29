# Toolchain & Ressourcen (Open Source / Free)

Stand: 28.12.2026 · Rechner: `admin@CachyOS` · RTX 4090 Laptop (16 GB VRAM), 32 GB RAM

## 1. Laufende Dienste

| Dienst | Adresse | Zweck | Start / Stop |
|---|---|---|---|
| **llama-server** (Qwen4-35B-A3B Q4_K_M GGUF) | `http://127.0.0.1:8080/v1` | Lokales LLM (OpenCode `llama/qwen4-35b`) | `systemctl --user start/stop llama-server` |
| **ComfyUI** (Stable Diffusion / Flux) | `http://127.0.0.1:8188` | Bildgenerierung | `~/AI/start-comfyui.sh` / `pkill -f ComfyUI/main.py` |
| **DDNSS / www.service** | `https://unicbda.ddnss.de:8443` | Statische Website | `systemctl --user start/stop www.service` |
| **Ollama** | `http://127.0.0.1:11434` | Zweites lokales LLM (bei Bedarf) | `~/AI/start-ollama.sh` / `pkill ollama` |
| **ollama-review.sh** (Projekt) | `http://127.0.0.1:11434` (CPU-only, `OLLAMA_NUM_GPU=0`) | Modelle **nacheinander** laden/entladen (immer nur 1) | `./scripts/ollama-review.sh {status|stop|qwen3b|deepseek8b|granite8b|granite20b|run <model>}` |

**Ollama-Modell (neu geladen, Apache-2.0):** `qwen2.5:3b` (1,9 GB) — passt in die restliche VRAM, wenn ComfyUI pausiert.

## 2. Weitere installierte / freie Tools

| Tool | Pfad / Befehl | Lizenz / Quelle |
|---|---|---|
| Stable Diffusion WebUI Neo / Forge | `~/AI/stable-diffusion-webui-neo`, `~/AI/start-forge.sh` | Open Source (AGPL) |
| ComfyUI Desktop AppImage | `~/Downloads/comfyui-desktop-2-1.1.6x86_64.AppImage` | Open Source |
| Blender 5.2.2 LTS | `~/.local/bin/blender` | GPL |
| Krita, GIMP | `/usr/bin/krita`, `/usr/bin/gimp` | GPL |
| Thunderbird | `/usr/bin/thunderbird` | MPL / GPL |
| OpenCode + lokale Models-Doku | `~/opencode-llama-tutorial`, `~/Dokumente/vscodium/Wie-der-KI-Assistent-gestartet-wird.md` | MIT / lokal |
| GitHub CLI (Account `unicbda-droid`) | `~/.local/bin/gh` | MIT |
| Build-Tools | `cmake`, `g++`, `git`, `curl`, `python3` | Open Source |

## 3. Open-Source KI-Plattformen (Bionic / Anything)

| Projekt | Lizenz | GitHub | Zweck |
|---|---|---|---|
| **Bionic-GPT** | Apache-2.0 | https://github.com/bionic-gpt/bionic-gpt | Self-hosted Agentic AI, On-Premise / Air-Gapped |
| **AnythingLLM** | MIT | https://github.com/Mintplex-Labs/anything-llm | Dokumente-Chat & RAG, multi-provider, local-first |
| **LM Studio Bionic** | frei (Local) | https://www.lmaistudio.com/ | Lokaler Agent (LM Studio Runtime, llama.cpp) |
| **Angra** | BSL-1.0 | https://github.com/shokribardiya/Angra-AI-Model-Collaboration-Bridge-.-Bardiya-Shokri- | Bridge zur Modell-Koordination lokal (LM Studio / Bionic) |

> Nicht automatisch installiert (spart 50 GB freien Disk-Space). Bei Bedarf:
> `git clone https://github.com/Mintplex-Labs/anything-llm.git ~/AI/anything-llm`
> `git clone https://github.com/bionic-gpt/bionic-gpt.git ~/AI/bionic-gpt`

## 4. Tutorials & Lernquellen (frei)

| Quelle | Lizenz | Lokal / Link |
|---|---|---|
| **NeHe OpenGL Lessons** (GameDev.net Archiv, 43 Plattformen/Sprachen) | MIT | `tutorials/nehe-opengl/` (geklont) · https://github.com/gamedev-net/nehe-opengl |
| NeHe mit GLFW | MIT | https://github.com/pjreddie/NeHe-Tutorials-Using-GLFW |
| NeHe mit Qt5 | LGPL-3.0 | https://github.com/cwc1987/NeHe_OpenGL_Qt5 |
| OpenCode + lokales llama Setup (deutsch) | lokal | `~/opencode-llama-tutorial/01-opencode.md` … `04-dokumentation.md` |
| llama.cpp / Qwen4 / Blender-MCP Setup | lokal | `~/Dokumente/vscodium/blender-laufender-mensch/docs/setup-llama-opencode-blender.md` |
| Blender Rigging & Animation (Laufzyklus) | lokal | `~/Dokumente/vscodium/blender-laufender-mensch/docs/architektur.md` |

## 5. Assets & Modelle (Open Source / CC0)

| Quelle | Lizenz | Nutzung |
|---|---|---|
| Hugging Face Cache `~/.cache/huggingface` (16 GB) | Apache/MIT (je Repo) | `Qwen4-35B-A3B`, `granite-3.1-8b-instruct`, `ERNIE-4.5-21B-A3B-PT`, `Qwen4-35B-A3B-GGUF`, `flux_text_encoders` |
| GGUF-Ordner `~/models/qwen4-gguf/` | Apache-2.0 | llama-server (aktiv: Original Q4_K_M + `mmproj`) |
| GGUF-Ordner `~/Qwen4-35B-A3B-Uncensored-GGUF/` | Apache-2.0 | Alternativ: Le-Labs Abliterated Q4_K_M (gleiche Architektur/Größe/VRAM, 70 Matrizen modifiziert); `mmproj` von Original rüberkopiert (SHA256 identisch) |
| Ollama `qwen2.5:3b`, `qwen:latest`, `deepseek-r1-abliterated:8b`, `qwen4:35b-a3b` | Apache/MIT | `ollama list` |
| Poly Haven (`https://api.polyhaven.com`) | **CC0** | 522 3D-Modelle + Texturen/HDRIs, frei kommerziell nutzbar |
| `~/AI/models`, `~/AI/video-models` | lokal | ComfyUI / SD / Video-Modelle |

## 6. Eigene GitHub-Repos (`unicbda-droid`)

- `unreal-engine-build-log` (UE5 Build-Log & MMORPG-Plan)
- `opencode-llama-tutorial` (Setup-Doku)
- Weitere lokale Repos: `~/UnrealEngine`, `~/LivingWorldMMO`, `~/AI/*`, `~/sceneforge`, `~/Arena2004`, `~/openclaw`, `~/voice-agent`, `~/Automated-Video-Generator`, `~/Dokumente/vscodium/blender-laufender-mensch`

Liste live: `gh repo list unicbda-droid --limit 100`

## 7. VRAM-Budget & Rotationsregel

**16 GB VRAM reichen nicht für alles gleichzeitig:**

| Kombination | VRAM | Machbar? |
|---|---|---|
| llama-server (16k, **Auto-Fit / max. Layer** ≈ 14–15 GB) allein | ~14–15 GB | ✅ ja (schnellste Inferenz, Rest ~1–2 GB) |
| llama-server (Parallel-Config `llama-parallel.sh`, 16 Layer ≈ 11 GB) | ~11 GB | ✅ ja, ComfyUI idle möglich |
| + UE5-Editor (10–12 GB) | >24 GB | ❌ nein → `ai-rotate.sh ue5` stoppt llama |
| ComfyUI Bildgenerierung (6–10 GB) + llama | >20 GB | ❌ nein → `ai-rotate.sh comfy` stoppt llama |

> **Auto-Fit (Tipp):** Ohne `--n-gpu-layers` legt llama.cpp automatisch **maximal viele Layer auf die GPU** → deutlich schneller für die Agenten-Schritte. Der systemd-Service nutzt deshalb Auto-Fit. `scripts/llama-parallel.sh` behält bewusst ein fixes Limit für Koexistenz mit ComfyUI/Editor.
> **Kontext-/Speed-Fix (F-001…F-013):** `opencode run` lädt agentisch mehrere Doku-Dateien → 18.656 Tokens > 16k. Lösung: **isoliertes Schritt-Sandbox-Verzeichnis** (`logs/sandbox/step-N` mit nur `AUFGABE.md`) + `-c 32768 -n 16384` (Auto-Fit, VRAM ~14,9 GB). Slot-Default 45 min.

### A/B-Wechsel Original ↔ Uncensored (nur im Status `idle`, nie während eines Schritts)
```bash
# 1) Service stoppen
systemctl --user stop llama-server
# 2) -m im Unit auf Abliterated-00001 umstellen (mmproj liegt im selben Ordner), --jinja ergaenzen
sed -i 's|/home/admin/models/qwen4-gguf/Qwen4-35B-A3B-Q4_K_M-00001-of-00003.gguf|/home/admin/Qwen4-35B-A3B-Uncensored-GGUF/Qwen4-35B-A3B-Abliterated-Q4_K_M-00001-of-00003.gguf|; s|/home/admin/models/qwen4-gguf/mmproj-Qwen4-35B-A3B-F16.gguf|/home/admin/Qwen4-35B-A3B-Uncensored-GGUF/mmproj-Qwen4-35B-A3B-F16.gguf|' ~/.config/systemd/user/llama-server.service
systemctl --user daemon-reload && systemctl --user start llama-server
# 3) Test: ./scripts/qa.sh (6/6) + opencode run --model llama/qwen4-35b "Antworte nur: OK"
```
Rueckwechsel: gleiche `sed`-Ersetzung umgekehrt (oder `llama-server.service` aus dem Publish-Repo kopieren). **Disk-Hinweis:** beide Modelle liegen derzeit nebeneinander (~62 GB); `/` hat 16 GB frei, keine weiteren grossen Downloads ohne Aufraeumen.

**Rotations-Skript:**
```bash
./scripts/ai-rotate.sh status
./scripts/ai-rotate.sh ue5       # llama + Comfy stoppen, Editor frei
./scripts/ai-rotate.sh llama     # Comfy stoppen, llama starten
./scripts/ai-rotate.sh comfy     # llama stoppen, Comfy starten
./scripts/ai-rotate.sh ollama3b  # qwen2.5:3b laden (kleines 2. Modell)
```

## 8. Inventar live prüfen

```bash
./scripts/tools-inventory.sh
```
