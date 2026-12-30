# Frontiera 1827 · Il personaggio vivo nell’inventario

Documento di continuità aggiornato al 29 dicembre 2026. Destinato a chi riprende lo sviluppo in una nuova chat.

## In pausa · punto di ripresa

Lo sviluppo è sospeso per scelta dell’utente. Lo **Studio 03** è la versione maschile attualmente integrata. Conservare questa versione per il confronto e lasciare invariato l’inventario approvato.

Dopo aver visto il risultato, l’utente conferma che il modello è cambiato, ma lo trova ancora molto distante dal personaggio illustrato. Le animazioni gli sembrano innaturali nel loro insieme. Sono le due priorità alla ripresa. La causa dei movimenti anomali resta da accertare. Le prove visive si fanno **su iPhone, senza simulatore**.

## Da incollare nella prossima chat quando si decide di riprendere

> Riprendiamo il personaggio 3D di Frontiera 1827. Leggi `Frontiera1827/Generatore/PERSONAGGIO_3D.md` e il [README dello Studio 03](README.md). Parti dallo Studio 03, conserva l’inventario e confronta il modello con gli artwork originali. Concentrati sulla somiglianza del volto e sulla naturalezza delle animazioni. Usa Blender e RealityKit. Per le prove in gioco useremo l’iPhone, senza simulatore. Documenta separatamente rendering, verifiche tecniche e risultati osservati sul dispositivo.

## Prima sessione alla ripresa

1. **Somiglianza.** Confrontare `TentProtagonistMale` con il [volto senza cappello](../../Arte3D/Studio03/SenzaCappello.png) e il [profilo](../../Arte3D/Studio03/Profilo.png). Valutare linea dei capelli, età apparente, sguardo, mandibola e proporzioni. Salvare le nuove prove separatamente dallo Studio 03.
2. **Movimento.** Osservare su iPhone la sequenza riposo, gesto del cappello, ritorno a riposo e camminata. Controllare i bersagli delle mani, gli assi dei giunti, i tempi di transizione e l’appoggio dei piedi in `FigureRig`. Confrontare anche il modello senza accessori. Se disponibile, usare una registrazione della partita per individuare il primo fotogramma anomalo.
3. **Prima verifica.** Correggere un gesto completo e confrontarlo con la versione attuale. La mano deve raggiungere la tesa senza attraversare il volto, il gomito deve piegarsi senza scatti e il braccio deve tornare a riposo con continuità. Valutare poi pesi di deformazione, animazioni scheletriche o motion capture sulla base dei problemi osservati.

## Esperienza desiderata

Il giocatore apre l’inventario dentro o fuori dalla tenda e tocca l’illustrazione a figura intera. La scena si apre sul suo personaggio, con il volto, i vestiti e gli oggetti della partita. Anche a riposo respira, sposta il peso, muove gli occhi e reagisce al tocco. Ruotandolo si vedono la costruzione degli abiti, gli spallacci, le fondine e ciò che porta sulla schiena. Avvicinandosi al volto si riconosce la persona dell’artwork.

Un esempio di qualità attesa è il gesto di sistemare il cappello. Lo sguardo anticipa il movimento, la spalla accompagna il braccio, le dita raggiungono la tesa, il polso si adatta e la testa si inclina. La manica forma pieghe al gomito. Quando la mano scende, il tessuto si assesta e il personaggio torna naturalmente a riposo. Togliendo il cappello nell’inventario, alla riapertura scompaiono sia il cappello sia il gesto.

L’obiettivo artistico è un realismo molto elevato, coerente con le illustrazioni di Frontiera 1827. La qualità va giudicata in movimento, da più angoli e sul dispositivo. Una bella immagine frontale da sola non basta.

## Cosa esiste oggi

