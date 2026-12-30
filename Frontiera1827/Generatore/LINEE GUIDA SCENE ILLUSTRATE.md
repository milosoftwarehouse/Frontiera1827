# Frontiera 1827 · Linee guida per le scene interattive

Questa guida si applica alla creazione e alla revisione di ogni luogo giocabile di Frontiera 1827. La scena dell’accampamento è il modello canonico e vincolante per struttura visiva, interfacce, comandi e modalità d’uso di tutte le scene illustrate. Il luogo, i suoi abitanti e le sue attività cambiano il contenuto e gli artwork; non cambiano l’identità dell’interfaccia.

**Regola fondamentale** — Il giocatore deve poter dedurre dal dipinto che cosa è presente e che cosa può fare. Dopo ogni azione, dipinto, comandi, pannelli, inventario e mondo salvato devono raccontare lo stesso fatto.

## 1. Come eseguire una richiesta

Quando ricevi «Realizza [luogo] seguendo le linee guida delle scene», realizza il percorso dall’accesso al ritorno e il dipinto dedicato. Usa il pannello **Comandi della sosta** del campo. Lascia il dipinto libero da hotspot, marcatori e aree di tocco invisibili. Il solo comando iniziale è **Riprendi il viaggio**. Aggiungi altri comandi uno alla volta su richiesta esplicita dell’utente.

1. **Osserva il progetto.** Parti dai riferimenti in fondo alla guida. Apri gli artwork reali, segui un’interazione analoga fino al salvataggio e verifica come viene ripristinata. Prima di scrivere viste, individua e riusa i componenti canonici `IllustratedSceneLayout`, `IllustratedSceneHeader` e `IllustratedCharacterBar` usati dal campo. Cerca eventuali risorse e regole già dedicate al luogo richiesto.
2. **Progetta il luogo.** Compila la scheda del § 2 come strumento di lavoro. Definisci ingresso, punto di vista, attività distintiva, risorse, pericoli pertinenti, collegamenti e uscita. Evita di introdurre meccaniche estranee alla richiesta.
3. **Progetta gli stati e il percorso d’esplorazione.** Elenca stati e attività possibili come proposte di lavoro, con combinazioni raggiungibili e fonte di ciascun dato. Nella scena iniziale non implementare interazioni oltre al comando di ritorno e ai controlli condivisi. Implementa azioni, comandi e minigiochi aggiuntivi soltanto quando l’utente li richiede, uno alla volta. Distingui ciò che cambia nel mondo da ciò che aggiorna solo l’interfaccia.
4. **Crea gli artwork.** Fissa il dipinto principale, ricava le varianti da quello stesso originale e confrontale. Verifica che il pannello lasci riconoscibili gli elementi importanti.
5. **Collega la scena.** Riusa i componenti del campo nell’ordine definito al § 6. Collega **Riprendi il viaggio** alla scena Idle. Conserva gli altri percorsi e i dati esistenti.
6. **Gioca il percorso.** Esegui le prove del § 12. Distingui sempre le prove effettivamente svolte da quelle rimaste aperte.

## 2. Scheda di progetto riutilizzabile

Copia e compila questo schema per ogni nuova scena. Serve a trovare buchi nelle interazioni prima di produrre le immagini. Non occorre consegnare un altro documento se non richiesto.

```text
Nome visibile e ID stabile del luogo
Funzione narrativa e attività caratteristica
Regione, stagione, ora, condizioni all’ingresso
Provenienza, requisiti di accesso, destinazioni e via di ritorno
Punto di vista, primo piano, piano d’azione, sfondo
Oggetti fissi, raccoglibili, contenitori, personaggi e animali
Stato iniziale alla prima visita e stato alle visite successive
Comandi e azioni per ciascuno stato
Minigiochi, requisiti, costi, esiti e ritorno
Cambiamenti visibili, varianti e risorse grafiche
Tempo, meteo, suoni, effetti sul personaggio e sul mondo
Dati persistenti, interruzioni e ripresa
Casi limite e prove di accettazione
```

