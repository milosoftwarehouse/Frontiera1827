# FRONTIERA 1827

**Gioco di ruolo narrativo e di sopravvivenza per iOS**  
Presentazione del progetto · Dicembre 2026

## Il viaggio comincia al campo

Prima di partire, il giocatore deve decidere che cosa portare con sé. Una porzione di selvaggina può diventare il brodo della sera. L’acqua rimasta nella pentola può tornare nell’otre. Un coltello riposto nel baule dovrà essere recuperato prima di poterlo usare durante il viaggio.

*Frontiera 1827* racconta la vita di frontiera attraverso questi gesti. Il giocatore crea un personaggio, si prende cura del cavallo, prepara il campo e sceglie la prossima destinazione. Il tempo trascorre, le condizioni fisiche cambiano e il diario illustrato conserva la memoria del cammino.

L’obiettivo creativo è dare peso alle decisioni quotidiane. La posizione di un oggetto, il momento in cui fermarsi e le risorse riservate alla tappa successiva contribuiscono a costruire una storia personale.

## Obiettivi raggiunti

### Un protagonista con una storia

La creazione del personaggio comprende identità, provenienza, aspetto, attributi e abilità. La scheda raccoglie le informazioni del protagonista. Le letture introduttive, i pensieri e i ricordi del cavallo affiancano il racconto delle attività quotidiane.

### Un campo in cui imparare a vivere

Il tutorial si articola in trenta passaggi distribuiti in sette capitoli. La prima lezione accompagna il giocatore dalla raccolta della legna all’accensione del fuoco. Le successive introducono tiro e caccia, cucina, cura del cavallo, equipaggiamento, riposo e preparazione del viaggio. La guida si può interrompere per proseguire in autonomia.

### Oggetti con una posizione e un uso

Ogni unità ha un’identità propria. Una cartuccia può passare dalla scatola a un alloggiamento dell’arma e venire consumata senza modificare le altre. Tasche, zaino, fondina, baule e bisacce hanno funzioni distinte. Peso, volume e compatibilità influiscono sulla sistemazione del carico.

### Dal bosco al lago

La raccolta e il taglio della legna richiedono gesti diversi. Nella caccia il giocatore prepara l’equipaggiamento, si avvicina alla preda e sceglie quando tirare. A Widow’s Lake può esplorare la riva, pescare, assicurare la cima ed entrare nella casa. La mappa e il diario illustrato collegano queste esperienze al viaggio.

### Continuità della partita

Il progetto integra salvataggi locali del personaggio e del mondo, checkpoint di sessione, calendario, meteo e simulazione delle condizioni fisiche. L’interfaccia combina illustrazioni, pannelli di gioco, suoni e risposte aptiche.

## Una sequenza per la presentazione

1. **Dare un volto al viaggio.** Mostrare l’origine e il ritratto del protagonista, poi aprire la radura.
2. **Accendere il primo fuoco.** Raccogliere un ramo e le foglie, spaccare il ciocco e preparare il focolare.
3. **Mostrare il valore di una singola unità.** Aprire la scatola delle munizioni, trasferire una cartuccia e mostrare il nuovo conteggio.
4. **Preparare la partenza.** Mostrare il cavallo, il carico e il passaggio dal campo alla mappa.
5. **Chiudere sul diario.** Usare una partita dimostrativa già avanzata per presentare una pagina illustrata e l’arrivo al lago.

Questa sequenza è una proposta di regia. Prima dell’evento va provata sul dispositivo di presentazione con una partita dedicata, separata dai salvataggi personali.

## Revisione tecnica del 24 e 25 dicembre 2026

| Area | Intervento |
| --- | --- |
| Salvataggi | La sostituzione della partita avviene alla conferma del personaggio. Gli errori di caricamento del checkpoint vengono segnalati. Il registro rifiuta identificatori duplicati senza riscrivere il file. |
| Inventario | La verifica del possesso risale ai contenitori esterni. Il calcolo del peso per le ricompense comprende il contenuto annidato. Le munizioni con caratteristiche differenti rimangono distinguibili. |
| Risorse | La cottura, il travaso tra due riserve, la ricompensa del bosco e la dotazione iniziale di armi e munizioni usano ciascuno una scrittura unica del registro per le modifiche correlate. |
| Minigiochi | La caccia sospende il rientro automatico in background e durante il tutorial evidenzia la mira corretta. Si può ravvivare il fuoco a mano anche in gioco libero. Nella pesca una traccia indica la traiettoria e il conteggio esclude gli archi saltati fuori dalla zona valida. |
| Interfaccia e guida | Migliorate le indicazioni per la ricarica e la selezione del foulard. Gli sfondi del menu sono decorativi per VoiceOver e i cursori del volume hanno etichette esplicite. Corretti il contatore dei capitoli, la lettura immediata dei racconti, il contrasto dei pannelli e i testi delle condizioni fisiche. |