- Il ritratto apre una scena SwiftUI a schermo intero con RealityKit in modalità non AR. L’illustrazione originale rimane nell’inventario.
- La scena maschile carica lo Studio 03 e usa le articolazioni procedurali di Swift. La figura geometrica resta disponibile come alternativa e per il personaggio femminile. Riprende alcuni dati di aspetto e alcuni capi indossati. Il volto è ancora stilizzato e diversi elementi del corpo e dei vestiti sono semplificati.
- Sono implementati rotazione, zoom, ripristino dell’inquadratura, trascinamento delle braccia e reazioni al tocco. Sono presenti respiro, battito delle palpebre, riposo, saluto, osservazione, camminata sul posto e inchino.
- Cappello, foulard, zaino e cinturone abilitano gesti specifici. Un calcolo geometrico posiziona spalla, gomito e mano rispetto a un bersaglio. Le pose sono dimostrative e non modificano la partita.
- Foulard e due falde del cappotto usano griglie deformabili, vincoli di distanza, gravità, inerzia, brezza e collisioni semplificate. Il resto del vestiario non ha ancora una simulazione completa. Il codice considera l’opzione Riduci movimento.
- L’ultima compilazione documentata è riuscita. Una prova numerica isolata di 900 passi per ciascuna delle tre griglie ha verificato la stabilità dei valori e l’ancoraggio di un punto. Non dimostra che i vestiti siano privi di compenetrazioni. L’anteprima Xcode è andata in timeout. Il riscontro visivo dell’utente è riportato in apertura. Mancano ancora una diagnosi dei gesti e misure delle prestazioni su iPhone.
- Verificato Blender 5.3.1 in `/Applications/Blender.app/Contents/MacOS/Blender` con esecuzione Python in background.

### Studio 01 · 29 dicembre 2026

Il primo [file Blender](../../Arte3D/Studio01/Frontiera_Studio01.blend) è uno studio stilizzato del protagonista maschile. Sono disponibili [tre quarti](../../Arte3D/Studio01/TreQuarti.png), [fronte](../../Arte3D/Studio01/Fronte.png), [profilo](../../Arte3D/Studio01/Profilo.png), [retro](../../Arte3D/Studio01/Retro.png) e [volto](../../Arte3D/Studio01/Volto.png). Lo [script generatore](../../Arte3D/Studio01/crea_studio.py) riscrive il modello e i rendering nella propria cartella. Per conservare le modifiche manuali lavorare su una copia numerata.

Verificati la riapertura del file e il cambio di trasformazione del volto tra i fotogrammi 1 e 49. La scena ha nove ossa, elementi collegati rigidamente e una prova di riposo di 120 fotogrammi a 24 fps. I materiali sono procedurali. Il modello non è ancora integrato in Xcode.

### Studio 03 · Versione attuale nel gioco

Il [personaggio maschile](../../Arte3D/Studio03/Frontiera_Studio03.blend) usa volto e mani ricavati dalla base anatomica MakeHuman CC0, con texture di pelle e daino generate in Blender. Riferimenti, sorgenti e istruzioni in [Arte3D/Studio03](README.md). Vedi il [primo piano](../../Arte3D/Studio03/Volto.png) e la [vista senza cappello](../../Arte3D/Studio03/SenzaCappello.png). Il modello femminile resta procedurale.

Il catalogo attivo è `FrontieraStudio03.dataset`. La scena cerca `Face_Incarnato` e conserva la texture quando applica la carnagione. Il pacchetto contiene 36 superfici e due texture. Verificati USDZ con usdchecker, compilazione Xcode, caricamento delle texture e articolazione del braccio tramite una prova isolata del rig in RealityKit su Mac. L’utente vuole provare il gioco su iPhone e ha chiesto di evitare il simulatore.

Sul dispositivo controllare a distanza ravvicinata occhi e collo, colore di viso e mani, posizione delle dita sul cappello, maniche durante la rotazione, continuità delle ginocchia e contatto con le falde. Restano da sviluppare deformazione continua della pelle sulle articolazioni, palpebre e dita articolate, capelli più naturali e variante femminile.

### Studio 02 · Primo modello integrato nel gioco, ora archiviato

Il [modello Blender](../../Arte3D/Studio02/Frontiera_Studio02.blend) maschile introduce un viso più dettagliato, palpebre, barba, capelli mossi e cappello separato. I rendering [a tre quarti](../../Arte3D/Studio02/TreQuarti.png) e [del volto](../../Arte3D/Studio02/Volto.png) sono di Blender. La scena iOS aggiunge le falde e il foulard simulati, filtra gli accessori e applica i colori del personaggio. Il modello femminile usa ancora la geometria procedurale.

