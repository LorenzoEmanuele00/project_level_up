# LevelUp — Design spec per Claude Code

App mobile **Flutter** di habit tracking gamificato (RPG). Questo file spiega **dove** trovare le informazioni di design, **come** tradurle in codice e **quali processi/flussi** implementare.

---

## 0. Fonti di verità (leggi in quest'ordine)

| File | Cosa contiene | Come usarlo |
|---|---|---|
| `design.md` (questo) | Mappa, regole, flussi, convenzioni | Leggi sempre per primo. È la specifica di riferimento |
| `LevelUp Design System.dc.html` | Design system: token, componenti con varianti/stati, viste, navigazione, modello dati, regole, motion | Documento di progettazione. Consultalo per i valori visivi (colori, misure, raggi, curve) leggendo i testi e le tabelle delle sezioni (vedi §1) |
| `LevelUp - Design-system.html` | Prototipo interattivo | Solo riferimento visivo da aprire nel browser |

**Questi file sono progettazione, non codice da riusare.** Non leggere, copiare o portare nessuno script, logica o markup dai file HTML. Tutto il necessario per implementare è descritto in questo documento e nelle specifiche testuali del Design System. Ogni altro file nella cartella va ignorato.

---

## 1. Come navigare il Design System

Ogni sezione e componente del Design System ha un anchor (`#id`). Apri il documento nel browser e vai all'anchor, oppure cerca il titolo della sezione. Leggi titoli, tabelle e note: non serve (e non va) interpretare il markup.

**Sezioni**
- `#intro` principi · `#domini` indice per dominio
- `#t-colori` token semantici chiaro/scuro
- `#t-accenti` 5 palette accento + derivati
- `#t-hue` hue habit, stat pastel, tier medaglie, rarità reward
- `#t-tipo` scala tipografica
- `#t-spazi` spacing, raggi, ombre + schema Dart di riferimento
- `#t-icone` chiavi icone (set Streamline line)
- `#atomi` · `#molecole` · `#organismi`
- `#viste` inventario viste · `#navigazione` mappa transizioni
- `#dati` modello dati + schema Dart di riferimento
- `#regole` regole di gioco + simulatore
- `#motion` curve e animazioni

**Componenti (anchor → widget Flutter)**

| Anchor | Livello | Widget |
|---|---|---|
| `#c-button` | atomo | `LuButton(variant, size)` |
| `#c-iconbtn` | atomo | `LuIconButton` |
| `#c-check` | atomo | `LuCheck` (HabitCheck / SelectCheck) |
| `#c-toggle` | atomo | `LuToggle` |
| `#c-segmented` | atomo | `LuSegmented<T>` |
| `#c-chip` | atomo | `LuChoiceChip` |
| `#c-field` | atomo | `LuTextField` |
| `#c-progress` | atomo | `LuProgressBar` |
| `#c-ring` | atomo | `LuProgressRing(size)` |
| `#c-avatar` | atomo | `LuAvatar(mode, expRing)` |
| `#c-pill` | atomo | `LuPoints` (pill / badge) |
| `#c-icontile` | atomo | `LuIconTile(size, hue)` |
| `#c-medal` | atomo | `LuMedal(tier, state)` |
| `#c-steps` | atomo | `LuStepper`, `LuDots`, divider, sheet handle |
| `#c-swatch` | atomo | `LuSwatch`, `LuIconCell` |
| `#c-habittile` | molecola | `LuHabitTile(habit, onComplete, onOpen)` |
| `#c-stat` | molecola | `LuStat(kind, tone)` |
| `#c-sectionhead` | molecola | `LuSectionHeader` |
| `#c-empty` | molecola | `LuEmptyState` |
| `#c-reward` | molecola | `LuRewardCard`, `LuRedeemedRow` |
| `#c-medalrow` | molecola | `LuMedalRow(track)` |
| `#c-consistency` | molecola | `LuConsistencyRow` |
| `#c-settings` | molecola | `LuSettingsRow(trailing)` |
| `#c-select` | molecola | `LuClassCard`, `LuDifficultyOption`, `LuTierOption`, `LuStarterHabitCard` |
| `#c-note` | molecola | `LuNote(tone)` |
| `#c-toast` | molecola | `LuToast` |
| `#c-hero` | organismo | `LuHeroBlock` |
| `#c-medalstrip` | organismo | `LuMedalStrip` |
| `#c-chart` | organismo | `LuWeekChart` |
| `#c-sheethead` | organismo | `LuSheetHeader`, `LuFormHeader` |
| `#c-sheet` | organismo | bottom sheet / `HabitDetailSheet` |
| `#c-overlay` | organismo | `LuExpOverlay`, `LuLevelUpOverlay`, `LuRewardOverlay` |
| `#c-onboarding` | organismo | `LuOnboardingPager` |
| `#c-register` | organismo | `LuStepScaffold` |