Il minigioco di cucina usa le illustrazioni dedicate alle ricette e al protagonista. Il comando di cottura può essere usato senza sincronizzare il gesto con un indicatore in movimento quando sono attivi VoiceOver o Riduci movimento. Il montaggio e lo smontaggio della tenda attendono la chiusura della schermata prima di cambiare scena.

### Verifiche eseguite

- Build dello schema attivo completata in Xcode.
- Ventitré test Swift Testing superati su macOS. Le verifiche comprendono il ripristino degli identificatori dei trenta passi del tutorial, il tiro guidato, gli esiti della ricerca del cervo, le mani del personaggio, la migrazione delle pile, i salvataggi con duplicati e il rifiuto di operazioni incoerenti.
- Prove integrate del campo con dati temporanei. Taglio del ciocco, accensione con una singola unità, cucina a inventario pieno, travaso, consumo, cottura di una trota, deposito delle provviste, caricamento delle armi, baule e trasporto della tenda sono stati verificati direttamente sui modelli di gioco.
- Controlli del calendario e delle ricorrenze annuali, dell’avanzamento del meteo, del recupero durante il sonno e della cura del cavallo. Una sosta di 24 ore e 24 soste consecutive di un’ora producono lo stesso risultato per il cavallo.
- Simulazione dei percorsi verso le 45 mete sbloccabili, con verifica dei minuti trascorsi, delle soste e della ripresa di un viaggio interrotto. Verificati i riferimenti alle tavole illustrate per 60 incontri, le destinazioni e le descrizioni del percorso.
- Decodifica di un’anteprima per ciascuno dei 213 set di immagini e controllo delle varianti dei ritratti per il bosco e la caccia.
- Verifica preliminare su iPhone 18 Pro simulato con iOS 27.2 di avvio, menu, impostazioni, manuali e annullamento della nuova partita. Su iPhone 18 Pro Max simulato è stata creata una partita di prova. Il percorso ha incluso raccolta, spaccatura del ciocco, accensione manuale con il microfono negato, tiro e ingresso nella prima battuta di caccia. Dopo la reinstallazione, la partita di prova è ripresa al passo 7 con 99 cartucce. La leggibilità del conteggio nel pannello Fucile è stata ricontrollata sul simulatore. La caccia al cervo ha assegnato tre porzioni di selvaggina. Dopo la raccolta di un litro d’acqua, una porzione è stata trasferita nella pentola insieme all’acqua per il brodo.

Lo schema Xcode attivo non ha eseguito test. La suite separata si avvia dalla radice del progetto con `bash Verifiche/esegui.sh` e usa copie temporanee dei sorgenti interessati. I test del registro scrivono in file temporanei. Per isolare il campo, la suite utilizza un coordinatore di prova con registro degli oggetti e punti di ispezione. La simulazione non copre le interazioni fisiche con il dispositivo.

## Obiettivi ancora da sviluppare

### Prima della dimostrazione pubblica

- Provare tutti e trenta i passaggi del tutorial su una nuova partita, riprendendo la sessione dopo la cucina, lo spogliatoio e lo smontaggio del campo. Verificare che ogni passaggio proponga un’azione realmente disponibile.
- Ripetere la sequenza dimostrativa su dispositivo fisico, anche dopo una sospensione. Controllare microfono, alternativa manuale al soffio, audio, vibrazioni e comportamento senza permessi.
- Collaudare a inventario pieno la caccia, la pesca, il travaso e la cucina. Confrontare quantità, peso e posizione degli oggetti prima e dopo il riavvio.
- Rivedere ogni illustrazione a schermo intero e nei ritagli dei pannelli, verificare la leggibilità sui display piccoli e completare la rilettura editoriale di testi, manuali e racconti.
- Documentare provenienza, attribuzioni e autorizzazioni per illustrazioni, brani e registrazioni destinati alla diffusione pubblica.

### Verso la distribuzione

Integrare i test nello schema Xcode, aggiungere prove automatiche dell’interfaccia e delle migrazioni, prevedere il recupero da una copia di sicurezza e misurare la stabilità durante sessioni prolungate. Completare il collaudo con VoiceOver e testo ingrandito. Organizzare una prova esterna con giocatori che affrontino la guida senza assistenza e raccogliere i punti in cui si interrompono o perdono l’orientamento.

### Sviluppo creativo

Approfondire le destinazioni con incontri e conseguenze legate alle scelte di viaggio. Usare il diario per richiamare eventi precedenti e valutare l’apertura delle Terre Occidentali, oggi indicate sulla mappa come espansione bloccata.

**Stato della versione** · Build compilata con verifiche mirate superate. La validazione completa per la presentazione pubblica e la distribuzione resta aperta.