Il [generatore](../../Arte3D/Studio02/crea_studio.py) dipende dal sorgente dello Studio 01. Salvare le modifiche artistiche a parte prima di rigenerare. Aprire lo Studio 02 in Blender ed eseguire [esporta.py](../../Arte3D/Studio02/esporta.py) in modalità background per ricreare [Frontiera.usdz](../../Arte3D/Studio02/Frontiera.usdz). Il vecchio dataset Studio 02 è stato sostituito. Per aggiornare il modello attivo seguire il [README dello Studio 03](README.md). Il gioco carica il dataset e collega le mesh in posa di riposo ai giunti di FigureRig. Non rinominare i gruppi senza aggiornare attachStudio. Il rig di Blender non viene esportato come animazione scheletrica.

Compilazione Xcode riuscita. Il controllo ARKit del pacchetto è passato. In RealityKit su macOS sono stati verificati il caricamento, il movimento della mano al ruotare del braccio e la visibilità di cappello, cappotto, foulard, cinturone, stivali e tracolla al variare della dotazione. Il test isolato non verifica l’apertura dal catalogo iOS o la resa in partita.

## File da aprire per primi

I collegamenti partono dalla cartella Generatore. I comandi vanno eseguiti dalla radice del progetto. Nel navigatore Xcode può comparire un ulteriore livello Frontiera1827.

| File | Cosa contiene |
|---|---|
| [CharacterInventoryView.swift](../App/Features/Characters/Inventory/CharacterInventoryView.swift) | Ritratto, apertura della scena e passaggio di personaggio e oggetti |
| [CharacterStageView.swift](../App/Features/Characters/Inventory/CharacterStageView.swift) | FigureOutfit, pose, gesti, camera, luci, modello procedurale e animazione |
| [StageGarment.swift](../App/Features/Characters/Inventory/StageGarment.swift) | GarmentGrid per la simulazione e StageGarment per la geometria RealityKit |
| [PlayerCharacter.swift](../App/Features/Characters/Models/PlayerCharacter.swift) | Identità e caratteristiche salvate |
| [WorldObject.swift](../App/World/Objects/WorldObject.swift) | Catalogo, identificativi, posizione e proprietà degli oggetti |
| [InventoryStorageSlot.swift](../App/Features/Characters/Inventory/InventoryStorageSlot.swift) | Posizioni sul corpo, scomparti e compatibilità |
| [CampWorldInteractionService.swift](../App/Features/Gameplay/Camp/CampWorldInteractionService.swift) | Oggetti effettivamente trasportati, equipaggiamento e trasferimenti |
| [Assets.xcassets](../App/Resources/Assets.xcassets) | Artwork originali, in particolare TentProtagonistMale e TentProtagonistFemale nella cartella Characters |

## Direzione artistica e tecnica

1. **Identità e anatomia.** Confrontare entrambi gli artwork prima di modellare. Riprodurre proporzioni, lineamenti, silhouette, acconciatura e carattere. Curare mani, dita, collo, spalle e deformazioni delle articolazioni. Per profilo e retro, documentare le scelte ricostruite dalle sole viste disponibili.
2. **Materiali.** Realizzare UV e texture PBR per pelle, occhi, capelli, tessuto, cuoio, legno e metalli. Separare colore di base, normali, rugosità e metallicità dove serve. Evitare ombre e riflessi fissati nel colore. Mostrare cuciture, pieghe, usura e differenze di superficie anche sotto luci diverse.
3. **Abiti modulari.** Separare camicia, cappotto, jeans, stivali, cappello, foulard, cinturone, fondine, bisaccia e zaino. Prevedere strati compatibili, punti di aggancio e occultamento delle superfici coperte. Evitare che la pelle attraversi i capi o che lo zaino galleggi sulla schiena.
4. **Movimento.** Usare uno scheletro articolato con pesi di deformazione curati, mani prensili e controlli facciali. Combinare animazioni, bersagli per mani e sguardo, appoggio dei piedi e transizioni morbide. Evitare ripetizioni meccaniche e scatti al cambio di posa.
5. **Fisica.** Distinguere il peso del cuoio dalla leggerezza del foulard. Vincolare le cuciture, limitare l’allungamento e gestire il contatto con corpo e accessori. Provare inchini, rotazioni rapide e cambi di posa. Estendere poi il movimento secondario a spallacci, capelli e oggetti appesi.
6. **Interazioni contestuali.** Estendere i gesti a bisaccia, otre, fondina e altri oggetti presenti. Distinguere un oggetto in mano, indossato, agganciato al cinturone o chiuso nello zaino. Mostrare solo azioni fisicamente possibili. Una futura azione che consuma acqua, munizioni o altri beni dovrà usare i servizi di gioco e risultare distinta dall’anteprima.
7. **Stato del personaggio.** In una fase successiva collegare postura, espressione e respiro a stanchezza, freddo o ferite quando esistono dati di gioco attendibili. Valutare sporco, umidità e usura. Evitare di inventare valori persistenti nella vista 3D.

