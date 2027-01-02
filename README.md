# Gallicus 2.0

Il lavoro attuale è **Cerchio dei galli**, un arcade di galli giocattolo in un progetto Godot separato. La direzione è stata riattivata il 1 gennaio 2027. La campagna rituale originale, in standby dal 29 dicembre 2026, resta conservata e giocabile a parte.

## Gioca a Cerchio dei galli

Serve Godot 4.7.2 su Windows. Apri [GIOCA_CERCHIO.cmd](GIOCA_CERCHIO.cmd), oppure il [progetto isolato](prototipi/cerchio/project.godot) nell'editor.

| Azione | Tastiera | Pad |
| --- | --- | --- |
| Muoviti | WASD o frecce | Stick |
| Spinta | J o Spazio | A |
| Schivata | K o Maiusc | B |
| Canto, con posta 1 se hai monete | L | X |
| Promessa, prima dell'incontro | Q | LB |
| Rincorsa lunga, prima dell'incontro | F | RB |
| Stile, prima dell'incontro | E | Back |
| Ricomincia o rivincita | R | Y |
| Pausa | Esc | Start |
| Audio, movimento ridotto | M, N | LB, RB in pausa |

La promessa richiede almeno una moneta. Le preferenze e i progressi stanno in `user://mulino.cfg`, separati dai salvataggi della campagna. [Regole e proposta](docs/PROPOSTA_GALLICUS_ARENA.md).

## Sorgente, Playtest e prove

Questo ramo contiene il sorgente. Un pacchetto Playtest può essere più vecchio: verifica la sua revisione prima di attribuirgli queste modifiche.

```powershell
& $godot --headless --path prototipi/cerchio --script res://verifica.gd
& $godot --headless --path prototipi/cerchio --script res://test_roster.gd
```

Imposta `$godot` sul motore console e usa un profilo isolato. Gli esiti attesi sono `CERCHIO failures=0` e `fails: 0`.

Le prove automatiche coprono la fase iniziale, le puntate e la scheda del risultato, che non copre i galli nei formati provati. Restano da valutare la comprensione della promessa, la lettura dell'attacco senza audio, il pad fisico, il Porto, l'ascolto e le prestazioni.

## Campagna conservata

Si avvia da [PLAYTEST_GALLICUS.cmd](PLAYTEST_GALLICUS.cmd), con un profilo dedicato. Il retest umano non l'ha approvata e CP-03 resta bloccato: [piano e ultimo stato](docs/development_plan.md), [registro prove](docs/playtest_feedback_log.md).

## Sviluppo

[Regole di lavoro](AGENTS.md) · [Guida alla documentazione](docs/README.md) · [Test della campagna](docs/testing.md)

I sorgenti delle due direzioni sono recuperabili da Git. Nessuna delle due è una release approvata.
