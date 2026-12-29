# Gallicus · Scommetto che esci da solo

## Prova giocabile delle fasi 1–4

Da Windows aprire [GIOCA_CERCHIO.cmd](../GIOCA_CERCHIO.cmd) oppure eseguire il [progetto isolato](../prototipi/cerchio/project.godot) con Godot 4.7.2. Il campo aspetta il primo movimento o gesto. Vince chi porta le zampe dell'altro oltre il gesso due volte. In caso di uscita simultanea si ripete lo scambio. Nessun dato di campagna viene letto o scritto.

WASD o frecce per il movimento, J o spazio per spingere, K o Maiusc per scartare nella direzione premuta. Senza direzione lo scarto è laterale. Esc per pausa e ripresa, M per l'audio. Con controller usare levetta sinistra, A per spingere, B per scartare e Start per la pausa.

Premi **L** (X sul controller) per cantare. Il canto ti ferma per 0,39 secondi (0,27 con Canterino). Se arrivi in fondo, provochi un attacco più deciso. Una carica già diretta non cambia mira. A borsa vuota il canto è libero. Altrimenti la prima volta nello scambio esponi una moneta. La promessa vale dal termine del canto fino alla fine del punto. Prima dell'incontro usa **Q** (LB) per scegliere la condizione per tutti gli scambi. Una promessa rotta ti costa solo la puntata. In caso di uscita simultanea la puntata ancora aperta viene restituita.

| Promessa | Cosa fare per incassare | Incasso inclusa la puntata |
| --- | --- | --- |
| Senza spinta | Vinci senza spingere, nemmeno a vuoto | 2 monete |
| Massimo uno scarto | Vinci usando al massimo uno scarto | 3 monete |
| Colpisci con una spinta | Vinci dopo aver colpito un rivale scoperto con una spinta | 3 monete |

Ogni incontro vinto assegna almeno una moneta extra. Invio (A) passa al rivale successivo dopo una vittoria o dà la rivincita dopo una sconfitta. Nella Piazza del Mulino affronti Bruno, Cincia e il campione Il Moro. Al segnale **!** la traiettoria è fissata. Il cerchio turchese sotto il rivale indica che puoi spingerlo. Se attacchi mentre è in guardia, rimbalzi. Prima del primo movimento di ogni incontro, F (RB) spende una moneta per una rincorsa più lunga e incisiva, con un recupero più lento. Il pubblico reagisce a canti, urti e punti.

- **Bruno** si lancia oltre il bersaglio. Portalo vicino al gesso e scarta di lato. Il suo peso riduce l'effetto delle spinte.
- **Cincia** frena prima di superarti. Scarta e spingila appena manca il colpo, prima che si ritiri. Se canti, arretra più lontano. Per mantenere la promessa, scarta in diagonale verso il centro così che lei dia le spalle al bordo.
- **Il Moro** finge la partenza. Se manca il primo affondo, si gira verso la tua nuova posizione. Conserva spazio per il secondo scarto, trasversale alla nuova traiettoria indicata da **!!**. Dopo la seconda carica mancata resta scoperto.

Batti Il Moro per la coccarda. Vinci il punto decisivo della finale mantenendo una promessa per ottenere il ricamo. Invio dopo Il Moro porta al Porto con la borsa della giornata. Con la coccarda del Mulino puoi anche iniziare direttamente al Porto a borsa vuota con **4** (croce giù).

### Piazza del Porto

Randa piega la carica lungo il tratto dorato. Cincia torna per la rivincita, si sposta di lato mentre prende la mira e resta vulnerabile quando manca il bersaglio. Faro chiude il torneo con una doppia carica che curva al secondo affondo. Vinci per la coccarda del Porto, ricamata con la stessa regola del Mulino. Invio dopo la vittoria finale avvia una nuova giornata da Bruno.

### Stili e rivalità

Prima del duello premi **E** (Back sul controller) per scegliere lo stile. Classico conserva i tempi e la forza iniziali. La prima vittoria su Cincia sblocca Agile, con recupero dallo scarto di 0,11 secondi invece di 0,20 e impulso della spinta ridotto del 9%. La coccarda del Mulino aggiunge Possente, con impulso maggiore del 13% e camminata più lenta del 13%. La coccarda del Porto aggiunge Canterino, con canto breve e recupero dallo scarto di 0,28 secondi.