Ogni card ha un footer con la **specifica** (misure, stati, regole): è la parte da leggere per implementare.

**Leggere i valori:** usa i nomi dei token delle tabelle (`surface`, `elev`, `text2`…), mai valori esadecimali sparsi. In Dart: `context.colors.surface`.

---

## 2. Architettura Flutter consigliata

```
lib/
  main.dart
  app/router.dart                 # go_router
  l10n/                           # ARB (it sorgente, en) + AppLocalizations generato (committato)
  theme/
    tokens.dart                   # Spacing, AppRadius, Shadows, Motion
    colors.dart                   # ThemeExtension<AppColors> light/dark(accent)
    text.dart                       # AppText (Space Mono)
    icons.dart                 # chiave → asset SVG
  domain/
    models.dart                   # Hero, Habit, Reward, Redemption, Completion, enum
    game_rules.dart               # funzioni pure (vedi §4)
    medals.dart                   # MedalTrack + soglie
  data/                           # repository (locale + sync cloud)
  state/                          # controller (Riverpod / Bloc)
  ui/
    atoms/ molecules/ organisms/  # widget (senza prefisso Lu)
    screens/                      # una cartella per vista (§5)
    overlays/                     # feedback overlay + toast
    l10n/                         # extension context.l10n + etichette enum
assets/
  fonts/SpaceMono-*.ttf
  icons/*.svg                     # set Streamline (line), scaricati dalla libreria ufficiale
```

**Regole**
- I widget usano solo token (`context.colors.*`, `AppText.*`, `Spacing.*`), mai hex.
- I colori **non** si salvano nel modello: si salvano chiavi (`hue`, `icon`, `tier`, `accent`) risolte dal tema.
- `game_rules.dart` è logica pura e testabile, senza UI.
- I widget sono stateless dove possibile: lo stato sta nei controller.
- Font: Space Mono 400/700 (+ italic 400). Nessun altro font.

---

## 3. Theming

- Due temi (`light` default, `dark`) con la stessa struttura. Vedi tabella `#t-colori`.
- **Accento** scelto dall'utente tra 5 palette: Terra `#d9614c`, Ambra `#cf9c4d`, Salvia `#5b9c6f`, Ardesia `#5988c0`, Rosa `#c56b7a`. Chiavi nel codice (inglesi, le etichette localizzate stanno nel layer l10n): `terracotta`, `amber`, `sage`, `slate`, `rose`.
- Derivati calcolati a runtime:
  - `accentDeep = shade(accent, .28)` (scurisce del 28%)
  - `accent2 = shade(accent, -.12)` (schiarisce)
  - `accentSoft = accent @ α .09 (light) / .15 (dark)`
  - `accentLine = accent @ α .32`
  - `obGlow = accent @ α .12 (light) / .22 (dark)`
- Hue habit: `red` usa sempre l'accento; `blue/teal/green/gold` sono fissi (tabella `#t-hue`).
- Stat pastel, tier medaglie e overlay **non** cambiano con il tema.

---

## 4. Regole di gioco (implementare in `game_rules.dart`)

