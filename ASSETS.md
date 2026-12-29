# Assets — LivingWorldMMO (CC0 / Free only)

Stand: 2026-12-29 (Schritt 09). Regel: nur CC0/MIT/Apache-2.0/GPL oder selbst erstellt. Keine proprietären/unklaren Lizenzen.

## Status / Constraints
- Disk: 99 % voll (16 GB frei, Schwelle für Downloads 30 GB) → **keine großen Downloads** in diesem Schritt.
- VRAM: RTX 4090 16 GB, llama-server aktiv (Auto-Fit ~14,9 GB). ComfyUI/UE5 nur per `./scripts/ai-rotate.sh {comfy|ue5|llama}`.
- ComfyUI `:8188` lief bereits; für echte Textur-Generierung muss llama gestoppt und danach zwingend wieder gestartet werden.

## Geplante CC0-Quellen (für Download bei freiem Disk)
| Asset-Typ | Quelle | Lizenz | Geplanter Einsatz | Status |
|---|---|---|---|---|
| Terrain-Texturen (Gras/Erde/Fels) | Poly Haven (polyhaven.com/textures) | CC0 | Landscape-Material L_Landscape (T-01) | geplant |
| Baum/Vegetation | Poly Haven Models / AmbientCG | CC0 | PCG-Forest-Surface | geplant |
| NPC-Platzhalter-Mesh | UE5 Mannequin/Quinn (Engine Content) | Epic EULA (Engine-Asset, projektintern) / Ersatz: CC0 Kenney | MassEntity-Skin Stufe 0/1 | geplant (Platzhalter) |
| UI/Icons | Kenney.nl | CC0 | HUD/Debug später | geplant |
| PBR-Texturen (Holz/Stein) | ambientcg.com | CC0 | Haus-Bau-Set T-05 | geplant |

## ComfyUI-Texturplan (lokal, eigen generiert = CC0-kompatibler Projekt-Output)
| Textur | Prompt/Workflow | Ausgabe | Lizenz/Quelle |
|---|---|---|---|
| Gras-Albedo 1k | seamless grass ground texture, top-down, PBR albedo | `Content/Textures/T_Grass_Albedo.png` | selbst generiert (ComfyUI lokal) |
| Erde-Albedo 1k | seamless dirt soil texture, top-down, PBR albedo | `Content/Textures/T_Dirt_Albedo.png` | selbst generiert |
| Fels-Albedo 1k | seamless rock cliff texture, top-down, PBR albedo | `Content/Textures/T_Rock_Albedo.png` | selbst generiert |

## Nachweis-Regel
- Jeder tatsächlich importierte Download bekommt hier: Dateiname, URL, Lizenz-Link, Download-Datum, Zielpfad.
- Keine Assets ohne Lizenznachweis in `Content/` übernehmen.

## Blender Rig/Animation (Schritt 10, verifiziert 2026-12-29)
- Quelle/Scripts (lokal): `blender-laufender-mensch/build_figur.py`, `animiere_lauf.py` (QK-02 py_compile OK).
- Headless-Verifikation (keine bestehenden .blend überschrieben, Ausgabe nur `/tmp/opencode/blender-verify/`):
  - `build_figur.py` → `figur_verify.blend` (130K), Log: `Fertig: HumanRig mit 17 Koerperteilen an x=2.0`.
  - `animiere_lauf.py` → `figur_run_verify.blend` (134K), Log: `RunCycle fertig: 39 F-Curves, Frames 1-24, zyklich`, `ACTIONS=1`.
- Blender: 5.2.2 LTS (`/home/admin/.local/bin/blender`).

### UE5-Export-Pfad (vorbereitet, noch auszuführen nach Bedarf)
- Format: **FBX** (bevorzugt für UE5 Skeletal/Anim) oder glTF 2.0.
- Ziel im Worktree: `~/LivingWorldMMO-code/Content/Characters/HumanRig/` (`SM_HumanRig.fbx`, `A_HumanRig_RunCycle.fbx`).
- Headless-Export (Beispiel, schreibt nur neue Dateien):
  - `blender --background figur_run_verify.blend --python-expr "import bpy; bpy.ops.export_scene.fbx(filepath='.../A_HumanRig_RunCycle.fbx', use_selection=False, bake_anim=True, add_leaf_bones=False)"`
- Vor Export: Armature-Namen/Bone-Mapping gegen UE5-Mannequin prüfen (Retarget später, kein Blocker für Phase 2).

## Schritt 09/10 Restriktionen
- Keine großen Downloads ausgeführt (Disk 16 GB frei). CC0-Quellen/Lizenzen oben als Nachweis-Template; tatsächliche Downloads erst nach Aufräumen.
