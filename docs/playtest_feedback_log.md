# Registro dei playtest di Gallicus

## Stato delle prove umane

| Prova | Stato registrato | Evidenza da raccogliere |
| --- | --- | --- |
| CP-03 | Retest CP03-P1-R1 su `62c0c90` dopo CP03-P1 su `8633875`. Comprensione, aspetto e motivazione aperti. Go bloccato | Tre prove da 2–3 minuti, copertura e audit IT/EN/ES secondo la [guida](playtest_guide.md#cp-03--tre-prove-brevi). |
| Prima campagna cronometrata | `NOT_RUN` | Almeno una prima campagna umana da profilo pulito fino all'Assenza per `CS-04`, dopo il go CP-03. |
| Release Lock | `NOT_RUN` | Almeno tre campagne umane complete sulle build candidate. |

Queste righe indicano lo stato del registro corrente. Per i problemi emersi su una build precedente, riprodurre sulla build candidata e collegare le due evidenze. Consultare [Testing](testing.md) per lo stato del checkpoint Linux e delle verifiche tecniche.

## Primo giro CP-03

Una riga per prova, con lo stesso ID usato nella tabella delle sessioni. Indicare «non raggiunto» per le decisioni ancora da osservare.

| ID | Tempo alla firma | Primo dubbio o aiuto | Stato a 2 min | Stato a 3 min o all'uscita | Che cosa rischiava secondo la persona | Altro giro e motivo |
| --- | --- | --- | --- | --- | --- | --- |
| CP03-P1 | Non raggiunta | Azione da compiere poco chiara. Aiuti non documentati | Uscita prima di 2 min | Prima offerta, nessun patto attivo | Non rilevato | Non rilevato |
| CP03-P1-R1 | Firma raggiunta, tempo ignoto | Confusione riferita dopo la prova, primo punto di dubbio ignoto | Uscita prima di 2 min | Percorso concluso alla terza arena | Non rilevato | Nessun altro percorso registrato. La persona non vede un motivo per giocare |

## Sessioni

Una riga per prova breve o segmento di campagna. Usare lo stesso ID campagna per le riprese. Collegare note, evidenze e issue tramite ID. Indicare se la sessione è conclusa, sospesa, abbandonata o bloccata. Per i segmenti interrotti indicare l'ultimo punto raggiunto e la completezza del log.

| Data e ID | Tipo e ID campagna | Candidato, diff, manifest/hash | Profilo e ripresa | Lingua, risoluzione, input, movimento, audio | Inizio e fine | Attivo, fascicolo, pause | Esito e ultimo punto | Route, aiuti ed evidenze |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 17/12/2026 CP03-P1-R1 | Retest della stessa persona, percorso 1797529898 | `62c0c90` pulito, SHA-256 EXE `EA2290AA16BD050D387B830C0B46C9877475D016E19E1AB4B08CC8A931C32A99` | Prova-1 nuovo, isolato dal precedente | IT, 1280×720. Input, movimento e ascolto non rilevati | 18:50:56,26 – 18:52:32,57 | 50,612 s attivi, 96,31 s di processo. Pause e fascicolo ignoti | Condanna, uscita 0 | Due rilanci, zero incassi. Nessun suggerimento di gioco in chat. Log locali sotto Profili/Prova-1 |
| 17/12/2026 CP03-P1 | Prova breve, interrotta | `8633875` pulito, SHA-256 EXE `1C35814AD1C6D489455D90E22297D92F37C17D35B1123457FB39C7C9396A227C` | Prova-1, nuovo | IT, 1280×720, movimento standard da profilo. Input e audio ignoti | 12:36:01,50 – 12:36:44,98 | 43,48 s di processo. Tempi di gioco e pause non accertati | Uscita 0, `BET_OFFER` arena 1, zero arene superate | `sessioni.txt`, `profile.save` e `run.save` locali. Nessun log di giro completo. Apertura del libro e motivo di uscita ignoti |

Per la sintesi di campagna riportare per persona la somma dei tempi delle sessioni, il tempo attivo dal log, i minuti di fascicolo e le pause, oltre a percorsi, Ere, scene viste, tratto più lungo di solo rito e tempo dopo il congedo. Abbinare al momento osservato i riscontri su rischio, memoria, voglia di continuare, affaticamento e fine. Calcolare la mediana delle campagne concluse indicando il numero di campagne e mantenere visibili quelle interrotte.

### Retest dopo la terza passata

Il riepilogo locale `run_summary_1797529898.json` riporta Sigillo di cera, Libro di sangue e ancora Libro di sangue. Due rilanci, zero incassi. In `godot.log` i primi due patti falliscono e il terzo riesce. Il percorso finisce in Condanna con 0 Gloria, bando da 10 mancato e saldo di −5 Denari. La durata attiva viene da `session_log.jsonl`, dato che il riepilogo indica zero secondi. Nessun log stabilisce che cosa la persona avesse capito o perché abbia rilanciato.

## Audit lingua e risoluzione

Una riga per combinazione osservata. Registrare superfici e stati effettivi, incluse le differenze di interpretazione della stessa scelta. Segnare le celle ancora da verificare nella sintesi CP-03.

| Candidato | Lingua | Risoluzione | Superficie e stato | Leggibilità, fallback, focus e comprensione | Esito ed evidenza |
| --- | --- | --- | --- | --- | --- |
| `8633875` | IT | 1280×720 | Intro, dialogo e scelta | Discontinuità e azione poco chiara. Focus e fallback non verificati | CP03-P1 parziale. Matrice da ripetere |
| `62c0c90` | IT | 1280×720 | Primo percorso fino alla Condanna | Giudizio negativo complessivo su comprensione e aspetto. Nessuna singola schermata indicata | CP03-P1-R1. Matrice incompleta |

## Osservazioni e interventi

Ogni osservazione riporta il gesto o lo stato, ciò che la persona si aspettava e ciò che è accaduto. Tenere riconoscibili le parole del partecipante, l'aiuto del moderatore e l'interpretazione successiva. Assegnare owner, severità e decisione secondo la [guida](playtest_guide.md#classificare-e-decidere).

| ID e sessione | Area, momento e configurazione | Osservazione, atteso, osservato e intervento | Severità | Decisione e motivazione | Owner e stage | Stato, candidato ed evidenza del retest |
| --- | --- | --- | --- | --- | --- | --- |
| P1-01 · CP03-P1-R1 | Comprensione e aspetto complessivo | «Quello che noto io è che è un gioco confuso, non si capisce e brutto da vedere» | Important | Riesaminare insieme ciò che si vede, cosa si può fare e quale effetto produce. Completare il percorso non dimostra comprensione | Design e arte · CP-03 | Retest negativo su `62c0c90` |
| P1-02 · CP03-P1-R1 | Motivazione | «Allo stato attuale il gioco non ha motivo di essere giocato» | Important | Verificare se la persona riconosce un obiettivo che le interessa e sa dire cosa proverebbe diversamente | Design · CP-03 | Aperto su `62c0c90` |
| P1-01 · CP03-P1 | Ingresso e prima scelta IT 720p | «Premium landing page nella intro», «i dialoghi staccano troppo il gameplay», «fried iper saturato» e «non si capisce nulla di quello che bisogna fare». Obiettivo della prova era arrivare alla firma senza guida. Nessun intervento documentato | Important | [Riprogettare il flusso e rivedere la sceneggiatura](Neon/README.md). Verificare se il giocatore riconosce azione e differenza fra le offerte | Neon, revisione Codex · CP-03 | Aperto su `8633875`, retest da eseguire |

Per marcare `Fixed` registrare il candidato del retest e le verifiche pertinenti da [Testing](testing.md), con riscontro umano quando il problema riguarda comprensione o percezione. Per `Defer` indicare lo stage responsabile. Le issue `Critical` e `Important` irrisolte bloccano CP-03 e Release Lock.

## Esiti di gate

Registrare il go/no-go di CP-03 con le tre prove umane, la matrice lingue e la prova tecnica `full` del candidato. Lasciare aperto quando manca evidenza. Collegare al risultato nella [roadmap](development_plan.md) e riportare per ogni condizione mancante il responsabile e il retest previsto.

| Data e candidato | Gate | Copertura umana | Verifica tecnica e export | Problemi aperti | Decisione, motivazione e owner |
| --- | --- | --- | --- | --- | --- |
| 17/12/2026 · `8633875` | CP-03 | Una prova interrotta | Linux full passato, EXE identificato sopra | P1-01, tre prove e matrice sul nuovo candidato | Aperto. Neon implementa, Codex verifica, decisione umana dopo retest |
| 17/12/2026 · `62c0c90` | CP-03 | Retest della stessa persona, un percorso completo sotto i due minuti | [Revisione locale](Neon/08_REVISIONE_PASSATA_3.md). Linux full da documentare | P1-01 e P1-02, copertura incompleta | Go bloccato. Riesaminare il primo giro prima di estendere la campagna |