Per ogni comando registra almeno una riga di questo tipo, ripetendola se le azioni hanno conseguenze diverse.

| ID e bersaglio | Voce nel pannello | Visibile quando | Azione e requisito | Effetto riuscito | Se impedita | Aggiornamento visivo |
| --- | --- | --- | --- | --- | --- | --- |
| camp_rifle · Fucile | Fucile | L’arma è al suo posto | Prendi · mani disponibili secondo le regole dell’arma | Lo stesso oggetto passa in mano | Spiega come liberare le mani | Rimuovi l’arma dal dipinto e l’azione Prendi |

## 3. Identità e coerenza del luogo

Prima di aggiungere un’interazione, verifica che il giocatore possa rispondere a tre domande. Dove mi trovo? Che cosa posso fare proprio qui? Dove posso andare dopo?

- **Storia e geografia.** Rispetta l’ambientazione del 1827, la regione, la stagione e la cultura materiale del luogo. Controlla architetture, attrezzi, abiti, mezzi di trasporto, fauna, vegetazione e fonti di luce. Per dettagli storici incerti consulta fonti attendibili.
- **Funzione.** Ogni attività deve avere un motivo concreto e un bersaglio riconoscibile. Una porta deve condurre a una destinazione o spiegare perché è chiusa. Un recipiente deve avere regole di contenuto. Un animale deve essere quello presente nel mondo della partita.
- **Continuità.** Conserva posizione reciproca di edifici, sentieri, rive e oggetti fra vedute collegate. Entrando in un interno, fai corrispondere accesso, luce e uscita all’esterno. Le azioni già compiute restano valide al ritorno.
- **Densità.** Lascia spazio al paesaggio. Raggruppa nel pannello le azioni richieste che condividono un’attività. Collega ogni esito ai sistemi reali del gioco o a un riscontro narrativo e visivo concreto.

Esempi di progettazione, da adattare alle meccaniche disponibili.

| Luogo | Punti naturali di interazione | Cambiamenti da rappresentare |
| --- | --- | --- |
| Radura attrezzata | Focolare, tenda, attrezzi, sentiero | Fuoco spento, attrezzo rimosso, partenza |
| Riva di un fiume | Acqua accessibile, pontile, barca ormeggiata | Barca partita, cima sciolta, livello dell’acqua se simulato |
| Emporio | Bancone, scaffale, bottegaio, porta | Merce esposta esaurita, bottega chiusa, assenza del venditore |
| Capanna | Soglia, stufa, tavolo, cassapanca | Porta aperta, stufa accesa, oggetto preso |

## 4. Direzione artistica e produzione degli artwork

**Ogni luogo ha un dipinto originale dedicato.** Usa come riferimenti visivi gli artwork effettivi di Frontiera, in particolare `ForestCampScene`, le sue varianti, `TentInteriorScene` e un’immagine affine al luogo. Mantieni realismo pittorico a olio, pennellata riconoscibile, materiali credibili, luce naturale o di fiamma e profondità atmosferica. La palette segue il luogo e l’ora.

### Composizione del dipinto principale

- Definisci formato, altezza della camera, orizzonte, prospettiva e direzione della luce. Conserva una copia di riferimento del dipinto approvato nel progetto.
- Separa primo piano, piano delle azioni e sfondo. Fai emergere ciò che si può manipolare tramite silhouette, luce e contrasto. Dimensiona un oggetto raccoglibile perché sia riconoscibile anche su telefono.
- Riserva spazio al pannello, al nome della zona, al ritratto e all’orologio. Verifica la leggibilità del paesaggio in entrambi gli orientamenti.
- Mantieni il dipinto privo di interfaccia incorporata. Testi di gioco, indicatori, anelli di selezione e pulsanti appartengono a SwiftUI.
- Quando compare il protagonista, usa come riferimento diretto il ritratto effettivo della partita, incluse le personalizzazioni. Conserva identità, età apparente, lineamenti, carnagione, capelli, occhi, abiti e attrezzatura pertinente. Prepara e verifica le varianti per i ritratti supportati. Un volto generico non è un sostituto accettabile.
- Per gli altri personaggi e animali mantieni riconoscibili corporatura, mantello, segni distintivi e dotazioni fra scena, interni, minigiochi e ritorno.