L'albo del prototipo conserva stile, miglior coccarda di ogni piazza, vittorie, sconfitte e ultimo risultato per rivale in `user://mulino.cfg`. Riconosce la coccarda della fase 3. Cincia ha un bilancio unico fra le piazze. Se hai perso l'ultimo incontro contro quel rivale, batterlo vale due monete invece di una. Se hai vinto, ti sfida con una battuta. L'allenamento non aggiorna i risultati. La borsa e lo scambio in corso restano in memoria.

R (Y) durante il duello lo ricomincia con il saldo e la rincorsa attuali, perdendo la puntata aperta. A risultato acquisito equivale a Invio. Con **1** ricominci da Bruno a zero. Con **2** o **3** passi all'allenamento separato con Cincia o Il Moro e una moneta di prova, senza premi di torneo. Sul controller usa sinistra, destra e su della croce direzionale rispettivamente. Queste scorciatoie azzerano il percorso di prova.

Per ripetere i controlli dalla radice usare `godot --headless --path prototipi/cerchio --script res://verifica.gd`. Il criterio umano resta la voglia di riprovare una mossa. Il ramo attuale della campagna e CP-03 restano separati.

Proposta di ripartenza dopo [CP03-P1-R1](playtest_feedback_log.md). Documento di discussione. La campagna attuale, il canone, i salvataggi e la roadmap restano invariati. Tempi e dimensioni sono ipotesi da provare.

## La scena che deve vendere il gioco

Un galletto col petto in fuori arretra fino al bordo di un cortile. Dietro di lui ci sono il gesso bianco della linea e la prima fila di spettatori. Davanti, un campione grande il doppio. Il piccolo canta. Il campione raspa, punta e parte. Un passo di lato all'ultimo istante. Il campione vola nella cesta delle cipolle. Per un attimo si sente rotolare una cipolla sola. Poi viene giù la piazza.

Il giocatore deve poter causare questa scena, sbagliarla, capire perché, rifarla dall'altro lato del campo. Il filmato di presentazione si registra giocando.

## La promessa

Sei un gallo di provincia. Vuoi togliere la corona al campione delle sette piazze. Puoi vincere di forza, rubare il tempo al rivale oppure farti inseguire fino al bordo e lasciarlo passare. Quando credi di averlo capito puoi cantargli in faccia e scommettere sul prossimo scambio.

Tre desideri reggono la partita. «Lo faccio cadere». «Stavolta ci metto la posta». «Voglio battere il campione davanti al suo pubblico». Se manca il primo, sospendere il lavoro sugli altri due.

## Un duello giocabile

Campo circolare visto di tre quarti dall'alto, camera fissa. Conta il punto fra le zampe, segnalato da un'ombra piccola. Il primo che oltrepassa il gesso perde lo scambio. Al meglio di tre scambi si assegna l'incontro. Nessuna barra della vita. Dopo il punto, rientro immediato al centro. Un'uscita simultanea ripete lo scambio senza assegnare il punto.

| Gesto | Input iniziale da provare | Vantaggio e limite |
| --- | --- | --- |
| Muoviti | WASD o levetta | Prendi il centro o costruisci un angolo di uscita. Il rivale resta di fronte automaticamente |
| Spingi | J o pulsante inferiore | Una spallata corta sposta molto un fianco, poco un petto pronto. A vuoto ti sbilancia e lascia una risposta |
| Scarta | K o pulsante destro con direzione | Un passo rapido. Se parti prima che il rivale pianti la zampa può ancora correggere la mira. Se parti tardi ti prende. Dopo il passo devi riprendere appoggio |
| Canta | L o pulsante superiore | Resti fermo e scoperto per un breve canto. Se lo completi, il rivale deve rispondere con la sua mossa caratteristica. Puoi anticiparne il tipo, non saltarne l'esecuzione |

