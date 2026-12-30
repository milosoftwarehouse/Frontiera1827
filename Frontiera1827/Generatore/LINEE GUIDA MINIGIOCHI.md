# Frontiera 1827 · Linee guida per i minigiochi

Applica questa guida a ogni minigioco nuovo o da rifare, anche fuori dall’accampamento. Prima di scrivere codice o generare immagini, esamina un minigioco affine dall’avvio al rientro e apri i suoi artwork nel catalogo risorse.

## 1. Direzione artistica obbligatoria

**Ogni minigioco deve avere artwork originali creati appositamente per l’attività e per le scene che la compongono.** L’immagine deve mostrare il luogo, gli strumenti, l’azione e lo stato del mondo nel momento rappresentato.

- Mantieni lo stile pittorico di Frontiera 1827. Usa come riferimenti visivi gli artwork del progetto, per esempio `WoodcuttingScene`, `ForestCampScene` e `HorseGroomingScene`. Confronta la resa dei volti, la pennellata, le proporzioni, i materiali e la luce prima di approvare le nuove immagini.
- Ricerca un realismo pittorico a olio, con profondità atmosferica, colori naturali e dettagli credibili. Adatta luce e palette all’ora, al meteo e al luogo. Mantieni abiti, attrezzi e ambienti coerenti con il 1827.
- Prepara una breve scaletta visiva. Per ogni scena indica cosa si vede, chi compare, quale gesto si compie, dove si interagisce e cosa cambia dopo il successo o l’errore.
- Crea una scena introduttiva, le immagini necessarie alle fasi giocabili e un’illustrazione dell’esito. Se più gesti avvengono sullo stesso soggetto nella stessa inquadratura, possono condividere il dipinto. Quando cambia l’azione visibile, prepara una variante coerente.
- Mantieni continuità fra le scene. Un cavallo conserva mantello e segni distintivi, un utensile conserva forma e materiali, un oggetto raccolto scompare dal punto di raccolta.
- Lascia testi, frecce, pulsanti e indicatori fuori dal dipinto. Disegnali nell’interfaccia. Evita segnaposto, sagome geometriche e immagini generiche come artwork definitivi.

## 2. Identità del protagonista

**Quando il protagonista appare in un artwork, deve essere sempre la stessa persona del ritratto attivo nella partita.** La regola vale per introduzioni, scene interattive, intermezzi, esiti e immagini di sfondo, anche quando il personaggio è di profilo o in secondo piano.

1. Individua il ritratto effettivamente mostrato nella sessione e le personalizzazioni applicate. Apri l’immagine di riferimento e usala direttamente nella creazione di ogni variante. Una descrizione testuale, il genere o la sola carnagione non identificano il personaggio.
2. Conserva forma del viso, lineamenti, età apparente, carnagione, occhi, capelli, barba e segni distintivi. Rispetta gli abiti e l’equipaggiamento della scena. Anche mani e dettagli parziali devono essere coerenti.
3. Per ogni ritratto supportato prepara le varianti necessarie delle scene che mostrano il protagonista. Le scene prive del protagonista possono essere condivise. Se la scena richiede il protagonista, mantienilo nell’inquadratura.
4. Collega ogni variante all’identità del ritratto della partita. Verifica come la sessione risolve il ritratto e come applica eventuali maschere di colore. Il nome dell’asset di base potrebbe non descrivere tutte le personalizzazioni.
5. Confronta ogni variante fianco a fianco con il ritratto corrispondente. Se manca un riferimento o una variante, segnala la lacuna e completa la risorsa prima di considerare finito il minigioco. Non sostituire mai il protagonista con un volto generico, casuale o appartenente a un altro ritratto.

## 3. Percorso di gioco

| Momento | Esperienza da realizzare |
| --- | --- |
| Accesso | Avvia l’attività dal punto di interazione pertinente. Controlla strumenti, risorse e condizioni richieste dalla meccanica. |
| Introduzione | Mostra una carta illustrata con titolo, breve frase narrativa in italiano e indicatore di caricamento. Usa come riferimento i tre secondi delle attività da campo. |
| Azione | Presenta il ritratto attivo, la dicitura FRONTIERA · 1827, il titolo della fase, l’artwork interattivo, un’istruzione breve e il progresso. |
| Feedback | Fai percepire subito il risultato del gesto. Spiega come correggere un errore e consenti di riprovare secondo le regole dell’attività. Rispetta le impostazioni audio e aptiche. |
| Esito | Mostra l’illustrazione conclusiva, un breve testo narrativo e il risultato reale. Indica quantità, variazioni o statistiche pertinenti, inclusi eventuali limiti raggiunti. |
| Rientro | Offri un comando esplicito per tornare alla scena di provenienza. Gestisci annullamento, interruzione, salvataggio ed eventuali errori senza duplicare ricompense. |

Scegli gesti che riproducano l’azione rappresentata. Il numero di fasi e di gesti dipende dall’attività. Per la strigliatura, ad esempio, le passate seguono il verso del pelo sulla spalla, sul fianco e sulla groppa.

Evita sequenze composte soltanto da tocchi ripetuti su un pulsante generico. Ogni fase deve chiedere un gesto o una decisione legati all’attività, produrre un riscontro visivo immediato e poter essere ripetuta o corretta dopo un errore. Un pulsante può essere un’alternativa accessibile a un gesto, ma non deve sostituire l’interazione principale quando il dipinto permette di rappresentarla direttamente.

## 4. Integrazione nel progetto

- Consulta `CampActivityViews.swift` per le carte introduttive e i gesti guidati, `WoodcuttingGameView.swift` per il percorso completo e `HorseGroomingView.swift` per le tracce sul dipinto. Per un’attività articolata consulta anche `HuntingGameView.swift`. Riusa i componenti compatibili.
- Segui la grafica esistente con caratteri serif, carta chiara, fondi scuri e accenti dorati. Mantieni leggibili le istruzioni e raggiungibili i comandi anche sugli schermi piccoli.
- Inserisci gli artwork nel catalogo `Assets.xcassets`, nella sezione pertinente di `SessionArt`. Usa nomi coerenti per attività, scena e variante del ritratto. Verifica che ogni nome richiesto dal codice risolva l’immagine corretta.
- Posiziona le aree interattive rispetto al dipinto effettivamente visualizzato. Verifica proporzioni, ritagli e allineamento su più dimensioni. Offri azioni accessibili per i gesti di precisione.
- Applica gli effetti sul mondo tramite i servizi esistenti, una sola volta al momento previsto. Il riepilogo deve riflettere i valori registrati. Annulla timer e suoni quando si esce.

## 5. Verifica prima della consegna

- [ ] Ogni scena ha un artwork dedicato e coerente con lo stile del progetto.
- [ ] Ogni apparizione del protagonista è stata confrontata con il ritratto attivo, per tutte le varianti supportate.
- [ ] Cambiando personaggio e ricaricando la partita compaiono sempre le immagini corrette.
- [ ] Introduzione, istruzioni, gesti, errori, esito e rientro sono stati provati dall’inizio alla fine.
- [ ] Annullamento, nuovo tentativo e rientro non causano perdite o premi duplicati.
- [ ] Artwork, bersagli, testi e comandi sono stati verificati su schermi diversi, anche con audio e vibrazione disattivati.
- [ ] Il progetto compila. Indica nella consegna quali prove sono state eseguite e quali restano da fare.