Costanti configurabili: `expPerLevel = 100`, `rpPerLevel = 5` (range 3–10).

| Regola | Valore |
|---|---|
| EXP per completamento | facile (`easy`) 10 · media (`medium`) 20 · difficile (`hard`) 40 (fissa) |
| Completamento | max 1 al giorno per habit |
| Level up | `while (exp >= expPerLevel) { exp -= expPerLevel; level++; rp += rpPerLevel; }` |
| Costo reward | piccola (`small`) 10 · media (`medium`) 25 · grande (`large`) 60 RP |
| Livelli per reward | `ceil(cost / rpPerLevel)` (mostrato nel form reward; la funzione di dominio nasce con la card UI che lo mostra) |
| Riscatto | se `rp >= cost`: `rp -= cost`, crea `Redemption` e rimuovi la reward dalla lista disponibili; altrimenti toast con `cost - rp` |
| Streak | +1 a ogni completamento (anche oltre la quota settimanale di una `xN`, sempre max 1 al giorno). Azzeramento lazy (`refreshStreak`, nessun job): l'ultimo completamento è il `Completion` più recente della habit (non c'è `lastCompletedAt`) e la sua frequenza decide la regola. Giornaliera: si azzera se passa un giorno senza completarla. `xN`: si azzera se la settimana lun–dom si chiude sotto quota, giudicata con la frequenza con cui è stata fatta (`Completion.frequency`, se mista quella dell'ultimo completamento), non con quella attuale della habit; una settimana senza completamenti è fallita. Nella settimana di creazione la quota è `min(N, giorni rimasti fino a domenica)` (`Habit.createdAt`). Lo storico dei completamenti è la fonte di verità: `complete`/`refreshStreak` ricevono la finestra dall'inizio della settimana precedente a `now` (lista vuota con streak > 0 = ultimo completamento più vecchio = streak azzerata). |
| Missione giornaliera | `questPct = doneToday / dueToday`; completata = tutte le dovute fatte |
| Medaglie | 4 tracce × 3 tier (tabella `#regole`): streak 10/50/100, completamenti 25/100/250, livello 5/15/30, riscatti 1/5/12 |

**Ricalcolo dallo storico** (`domain/progress_replay.dart`, per il futuro sync, non ancora usato dall’app): EXP, livello, punti e streak si ricostruiscono da completamenti e riscatti. Una habit completata su due dispositivi lo stesso giorno e una reward riscattata due volte contano una volta sola. Se i punti non bastano per due reward diverse, restano riscattate entrambe e i punti vanno a 0, senza debito. Le reward eliminate lasciano traccia nella tabella `deletions`.

**Pseudocodice completamento**
```dart
// Pseudocodice di riferimento: l'implementazione reale (lib/domain/game_rules.dart)
// usa GameHero (non Hero, collide con Flutter), CompletionFeedback al posto di
// Overlay, risultati sealed (Completed / AlreadyDoneToday / HabitArchived) e
// riceve id e completamenti (dall'inizio della settimana precedente a now)
// come parametri. "Già fatta oggi" e "ultimo completamento" si ricavano da
// quei completamenti: Habit non ha lastCompletedAt.
CompletionResult complete(Hero hero, Habit h, DateTime now, Iterable<Completion> weekCompletions) {
  if (isDoneOn(h, now, weekCompletions)) return CompletionResult.noop();
  final fresh = refreshStreak(h, today: now, completions: weekCompletions);
  final habit = fresh.copyWith(streak: fresh.streak + 1, totalCompletions: fresh.totalCompletions + 1);
  var exp = hero.exp + h.exp, level = hero.level, rp = hero.rewardPoints, gained = 0;
  while (exp >= expPerLevel) { exp -= expPerLevel; level++; rp += rpPerLevel; gained += rpPerLevel; }
  final overlay = gained > 0 ? Overlay.levelUp(rp: gained) : Overlay.exp(exp: h.exp, name: h.name);
  return CompletionResult(hero.copyWith(exp: exp, level: level, rewardPoints: rp), habit, overlay, Completion(h.id, now, h.exp, h.frequency));
}
```

---

## 5. Viste (15)

Dettaglio completo in `#viste`. Riepilogo:

| # | Vista | Tipo | Route | Widget |
|---|---|---|---|---|
| 01 | Registrazione (5 passi) | flusso | `/register` | `RegisterFlow` |
| 02 | Onboarding "Come funziona" (4 card) | overlay | — | `OnboardingOverlay` |
| 03 | Home · Oggi | root | `/` | `HomeScreen` |
| 04 | Tutte le Habits | sheet full | `/habits` | `AllHabitsSheet` |
| 05 | Dettaglio habit | bottom sheet | modal | `HabitDetailSheet` |
| 06 | Form habit | modale | `/habits/new`, `/habits/:id/edit` | `HabitFormScreen` |
| 07 | Profilo | sheet full | `/profile` | `ProfileSheet` |
| 08 | Impostazioni | bottom sheet | modal | `SettingsSheet` |
| 09 | Reward Shop (Disponibili / Sbloccate) | sheet full | `/rewards` | `RewardShopSheet` |
| 10 | Form reward | modale | `/rewards/new` | `RewardFormScreen` |
| 11 | Missione di oggi (statistiche) | sheet full | `/mission` | `MissionStatsSheet` |
| 12 | Overlay EXP | overlay | — | `ExpGainOverlay` |
| 13 | Overlay Level Up | overlay | — | `LevelUpOverlay` |
| 14 | Reward sbloccata | overlay | — | `RewardUnlockedOverlay` |
| 15 | Punti insufficienti | toast | — | `InsufficientToast` |

**Nessuna tab bar.** La Home è l'unico hub: Avatar → Profilo, pill punti → Reward Shop, area statistiche → Missione, "Vedi tutte" → Tutte le habits.

**Presentazioni**
- *sheet full*: route a schermo intero con transizione dal basso (`rise`, 380ms), fondo `canvas`, header `LuSheetHeader` con chevron giù.
- *bottom sheet*: `showModalBottomSheet`, scrim α.55, raggio 26 in alto, handle 40×5.
- *modale*: route full screen, fondo `bg`, `LuFormHeader` (Annulla · titolo · Salva).
- *overlay*: sopra tutto, uno alla volta. Quelli di feedback (12–14, toast) sono sempre scuri; l'onboarding (02) invece segue il tema: fondo traslucido e blur 22 sulla Home (`theme/onboarding_style.dart`).

---

## 6. Flussi

### F1 · Primo avvio → registrazione → onboarding
```
Avvio ──(nessun Hero salvato)──▶ /register
  Passo 1 Nome           (facoltativo, max 24 caratteri, fallback "Eroe")
  Passo 2 Aspetto        Iniziale | Icona (default target) + colore personaggio (5 palette)
  Passo 3 Classe         facoltativa; un secondo tap la toglie
  Passo 4 Prime habit    multi-selezione dal catalogo (8)
  Passo 5 Account        solo "Salta per ora" (Apple / Google / email arrivano con PLU-24)
  ──▶ crea Hero(level 1, exp 0, rp 0) e le habit scelte (se nessuna: le prime 3 del catalogo)
  ──▶ OnboardingOverlay (4 card: Completa → EXP → Reward points → Premi)
  ──▶ invito ai promemoria (vedi F7)
  ──▶ Home
```
- Guardia (`app/router.dart`): senza Hero ogni percorso porta a `/register`; con un Hero non ci si rientra. Mentre l'Hero è in caricamento o in errore non si reindirizza.
- Nulla viene salvato prima del passo 5: la bozza e l'onboarding stanno solo in memoria (chiudendo l'app si riparte dal passo 1, o dalla Home senza onboarding). Hero e habit si scrivono insieme (`GameRepository.createHeroWithHabits`, che rifiuta un secondo Hero).
- Back (anche quello di Android) visibile dal passo 2. Segmenti progressivi in accento.
- CTA: "Avanti" (1–3), "Quasi fatto" (4), "Salta per ora" (5). Se il salvataggio fallisce, messaggio e nuovo tentativo.
- La classe imposta l'accento e preseleziona le habit solo se non sono stati scelti a mano; toglierla riporta Terra e nessuna habit.
- Onboarding: "Salta" nelle card 1–3, ultima CTA "Inizia ora"; back = card precedente (nulla sulla prima); un tap fuori non chiude.