Il rivale non legge i tasti. Prima orienta il corpo, poi pianta la zampa e blocca la direzione, infine si muove e recupera. Polvere, postura e suono distinguono le fasi. A parità di posizione e tempi, lo stesso urto produce lo stesso esito. Nessun tiro di dado dopo una buona giocata.

### Perché cantare è interessante

Il canto ti permette di provocare una mossa che sai sfruttare. Il prezzo è restare immobile proprio dove vorresti attirare il rivale. Puoi usarlo anche senza denaro. La scommessa economica si aggiunge solo dopo una prima vittoria.

Una volta per scambio, se hai una moneta nella borsa di giornata, al termine del canto la lanci sul bordo. La promessa iniziale è **«Ti faccio uscire senza spingerti.»** Vale da quell'istante alla fine dello scambio. Il pubblico reagisce al canto e accanto alla moneta compare la condizione della promessa. Il comando di spinta resta utilizzabile.

| Dopo il canto | Punto | Borsa |
| --- | --- | --- |
| L'altro esce e non hai più spinto | Tuo | Recuperi la moneta e ne vinci una |
| Devi spingere per salvare la partita | Lo decide l'uscita | Perdi la moneta al primo colpo, anche se poi vinci |
| Esci tu | Avversario | Perdi al massimo la moneta già esposta |
| Uscita simultanea senza spinta | Si ripete | Recuperi la moneta |

La moneta si risolve una volta sola. Se manca, il canto resta una provocazione tattica senza premio o penalità economica. Interrompere il canto prima del lancio non costa denaro. Il punteggio dell'incontro è separato dalla borsa. Sul 1–1 può convenire rompere la promessa pur di passare il turno. Questo è il dilemma da cercare nelle prove.

## I primi tre minuti

| Tempo indicativo | Cosa succede |
| --- | --- |
| 0–10 s | Nel cortile Rugo traccia il cerchio. «Buttalo fuori.» Il giocatore si muove già. I comandi si leggono sul terreno ai bordi |
| 10–40 s | Il primo rivale attacca in linea retta. Lo si può spingere di lato, schivare o lasciarsi buttare fuori. Il gesso si rompe nel punto dell'uscita. Il gallo che resta dentro alza un'ala |
| 40–90 s | Si decide il primo incontro. In caso di sconfitta il rivale torna al centro e offre subito rivincita. Alla vittoria Rugo lancia la prima moneta |
| 90–150 s | Secondo avversario. Dima dalla prima fila propone «Una moneta che lo fai uscire senza spingerlo?». Il simbolo del canto appare sulla moneta. Ignorarlo lascia giocare normalmente |
| 150–180 s | Osservare se la persona prova il canto, rinuncia alla scommessa pur di segnare o vuole ripetere una manovra. Se è ancora al primo incontro, registrarlo senza accelerare |

Nessun avanzamento a tempo. Nessuna lezione obbligatoria. Pausa, comandi e opzioni restano disponibili. Il primo incontro può essere perso e ripetuto senza azzerare la sessione.

## Cosa sostiene una serata e una campagna

**Una giornata.** Sei incontri consecutivi partendo dal Mulino, tre con accesso diretto al Porto. Ogni vittoria assegna una moneta, due in caso di riscatto, oltre alle eventuali scommesse. Fra gli incontri si può spendere una moneta per cambiare il proprio modo di giocare nel prossimo duello. Esempio da provare, una rincorsa più lunga che dà più spinta ma rende più difficile fermarsi al bordo. Nessun negozio finché il duello non funziona anche a borsa vuota.

**Una piazza.** Sconfiggerne il campione conquista la sua coccarda e apre la successiva, indipendentemente dai soldi. Una sconfitta permette di riprovare lo stesso incontro senza nuovo premio per quelli già vinti. La borsa riparte vuota a ogni giornata. Nessun debito permanente. Chi vuole rischiare può cercare la coccarda ricamata vincendo la finale con una promessa mantenuta sul punto decisivo. Nessuna seconda valuta.