### Come produrre una variante

1. Parti dall’originale della stessa inquadratura. Indica con precisione il solo elemento da cambiare, compresi ombra, riflesso, fumo o bagliore che dipendono da esso.
2. Ricostruisci la superficie prima nascosta. Conserva dimensioni in pixel, taglio, prospettiva, pennellata, luce indipendente dall’oggetto e posizione degli altri elementi. Evita rigenerazioni successive che spostano gradualmente lo sfondo.
3. Sovrapponi le immagini o alternale rapidamente. Controlla contorni, punti di riferimento e zone estranee alla modifica. Se il paesaggio salta, correggi la variante.
4. Inserisci le risorse in `Resources/Assets.xcassets/SessionArt`, nel gruppo pertinente. Scegli nomi stabili e leggibili, per esempio `RiverLandingScene` e `RiverLandingSceneNoBoat`. Verifica nomi e appartenenza al target.
5. Se ci sono molti elementi indipendenti, valuta uno sfondo pulito e livelli pittorici trasparenti perfettamente registrati, incluse ombre e occlusioni. Per trasformazioni diffuse della luce o della struttura preferisci una variante completa. Prova insieme i livelli, anche nelle combinazioni estreme.

**Traccia per richiedere una variante** — «Usa come sorgente il dipinto [asset]. Mantieni identici formato, camera, paesaggio, soggetti e illuminazione circostante. Modifica soltanto [elemento e posizione]. Ricostruisci [superficie]. Aggiorna [ombre o luce dipendenti]. Conserva [altri stati già attivi]. Nessun testo o comando grafico.»

## 5. Stati visivi e combinazioni

Fai dipendere l’aspetto dai dati correnti del mondo. Per ogni elemento distingui identità, posizione, disponibilità e aspetto. Calcola la variante da questi dati con una funzione deterministica. Evita di salvare il nome del PNG come stato della partita.

### Esempio reale · Accampamento

In `GameSessionView.campsiteArtworkName` tre condizioni indipendenti producono otto dipinti. Ogni riga deve poter essere ricostruita dopo il caricamento.

| Fucile presente | Accetta presente | Fuoco | Asset |
| --- | --- | --- | --- |
| Sì | Sì | Acceso | `ForestCampScene` |
| No | Sì | Acceso | `ForestCampSceneNoRifle` |
| Sì | No | Acceso | `ForestCampSceneNoAxe` |
| No | No | Acceso | `ForestCampSceneNoWeapons` |
| Sì | Sì | Spento | `ForestCampSceneFireOut` |
| No | Sì | Spento | `ForestCampSceneFireOutNoRifle` |
| Sì | No | Spento | `ForestCampSceneFireOutNoAxe` |
| No | No | Spento | `ForestCampSceneFireOutNoWeapons` |

**Prova di continuità** — Parti con entrambi gli attrezzi e il fuoco acceso. Prendi il fucile, lascia spegnere il fuoco, prendi l’accetta, poi rimetti solo il fucile al suo posto. Il risultato è `ForestCampSceneFireOutNoAxe`. Dopo salvataggio e rientro, il fuoco resta spento e l’accetta rimane dove l’hai lasciata.

Per le nuove scene controlla anche **il punto esatto**. L’accampamento usa attualmente `.onGround` per gli attrezzi. Dove esistono più depositi, la sola condizione «a terra» non distingue la posizione originale da un altro luogo. Se il giocatore lascia il fucile vicino al fiume, mostralo nel deposito del fiume. Fai ricomparire il fucile nel dipinto del campo solo quando torna al suo appoggio.

