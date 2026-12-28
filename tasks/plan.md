# Plan / Doku Aufgaben (Terminal 1 — lokal llama)

Zuständig: Planung, Design, Aufgaben zerlegen. Keine C++-Builds hier.

> Quellen: MMORPG-Plan.md §26 Phase 2 (Zeilen 940–955: Schritte 17–20) und §51 (autonomer Betrieb).
> Reihenfolge: T-01 → T-02 → T-03 → T-04 → T-05, T-06 läuft begleitend (Fehler-Loop nach §51).

## Tickets — Phase 2 Prototype (Woche 3–8)

### T-01 · World-Partition-Test-Map 1 km² (Schritt 17)
- [ ] World-Partition-Grid 1000 m × 1000 m im UE5-Projekt anlegen (Streaming + HLOD aktivieren)
- [ ] Terrain prozedural aufbauen (Landscape-Materials), Feindetails als Free-/CC0-Assets (Quixel nur mit Lizenz-Notiz: kostenlos nur für UE5-Nutzung)
- [ ] 4 Sub-Divisions mit Test-Ladezonen markieren (Sichtweiten-Check)
- [ ] Spawn-Point + 1 Referenz-Cluster (Gebäude) als Maßstabs-Set
- **Akzeptanz:** Map lädt komplett; durchlaufen über volle 1 km² ohne Hitches > 100 ms; World-Partition-Stats ohne Fehlermeldungen.
- **Messpunkte:** FPS (1080p/Medium), RAM/VRAM-Spitze, Streaming-Hitch-Zeit, Cold-Start-Ladezeit.

### T-02 · MassEntity-Test 1000 NPCs (Schritt 18, Skalierung 10×)
- [ ] MassEntity-Setup: 1000 NPC-Entitäten mit Instanced/Simple-Skin-Rendering
- [ ] LOD-Konzept spec: 3 Stufen (voll / vereinfacht / gebacken) + Cull-Distanzen
- [ ] Wander-Bewegung als Processor, anbindbar an Utility-AI (T-03)
- **Akzeptanz:** 1000 NPCs gleichzeitig auf T-01-Map aktiv; ≥ 30 FPS im dichtesten Cluster; 30-min-Lauf ohne Entity-Korruption/Crash.
- **Messpunkte:** CPU-Game-Thread-Frametime, GPU-Frametime, Updates/s, Speicher pro 1000 Entitäten.

### T-03 · NPC-Bedürfnis-System: Datenmodell + Utility-AI (Schritt 18)
- [ ] Datenmodell spec: Bedürfnisse `Hunger`, `Durst`, `Energie`, `Sozial`, `Unterkunft` (Skala 0–100, Decay-Rate pro Typ)
- [ ] Utility-Scoring: Score = Gewicht × (100 − Bedürfniswert); Neubewertung alle 5 s pro NPC
- [ ] Erste 3 Bedürfnisse (Hunger/Durst/Energie) implementierfähig ausarbeiten: Trigger-Zonen (Speise-, Wasser-, Schlafplatz) + Handlungs-Keys
- [ ] Debug-Ausgabe definieren: Utility-Scores als Log + On-Screen pro NPC
- **Akzeptanz:** 100 NPCs versorgen sich an einem Sim-Tag selbstständig (alle Bedürfnisse bleiben > 20 %); Entscheidungs-Log pro NPC nachvollziehbar.
- **Messpunkte:** Bedürfnis-Verlauf pro NPC (stündlich), Entscheidungsquote, Anteil NPCs im Notzustand (< 10 %).

### T-04 · 10-Spieler-LAN-Multiplayer-Test (Schritt 19)
- [ ] Dedicated-Server-Start für LAN (offline) dokumentieren
- [ ] 10 Clients: Verbinden, Spawn, Bewegung, Chat-Sync testen
- [ ] Parallel-Lasttest: 10 Spieler + 100 NPCs (aus T-02) repliziert
- **Akzeptanz:** 30 min stabil mit 10 Spielern; LAN-Latenz p95 < 100 ms; keine Sim-Divergenz bei NPCs.
- **Messpunkte:** Ping p50/p95, Bandbreite pro Client, Server-Frametime, Divergenz-Zähler.

### T-05 · Erster Haus-Bau-Test (Schritt 20)
- [ ] Bau-Stufen-Spec: Fundament → Wände → Dach → Türen/Fenster (je 1 Schritt, step-by-step)
- [ ] Platzierung mit Snap-Preview + Abbau (50 % Ressourcen zurück) specpen
- [ ] 1 Test-Haus von 1 Spieler bauen lassen; Doku mit Screenshots ins Repo
- **Akzeptanz:** Haus steht stabil (Kollisions-Check ok), Abbau funktioniert, Build-Dauer < 10 min.
- **Messpunkte:** Zeit pro Bauschritt, Piece-Count, Frame-Drops im Bau-Modus.

### T-06 · Autonomer Betriebs-Loop (aus §51)
- [ ] Test-Ergebnisse, Logs, Screenshots → GitHub `unreal-engine-build-log` (Ablauf notieren)
- [ ] Fehler-Loop definieren: Loganalyse → Fix-Versuch → Retry (max 3×) → sonst Doku im Repo
- [ ] Nach Erfolg je Ticket: nächstes Phase-2-Ticket abarbeiten (§51-Punkt 6)
- **Akzeptanz:** Jedes abgeschlossene Ticket hat Log + Screenshot + QA-Notiz im Repo.
- **Messpunkte:** Retry-Count pro Ticket, Time-to-Green, Blocker-Dauer.

## Status
- [ ] T-01 World Partition Map 1 km²
- [ ] T-02 MassEntity 1000 NPCs
- [ ] T-03 NPC-Bedürfnis-System
- [ ] T-04 LAN-Test 10 Spieler
- [ ] T-05 Haus-Bau-Test
- [ ] T-06 Autonomer Loop

## Schnittstelle zu Code (Terminal 2)
- Fertige Specs/Entscheidungen hier als Checkbox abhaken.
- Code-Agent arbeitet in `~/LivingWorldMMO-code` (Branch `feat/code`) und meldet Ergebnisse zurück.