**Catalogo delle prime habit** (in quest'ordine; il nome si salva nella lingua corrente):

| # | Nome | Difficoltà | Frequenza | Icona | Hue |
|---|---|---|---|---|---|
| 1 | Allenamento | difficile | 3× | `gym` | red |
| 2 | Lettura 20 min | facile | ogni giorno | `book` | blue |
| 3 | Meditazione | facile | ogni giorno | `yoga` | green |
| 4 | Progetto creativo | media | 3× | `paint` | gold |
| 5 | Corsa | media | 3× | `run` | red |
| 6 | Bere acqua | facile | ogni giorno | `water` | blue |
| 7 | Studio 30 min | media | 5× | `pencil` | teal |
| 8 | Dormire presto | facile | ogni giorno | `sleep` | teal |

**Classi** (habit per numero di catalogo):

| Classe | Descrizione | Icona | Habit | Accento |
|---|---|---|---|---|
| Guerriero (`warrior`) | Forza & fitness | `gym` | 1, 5 | `terracotta` |
| Studioso (`scholar`) | Mente & apprendimento | `book` | 2, 7 | `slate` |
| Monaco (`monk`) | Equilibrio & mindfulness | `yoga` | 3, 8 | `sage` |
| Creatore (`creator`) | Creatività & progetti | `paint` | 4, 7 | `rose` |
| Esploratore (`explorer`) | Energia & avventura | `run` | 5, 6 | `amber` |

### F2 · Completare una habit (ciclo principale)
```
Home › HabitTile › tap check     (oppure Dettaglio › "Completa ora")
  ├─ già fatta oggi → noop (check pieno, CTA "Già completata oggi" disabilitata)
  └─ game_rules.complete()
       ├─ nessun level up → ExpGainOverlay(+EXP, barra livello) → Continua → Home
       └─ level up        → LevelUpOverlay(confetti, +RP)
                              ├─ "Vai al Reward Shop" → /rewards
                              └─ "Continua più tardi" → Home
```
Aggiornamenti UI: tile in stato *done* (opacità .72), HeroBlock (FATTE, EXP, barra missione), avatar ring EXP, pill RP. Se tutte le dovute sono fatte, la griglia è sostituita da `LuEmptyState` "Tutto fatto per oggi".

### F3 · Gestire habit
```
Tutte le habits › (+)        → Form habit (nuova): icona, nome, difficoltà, frequenza → Salva
Dettaglio › Modifica         → Form habit (precompilato) → Salva
Dettaglio › Archivia         → archived = true → chiude il sheet
```
- Nome vuoto → "Nuova habit". Default: difficoltà media, ogni giorno, icona `target`, hue `teal`.
- L'EXP **non** è modificabile: deriva dalla difficoltà (`LuNote` informativo nel form).

### F4 · Reward
```
Reward Shop › (+) | EmptyState "Crea reward" → Form reward: nome, nota, rarità → Salva → Reward Shop
Reward Shop › RewardCard › Sblocca
  ├─ rp >= cost → RewardUnlockedOverlay → "Fantastico" → tab Sbloccate aggiornata
  └─ rp <  cost → InsufficientToast ("Ti mancano N punti")
```
- Lista disponibili ordinata per costo crescente.
- Lo stato della card (sbloccabile / bloccata) si ricalcola da `hero.rewardPoints`.

### F5 · Profilo e impostazioni
```
Home › Avatar → Profilo: ring livello, EXP, 4 StatCard, accento (5 swatch), medaglie per traccia, toggle tema
Profilo › ingranaggio → Impostazioni: tema scuro, sync cloud (stato), promemoria (switch + orari, vedi F7)
```
Cambiare accento o tema aggiorna subito l'intero `ThemeData`.

### F6 · Missione / statistiche
```
Home › area statistiche HeroBlock → Missione di oggi
  ring % · 4 MetricCard (EXP oggi, streak max, completate 7gg, tasso settimanale)
  2 WeeklyBarChart (completate, EXP) · ConsistencyRow per habit dovuta
```
I grafici leggono lo storico `Completion` (Lun→Dom anche in inglese; oggi evidenziato, giorni passati sfumati, giorni futuri senza valore).

Definizioni delle metriche (`lib/domain/mission_stats.dart`):
- **Ring**: habit dovute oggi completate / dovute oggi; 100% se nulla è dovuto (la riga diventa "Tutto fatto per oggi" e la sezione costanza è nascosta).
- **EXP oggi**: somma degli EXP dei completamenti di oggi, habit archiviate comprese.
- **Streak più lunga**: record di sempre, `max(bestStreak)` su tutte le habit, archiviate comprese (0 se non ce ne sono).
- **Completate 7 giorni**: finestra mobile, oggi e i 6 giorni precedenti, habit archiviate comprese.
- **Tasso settimanale**: `sum(min(fatte, quota)) / sum(quota)` sulle habit attive nella settimana corrente; la quota è quella dell'intera settimana (`effectiveQuota`, frequenza attuale). Escluse le habit create dopo oggi; 0% senza habit attive.
- **Grafici**: completamenti ed EXP per giorno di calendario (i giorni di 23 o 25 ore valgono come gli altri), archiviate comprese; il totale è quello della settimana.
- **Costanza per habit**: `min(fatte, quota) / quota` per ogni habit dovuta oggi, nello stesso ordine della Home; barra accent piena se completata oggi, α.5 altrimenti.

### F7 · Promemoria locali
Due notifiche al giorno alle **08:00** e **20:00** (ora locale, non configurabili), **spente di default**.

- **Quando arrivano**: per ogni giorno e orario futuro, solo se almeno una habit attiva è dovuta quel giorno (`isDueOn`) e non ancora completata (`isDoneOn`). Senza Hero o senza habit: nessuna.
- **Pianificazione**: finestra mobile di 28 giorni di notifiche singole (al massimo 56, sotto il limite iOS di 64), senza ripetizione giornaliera; si riallinea all'avvio, al rientro in app, al cambio di giorno e a ogni modifica di habit, completamenti o lingua. Ciò che non è più voluto viene annullato; a promemoria attivi e permessi una notifica con orario passato non si annulla mai (l’allarme inesatto può non essere ancora scattato; l’orario si ricava dall’id), mentre da spenti o negati si annulla tutto. Al rientro in app si riprova ciò che era fallito. Senza aprire l'app per 28 giorni i promemoria finiscono.
- **Cambio di fuso**: 08:00 e 20:00 restano l’ora locale del dispositivo anche ad app chiusa. Il codice nativo dipende dagli interni di `flutter_local_notifications`, fissata alla 23.2.0 (un test fallisce se cambia).
  - *iOS*: dopo ogni programmazione il trigger in attesa viene riscritto senza fuso né calendario nei componenti (anche `Calendar.current` porta con sé un fuso e lo bloccherebbe): `ios/Runner/ReminderClock.swift`.
  - *Android*: il plugin salva ora di parete e nome del fuso del dispositivo; `ReminderZoneReceiver` (cambio di fuso, riavvio, aggiornamento dell’app) sostituisce il fuso e riarma gli allarmi. Un promemoria già scaduto non viene spostato; se l’ora di parete nel nuovo fuso è già passata viene annullato (su iOS semplicemente non scatta).
  - *Programmati dalla build precedente (UTC)*: su Android vengono convertiti all’aggiornamento, nel fuso di quel momento; su iOS restano legati al fuso vecchio finché l’app non viene aperta.
- **Android**: allarmi inesatti (nessun permesso per allarmi esatti): la consegna può tardare rispetto all’orario; sull’emulatore API 37 la finestra assegnata era di un’ora.
- **Permesso**: si salva il desiderio dell'utente (tabella locale `reminder_settings`, esclusa dal futuro sync); il permesso del sistema (su Android anche il canale bloccato dall’utente, che conta come negato) si legge all'avvio e a ogni rientro, e non si chiede mai all'avvio.
- **Impostazioni**: switch «Notifiche promemoria». Attivarlo salva il desiderio e chiede il permesso; se è negato lo switch appare spento, con una nota, il pulsante «Apri le impostazioni del telefono» e «Disattiva i promemoria» per ritirare il desiderio. Concedendolo lì, al rientro i promemoria partono.
- **Invito**: alla chiusura dell'onboarding, una volta sola: «Vuoi un promemoria mattina e sera?» · «Attiva» (come lo switch) / «Non ora» (nessun dialogo di sistema).
- **Tap sulla notifica**: porta alla Home chiudendo sheet e dialoghi; un form habit o reward aperto resta, senza Hero si resta sulla registrazione.

| Momento | Titolo | Testo |
|---|---|---|
| Mattina | La missione di oggi ti aspetta | Apri LevelUp e scegli da quale habit partire. |
| Sera | Missione di oggi ancora aperta | C’è ancora tempo: completa le habit rimaste e guadagna EXP. |

Codice: `lib/domain/reminder_plan.dart` (regola pura), `lib/notifications/` (gateway verso i plugin, unico a importarli, e scheduler), il canale nativo `levelup/reminder_clock` (`MainActivity.kt`, `ReminderZone*.kt`, `ReminderClock.swift`; test JUnit in `android/app/src/test/` e XCTest in `ios/RunnerTests/`), `lib/state/reminder_providers.dart`, `lib/app/reminder_syncer.dart`.

---

## 7. Motion

Token in `#motion` → `Motion`:
- `spring` `cubic(.34,1.56,.5,1)` 180–200ms: feedback pressione (scale .965 grandi / .88 piccoli)
- `out` `cubic(.2,.8,.2,1)` 300–500ms: sheet, barre, ring
- `pop` `cubic(.2,.9,.3,1.2–1.3)` 450–600ms: overlay, level up
- `apple` `cubic(.32,.72,0,1)` 500–550ms: ingresso schermate, stagger liste (+50ms per elemento)

Animazioni nominate: `popIn`, `pop2`, `rise`, `floatUp`, `itemIn`, `blockUp`, `ringGlow`, `floaty`, `wiggle`, `confetti` (22 pezzi, 0.75–1.25s). Rispetta `MediaQuery.disableAnimations` (sostituisci con fade 150ms). Aptica: light su EXP, heavy su level up, success su reward.

---

## 8. Checklist di implementazione

1. Token e tema (`colors`, `text`, `tokens`), font, icone SVG
2. Modelli e `game_rules` con unit test (EXP, multi level up, riscatto, medaglie)
3. Atomi → molecole → organismi (verifica ogni widget con gli stati della card nel DS)
4. Router e viste nell'ordine: Home → Dettaglio/Form habit → Overlay → Reward Shop/Form → Profilo/Impostazioni → Missione → Registrazione/Onboarding
5. Persistenza locale, poi sync cloud e notifiche

## 9. Punti aperti (da confermare con design)
- ~~Regola di azzeramento streak e calendario delle frequenze settimanali (`isDueOn`)~~ — risolto e implementato in PLU-11 (vedi §4)
- Modifica reward (prevista nel modello, nessun accesso UI nel prototipo)
- Login reale (Apple/Google/email) e contenuto di "Sync cloud"
- Orari notifiche configurabili: oggi fissi, 08:00 e 20:00 (PLU-23, vedi F7)