- Una zona ancora utile può mantenere il suo comando anche da vuota, con azioni appropriate come «Riponi». Un oggetto assente non deve offrire «Prendi».
- Per ogni nuova variabile visiva elenca le combinazioni raggiungibili. Escludi quelle impossibili spiegandone il vincolo. Considera anche cambiamenti simultanei, eventi temporizzati e ritorno da un minigioco.
- Se basta un conteggio nel pannello, evita varianti indistinguibili. Se scompare l’ultimo elemento visibile di una pila, aggiorna il dipinto.
- Durante il caricamento distingui «stato ancora sconosciuto» da «oggetto assente». Evita di mostrare per un istante una combinazione falsa o di consentire azioni prima che il mondo sia pronto.

## 6. Comandi della sosta e pannelli

### Ordine obbligatorio per tutte le scene illustrate

Usa la stessa disposizione dell’accampamento e della radura del bosco. In verticale, sotto l’intestazione, il dipinto è centrato e i controlli si dispongono nella fascia inferiore. In orizzontale il dipinto resta a sinistra e i controlli a destra. In entrambi i casi procedi dall’alto verso il basso in questo ordine.

1. **Comandi della sosta** — usa `IllustratedSceneCommandBoard` e un elenco di `IllustratedSceneCommand`. Un solo comando occupa tutta la riga. Con più comandi usa la griglia del campo.
2. **Scheda contestuale o descrizione**, visibile soltanto quando è aperta. Consenti lo scorrimento dei contenuti lunghi.
3. **Nome della zona** — usa `IllustratedSceneDock`. Il tocco mostra o nasconde la descrizione del luogo. Con una scheda attiva la fascia può mostrarne il titolo e consentirne la chiusura.
4. **Barra del personaggio** — `IllustratedSceneLayout` colloca `IllustratedCharacterBar` subito sotto il nome della zona. Mantienila visibile anche a scheda aperta.

Il pannello sostituisce tutti gli hotspot sul dipinto. Definisci per ogni comando un ID stabile, titolo italiano, simbolo, ordine, disponibilità e azione. Non usare coordinate dell’immagine per attivare i comandi. Le eventuali coordinate di deposito degli oggetti appartengono alla meccanica di posizionamento.

### Comportamento

- Il comando **Riprendi il viaggio** torna direttamente alla scena Idle con un solo tocco, senza conferma o scheda intermedia.
- Per i comandi di esplorazione richiesti in seguito, il primo tocco apre la scheda, il secondo la chiude. Quando cambia la selezione, aggiorna il contenuto e riparti dall’inizio.
- Usa il pannello osservazione del campo come modello: titolo riconoscibile, descrizione breve legata allo stato, oggetti e condizioni pertinenti, azioni esplicite, feedback dell’esito e chiusura sempre raggiungibile. Conserva gerarchia tipografica, palette, superfici, bordi, spaziatura e pulsanti del campo. Per liste lunghe usa sezioni e scorrimento. Conserva una via di uscita anche se il tutorial cambia fase.
- Distingui i comandi assenti, temporaneamente disabilitati e disponibili. Per un requisito raggiungibile spiega l’impedimento e il rimedio, per esempio «Ti serve una mano libera. Riponi prima un oggetto».
- Durante il posizionamento di un oggetto sospendi i tocchi sui comandi restanti. Offri annullamento senza spostare l’oggetto. Un pannello modale blocca i tocchi sottostanti. Un elemento ornamentale non intercetta i gesti.
- Etichetta i controlli per VoiceOver, comunica selezione e disponibilità anche senza colore, rispetta testo ingrandito e movimento ridotto. Fornisci un’alternativa accessibile ai gesti di precisione.

### Ciclo d’interazione delle scene illustrate