**Sette piazze come limite di progetto.** La prova copre due piazze di tre incontri ciascuna. Il primo, Bruno, carica troppo a lungo. Cincia si arresta dopo un affondo breve e va spinta sul fianco. Il campione finge una partenza e cambia mira tra i due affondi. Ogni rivale ha un modo leggibile di essere battuto anche senza cantare. Espandere solo se emergono modi diversi di giocare. Per esempio, un avversario che curva rende importante il lato da cui scarti. Cambiare solo la velocità non basta.

**Il finale.** Il campione dell'ultima piazza porta la corona. Lo affronti con gli stessi comandi del primo minuto. Dopo la vittoria puoi vedere il tuo albo, affrontare di nuovo un rivale o chiudere la storia. Prima di produrre sette piazze chiedersi se tre incontri giustificano già la rivincita. Nessun obiettivo di durata ereditato.

## Identità, scrittura e suono

Una commedia sportiva di paese. Galli piccoli, orgogliosi e molto espressivi. Il campo occupa quasi tutto lo schermo. Colori caldi e polverosi, segno di gesso bianco, due sagome distinguibili anche senza colore. Un solo stile dipinto a forme grandi. I personaggi devono leggersi da piedi, coda e cresta prima ancora che dal volto. Niente pannelli dietro l'azione. Due coppie di tacche sul bordo indicano i punti. La borsa sta accanto a Dima. Su schermo piccolo contano prima i corpi, il confine e il gesto avversario.

La prima fila si ritrae quando un gallo punta verso di lei. Uno spettatore sposta la cesta dopo la prima caduta. Rugo chiama il punto. Dima ti ricorda una promessa. Nerio raccoglie nel Registro una vignetta del gesto decisivo con il nome del rivale. Alla rivincita parla di quello che è successo davvero. Se hai spinto all'ultimo, «La moneta se l'è tenuta Dima. Il punto te lo sei preso tu». Il Registro diventa un ricordo consultabile dopo la partita.

Una zampa che raspa prepara l'attacco. Il battito secco a terra indica la direzione bloccata. La folla trattiene il fiato durante il canto. L'urto e il rotolio della moneta devono poter essere distinti. Garantire equivalenti visivi, rimappatura dei comandi, movimento ridotto e una modalità di prova più lenta.

## Primo prototipo e decisione

1. **Solo il cerchio.** Due sagome originali, Bruno, movimento, spinta, scarto, due punti e rivincita. Niente premio, dialoghi o menu di progressione. Provare su tre persone senza spiegare la tattica. Registrare se capiscono il confine, riconoscono l'errore e tentano autonomamente un'altra soluzione.
2. **Il canto.** Aggiungere la provocazione e il secondo rivale. Osservare se il giocatore cerca di indurre un attacco. Se basta aspettare vicino al bordo, cambiare la distanza di arresto delle cariche normali. Se basta spingere di continuo, rivedere il recupero a vuoto.
3. **La moneta.** Provare lo stesso duello con e senza promessa. Verificare che il giocatore distingua il punto dal premio. Se la scommessa confonde e non cambia alcuna scelta, toglierla. Non compensare con altre spiegazioni.
4. **Una scena finita.** Solo dopo il duello, produrre un cortile, due galli animati e una prima fila reattiva. Confrontare con il prototipo per accertare che i segnali si leggano altrettanto bene.

Prima soglia proposta su tre prove brevi, da trattare come indicazione qualitativa. Almeno due persone cercano una rivincita senza suggerimento e sanno mostrare una mossa che vogliono cambiare. Se non succede, rimettere in discussione il duello prima di costruire la campagna.

## Confine con il progetto attuale

È un cambio di genere. Il protagonista gallo, la destrezza in tempo reale, la corona e il nuovo ruolo del Registro sostituirebbero parti del canone attuale, inclusa l'Assenza come finale. La proposta non autorizza quella sostituzione. Per una prova usare una scena isolata senza accesso ai profili reali. Conservare il percorso attuale, i suoi contratti e la build CP-03 come confronto. Riutilizzare strumenti di verifica, localizzazione e accessibilità dove utili. Se il prototipo convince, ridefinire esplicitamente le regole e il ruolo di RunManager prima dell'integrazione.