## Ordine di lavoro consigliato

### 1. Verificare strumenti e riferimenti

- Aprire gli artwork e rileggere il codice attuale. Acquisire una schermata del prototipo, se eseguibile, per confrontare i progressi.
- Verificare la versione di Blender e l’esecuzione di uno script Python in modalità background. Conservare file sorgente, script, texture originali e rendering di confronto fuori dalle risorse distribuite con l’app.
- Se Blender manca, lavorare intanto sulla mappatura dell’equipaggiamento e sulle prove del prototipo. Registrare il blocco specifico per la modellazione.

### 2. Completare un primo personaggio dall’inizio alla fine

Prima di produrre tutte le varianti, scegliere un protagonista di riferimento. Realizzare corpo vestito, volto, cappello, cappotto e foulard con un rig funzionante. Salvare il file .blend e produrre viste frontale, laterale, posteriore, a tre quarti e un primo piano. Confrontarle con l’artwork. Verificare almeno riposo e gesto del cappello.

Esportare una prova in USDZ o altro formato compatibile con la versione di RealityKit del progetto. Controllare scala in metri, assi, orientamento, materiali, gerarchia, scheletro e clip nell’app. Le simulazioni e i vincoli di Blender non vengono automaticamente trasferiti come fisica interattiva. Decidere cosa registrare nelle animazioni e cosa calcolare in tempo reale.

### 3. Integrare, poi estendere

Mantenere il prototipo come alternativa se il caricamento fallisce. Collegare la nuova figura agli stessi gesti e dati. Verificare il risultato su iPhone prima di replicare il lavoro sul secondo protagonista, sugli altri capi e sulle varianti di aspetto. Conservare una tabella che associ gli identificativi del catalogo a modelli, ossa di aggancio e azioni disponibili.

### 4. Misurare e rifinire

Misurare tempi di apertura, fluidità, memoria e temperatura su dispositivi rappresentativi. Come obiettivo iniziale proposto, mantenere almeno 30 fotogrammi al secondo sul dispositivo di riferimento, da identificare. Ridurre il dettaglio lontano dalla camera e sospendere animazione e simulazione quando la scena è chiusa o inattiva.

## Verifiche prima di dichiarare completata la funzione

- [ ] Apertura e chiusura ripetute dalla scheda, dentro e fuori dalla tenda, senza perdere oggetti né alterare la partita.
- [ ] Entrambi i protagonisti riconoscibili in primo piano e a figura intera, con aspetto coerente dopo il caricamento di un salvataggio.
- [ ] Rotazione completa, zoom, ripristino e tocco utilizzabili anche su schermi piccoli. Comandi accessibili e Riduci movimento verificato.
- [ ] Equipaggiare, togliere e riporre ogni capo aggiorna modello e gesti. Una pistola nella fondina segue il cinturone. Un oggetto nel baule non compare sul corpo.
- [ ] Le mani raggiungono davvero gli accessori, le dita si adattano alla presa e i piedi non scivolano nelle pose ferme.
- [ ] Foulard e cappotto si assestano dopo il movimento senza tremolii persistenti, attraversamenti evidenti o allungamenti innaturali.
- [ ] Compilazione Xcode, prova visiva su dispositivo e misure delle prestazioni documentate separatamente.

## Cosa preservare

L’utente ha approvato la grafica e l’ordine dell’inventario. Conservare **Mani, Vestiti, Cinturone, Bisaccia, Zaino**, gli altri oggetti, il baule nella tenda, la gestione delle quantità e il tutorial. Mantenere il ritratto originale come ingresso alla scena. Il lavoro riguarda il personaggio 3D e la sua integrazione. Non riscrivere l’inventario o il formato dei salvataggi per introdurre un modello grafico.