- La scheda della meta permette di osservare da vicino e offre **Entra nel luogo**. La visita apre la scena dedicata. Mantieni distinti eventuali passaggi narrativi di primo arrivo.
- **Layout canonico obbligatorio.** Ogni scena illustrata giocabile, presente o futura, deve usare `IllustratedSceneLayout`, `IllustratedSceneHeader` e `IllustratedCharacterBar`. Il componente condiviso è l’unica autorità per la geometria della finestra: riceve l’intera area disponibile, la riempie e calcola quadro, barra e comandi con le stesse formule del campo. Non aggiungere un `GeometryReader`, un frame, un rapporto d’aspetto o un contenitore esterno specifico per una scena. Non creare un layout locale, una barra alternativa o una copia stilistica. La scena varia soltanto per dipinto dedicato e dati reali del luogo.
- **Proporzioni vincolanti.** Il quadro principale mantiene rapporto 2:3. Il layout condiviso determina dimensioni, margini e posizione di quadro, controlli e barra in entrambi gli orientamenti.
- Usa `backdropArtwork` di `IllustratedSceneLayout` per il fondale sfocato. Non costruire sfondi o contenitori alternativi che cambino l’area utile o il rapporto della finestra.
- La barra condivisa deve avere esattamente il trattamento del campo: ritratto personalizzato e nome a sinistra, condizione e indicatori rapidi di idratazione/energia/fatica sotto il nome, divisore oro, orologio di gioco e località a destra, fondo scuro sfumato e filetto oro superiore. Deve restare integrata nella composizione, non apparire come una scheda flottante o un elemento aggiunto sotto al dipinto.
- Quando aggiungi una scena, confronta il riquadro effettivo del quadro e l’impronta complessiva con il campo sullo stesso dispositivo e orientamento. Una somiglianza di palette o componenti non sostituisce la verifica delle proporzioni.
- Il tocco sulla barra del ritratto apre lo stesso pannello di stato del campo, con stesso ritratto, identità, struttura, sezioni, barre circolari, pulsante **Scheda del personaggio** e modalità di chiusura; mostra i valori correnti della sessione. Aprendo la scheda completa e chiudendola, torna alla stessa scena illustrata da cui è stata aperta, non al campo o alla mappa. Mantieni il contesto della scena e i suoi dati aggiornati.
- Evita uscite duplicate e pulsanti separati sotto la barra. Mantieni **Riprendi il viaggio** nel pannello anche dopo la chiusura della scheda personaggio.
- Usa un dipinto originale dedicato a ogni luogo. Mantieni i componenti condivisi e adatta i contenuti alla località.
- Dopo ogni azione narrativa o esplorativa usa il pannello e il feedback del campo, con una risposta percepibile e coerente: dettaglio illustrato, oggetto effettivamente aggiunto, annotazione persistente, cambiamento nello stato del mondo, suono o messaggio legato all’azione. Se il risultato vive soltanto nella schermata corrente, dichiaralo e non presentarlo come inventario o progresso salvato. Non confermare un ritrovamento che il mondo non registra.
- I punti solo narrativi sono ammessi quando arricchiscono davvero il luogo. Devono rivelare un particolare specifico, cambiare l’inquadratura o lasciare un altro riscontro concreto; non usare un pulsante che mostra soltanto una seconda copia della stessa descrizione.
- Non aggiungere attività o punti d’esplorazione alla scena iniziale. Inserisci ulteriori azioni, comandi e minigiochi soltanto dopo le direttive esplicite dell’utente; per ciascuno, verifica che sia specifico del luogo e non ridondante.
- Aggiorna azioni e descrizioni dopo il risultato. Una ricerca già completata deve indicarlo; un’attività esaurita non deve sembrare ancora disponibile. Gli stati permanenti appartengono al modello e al salvataggio; selezione, scheda aperta e feedback temporaneo appartengono alla vista.
- **Accettazione del layout:** confronta la scena nuova con il campo sia in verticale sia in orizzontale. Verifica che intestazione, dipinto 2:3, barra del personaggio, pannello inferiore e margini occupino le stesse posizioni e dimensioni; che la barra usi il componente condiviso; che il ritratto apra le stesse barre circolari; che chiudendo la scheda personaggio ricompaia la scena illustrata corrente; che non ci siano pulsanti extra in basso. Se una di queste prove fallisce, la scena non è conforme.

## 7. Azioni e conseguenze

Per ogni azione definisci **chi agisce, su che cosa, con quali requisiti, che cosa cambia e come il giocatore lo scopre**.

1. Leggi lo stato aggiornato. Controlla solo i requisiti pertinenti, per esempio presenza, distanza, mani disponibili, strumento, condizioni del fuoco, capacità, quantità, abilità o accesso.
2. Usa la stessa regola per filtrare le opzioni e per convalidare l’esecuzione nel servizio. Ripeti il controllo alla conferma o al ritorno da un’attività se nel frattempo il mondo può cambiare.
3. Identifica gli oggetti per ID. Trasferisci la stessa istanza logica fra terra, mani, corpo e contenitori. Rispetta gli scomparti e le limitazioni dell’inventario. Esempio del campo, il baule della tenda esclude il cibo sia dall’elenco sia dal deposito.
4. Applica costi, durata, trasformazioni, ricompense e variazioni fisiologiche previsti una volta sola. Proteggi da doppi tocchi e richiami ripetuti. Per operazioni articolate valida tutte le parti prima di consumare risorse e prevedi recupero in caso di errore parziale.
5. Aggiorna dipinto, comandi, pannello, inventario, condizioni e obiettivo del tutorial a partire dall’esito reale. Se il bersaglio scompare, chiudi o riconverti il pannello. Conferma in italiano con un messaggio breve e concreto.
6. Salva tramite i servizi della sessione. In caso di errore comunica cosa è accaduto, evita conferme false e consenti un recupero che non ripeta l’effetto già registrato.

### Depositi e contenitori

- I depositi dinamici appartengono a un luogo preciso. Registra luogo, punto e oggetti contenuti. Riaprendo un altro luogo non mostrare i depositi del precedente.
- Se il giocatore lascia qualcosa a terra, rendilo ritrovabile tramite il sistema di ispezione. Gestisci depositi vicini, aree non valide, recupero dell’ultimo oggetto e chiusura del pannello vuoto.
- Distingui un deposito temporaneo vuoto da un contenitore fisso vuoto. Il primo può sparire, il secondo resta disponibile. Evita duplicazioni fra livello grafico, elenco e inventario.

## 8. Minigiochi e interni

Per **ogni minigioco** applica integralmente [LINEE_GUIDA_MINIGIOCHI.md](LINEE_GUIDA_MINIGIOCHI.md). La presente guida disciplina il collegamento con la scena. La guida dedicata disciplina artwork, identità del protagonista, percorso e prove dell’attività.

- Usa un’azione diretta per un gesto semplice come raccogliere un oggetto. Scegli un minigioco quando abilità, tempismo, osservazione o sequenza di gesti rendono significativa l’attività.
- Prima dell’apertura registra origine, bersaglio e risorse coinvolte. Specifica quando si pagano i costi, se il tempo avanza e che cosa accade in caso di annullamento, fallimento o sospensione.
- Presenta una sola attività alla volta. Al ritorno applica l’esito tramite il servizio del mondo, aggiorna la scena e riapri il contesto pertinente se ancora valido. Assegna a un solo componente la responsabilità di accreditare la ricompensa.
- Per un interno, come la tenda, definisci inquadratura, comandi, oggetti condivisi con l’esterno e uscita. Riusa la partita in corso. L’uscita deve riportare al luogo da cui si è entrati con tutte le modifiche valide.

## 9. Tempo, condizioni e atmosfera

- Collega orario, data, meteo e condizioni ai sistemi della sessione. Mantieni accessibili l’ora di gioco in ore, minuti e secondi, il ritratto, le condizioni rapide e il dettaglio del personaggio nelle scene principali. Evita orologi locali indipendenti.
- Specifica quali attività sospendono la simulazione e quali fanno trascorrere tempo. Per viaggio, riposo e azioni con durata esplicita evita il doppio conteggio con l’avanzamento continuo. Alla ripresa riallinea l’interfaccia al mondo.
- Se passa il tempo, ricontrolla le conseguenze pertinenti anche con pannelli aperti. Se il fuoco si spegne, aggiorna fiamme, luce, suono, combustibile e disponibilità della cottura.
- Usa suoni ambientali propri del luogo, coerenti con distanza e stato. Rispetta volume, musica, effetti e vibrazione configurati. Evita sovrapposizioni al rientro e interrompi i suoni locali quando si lascia la scena.
- Mantieni leggibili i controlli al sole, al buio e sulle varianti meteorologiche. Usa animazioni discrete per rendere comprensibile un cambiamento. Evita transizioni che mascherano disallineamenti dei dipinti.

## 10. Navigazione, persistenza e ripresa

Separa tre tipi di dati.

| Tipo | Esempi | Gestione |
| --- | --- | --- |
| Mondo persistente | ID, posizione e quantità degli oggetti, stato di strutture, animali e contenitori | Registri e servizi del mondo |
| Sessione da riprendere | Luogo corrente, eventuale origine, fase e progresso riprendibili, tutorial | Checkpoint della sessione |
| Interfaccia temporanea | Pannello aperto, evidenziazione, trascinamento, messaggio breve | Stato locale della vista, da ripulire quando non è più valido |

- Crea risorse iniziali solo alla prima inizializzazione prevista. Un oggetto raccolto, consumato o distrutto non ricompare per effetto di una nuova apertura della vista. Eventuali rigenerazioni devono avere una regola esplicita.
- Prima di aggiungere una destinazione verifica accesso, percorso inverso e ripresa all’avvio. Se il luogo è riprendibile, aggiorna il modello della posizione, il salvataggio e il ripristino. Conserva la compatibilità con i salvataggi precedenti tramite valori predefiniti o migrazione.
- Al caricamento ripristina prima i dati, poi ricava aspetto e azioni. Per un’attività interrotta riprendi una fase valida oppure torna in sicurezza al luogo di origine secondo la regola stabilita. Nessun premio doppio e nessuna schermata senza uscita.
- Alla partenza annulla attività temporanee, azzera selezioni obsolete e salva lo stato necessario. Verifica rientro normale, passaggio in background, chiusura e riavvio.

## 11. Riferimenti tecnici nel progetto

Percorsi relativi a `Frontiera1827/App`. Verifica il codice corrente prima di adottare un modello. Le indicazioni di questa guida descrivono anche comportamenti da garantire nelle nuove scene.

| Ambito | Dove guardare |
| --- | --- |
| Layout, pannello comandi, nome della zona e barra | `Features/Gameplay/Session/IllustratedSceneChrome.swift` |
| Radura, descrizione e comando di ritorno | `Features/Gameplay/Session/PlaceView.swift` e `GameSessionView.swift` |
| Scena principale, varianti, comandi, tutorial e presentazioni | `Features/Gameplay/Session/GameSessionView.swift` |
| Spostamenti, mappa e montaggio del campo | `Features/Gameplay/Session/IdleSceneView.swift` |
| Regole concrete dell’accampamento | `Features/Gameplay/Camp/CampWorldInteractionService.swift` |
| Punti dinamici e depositi | `Features/Gameplay/GroundDeposits/` e `World/Inspection/` |
| Oggetti, contenitori, distanza e mani | `World/Objects/`, `World/Containers/`, `World/Interactions/WorldInteractionEngine.swift` |
| Compatibilità degli scomparti | `Features/Characters/Inventory/InventoryStorageSlot.swift` |
| Tempo, meteo e simulazione | `World/Time/`, `World/Weather/`, `World/Simulation/` |
| Salvataggio e sessione | `Core/Persistence/GameSaveManager.swift` e `Core/State/GameState.swift` |
| Audio e feedback aptico | `Core/Audio/AudioManager.swift` e `Core/Haptics/HapticManager.swift` |
| Scene di luogo e osservazione ravvicinata | `Features/Gameplay/Session/PlaceView.swift` |
| Widow’s Lake: stanze, punti, stati e attività | `Features/Gameplay/WidowsLake/` |
| Direzione artistica | `Resources/Assets.xcassets/SessionArt/CampSceneArtworks/` |

Organizza la nuova scena nella cartella della relativa funzionalità. Mantieni distinte la vista SwiftUI, le definizioni dei punti, la scelta dell’artwork e le regole del mondo. Riusa componenti, palette, tipografia, pannelli e servizi comuni del campo: le scene devono sembrare parti dello stesso gioco. Se un componente del campo non è riutilizzabile, ricreane la struttura e il trattamento in modo coerente, senza introdurre un sistema grafico alternativo. Evita di riversare ogni nuova destinazione nella vista dell’accampamento. Non ricaricare immagini o ricostruire l’intera scena a ogni secondo dell’orologio.

## 12. Prove di accettazione

### Percorso giocabile

- [ ] Come al campo, il luogo offre una varietà di interazioni proporzionata alla sua funzione, con attività pratiche e minigiochi distinti quando sono pertinenti. Dopo la storia restano attività utili e ripetibili dove il luogo lo consente.
- [ ] La scheda della meta mostra l’osservazione da vicino e il comando Entra. La scena illustrata usa lo stesso impianto e la stessa identità visiva dell’accampamento; esterno, interno e ritorno al viaggio restano coerenti e corretti.
- [ ] Ogni comando presenta feedback coerente. I ritrovamenti e gli aggiornamenti dichiarati corrispondono ai dati effettivamente modificati; nessuna schermata promette persistenza inesistente.
- [ ] Si entra dal percorso previsto, si riconosce il luogo e si può tornare indietro.
- [ ] **Riprendi il viaggio** torna direttamente a Idle. Ogni comando di esplorazione apre la scheda corretta. Verifica chiusura, cambio di selezione e annullamento.
- [ ] Ogni azione è stata provata con requisiti soddisfatti e mancanti. Mani occupate, contenitore pieno, oggetto assente e doppio tocco sono gestiti dove pertinenti.
- [ ] Ogni minigioco è stato provato fino al ritorno, inclusi annullamento, insuccesso se previsto, successo e nuovo tentativo.
- [ ] Il tempo e gli effetti sul mondo sono coerenti. Audio, vibrazioni e attività temporanee cessano quando devono.

### Continuità visiva e dati

- [ ] Per ogni combinazione raggiungibile, una verifica della funzione di selezione restituisce l’asset o i livelli attesi. Tutte le risorse esistono nel catalogo.
- [ ] Le varianti sono state confrontate visivamente. Nessun salto di prospettiva, oggetto fantasma, ombra residua o cambiamento estraneo.
- [ ] Ogni apparizione del protagonista è coerente con il ritratto attivo. I soggetti ricorrenti sono riconoscibili.
- [ ] Raccogli, sposta, deposita altrove, recupera e rimetti al punto originale. Controlla identità, quantità, disponibilità e immagine dopo ciascun passaggio.
- [ ] Cambia due o più stati in ordine diverso. A parità di stato finale la scena coincide. Ripeti dopo un cambio di luogo e un riavvio.
- [ ] Controlla prima visita, ritorno, vecchio salvataggio, ripresa da background e interruzione durante un’attività.

### Interfaccia e consegna

- [ ] Su schermi piccoli e grandi, in verticale e in orizzontale, verifica l’ordine **Comandi della sosta → eventuale scheda → nome della zona → barra del personaggio**. Controlla che il dipinto sia privo di hotspot. Confronta con il campo ritaglio, aree sicure, margini, palette e tipografia. Prova testo ingrandito, scorrimento e VoiceOver.
- [ ] Compila il progetto in Xcode. Esegui le prove logiche disponibili e verifica visivamente il percorso su simulatore o dispositivo. Una compilazione riuscita da sola non verifica il gameplay.
- [ ] Nella consegna indica come raggiungere la scena, cosa si può fare, quali artwork e varianti sono stati aggiunti, i cambiamenti persistenti, le scelte effettuate e i limiti delle verifiche.

## Richiesta rapida

> Realizza la scena [nome del luogo] seguendo LINEE_GUIDA_SCENE.md. Si raggiunge da [origine]. L’attività principale è [azione]. Rispetta [eventuali vincoli narrativi o di gioco].

Se viene indicato solo il luogo, ricava il resto dal progetto e dalla funzione del luogo. Chiedi chiarimenti quando manca una decisione dell’autore che cambia sostanzialmente la storia o le regole della partita.
