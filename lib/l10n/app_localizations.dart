import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_it.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('it'),
  ];

  /// Nome dell'app, mostrato come titolo dell'applicazione e nella home.
  ///
  /// In it, this message translates to:
  /// **'LevelUp'**
  String get appTitle;

  /// Ricompensa in EXP mostrata sul tile di un'abitudine (es. "+20 EXP").
  ///
  /// In it, this message translates to:
  /// **'+{exp} EXP'**
  String habitExpGain(int exp);

  /// Etichetta di accessibilità del check di un'abitudine ancora da fare.
  ///
  /// In it, this message translates to:
  /// **'Completa {name}'**
  String habitCheckComplete(String name);

  /// Etichetta di accessibilità del check di un'abitudine già completata oggi.
  ///
  /// In it, this message translates to:
  /// **'{name} completata'**
  String habitCheckDone(String name);

  /// Saluto della Home dalle 05:00 alle 11:59.
  ///
  /// In it, this message translates to:
  /// **'Buongiorno, {name}'**
  String homeGreetingMorning(String name);

  /// Saluto della Home dalle 12:00 alle 17:59.
  ///
  /// In it, this message translates to:
  /// **'Buon pomeriggio, {name}'**
  String homeGreetingAfternoon(String name);

  /// Saluto della Home dalle 18:00 alle 04:59.
  ///
  /// In it, this message translates to:
  /// **'Buonasera, {name}'**
  String homeGreetingEvening(String name);

  /// Nome mostrato nel saluto quando l'eroe non ha un nome.
  ///
  /// In it, this message translates to:
  /// **'Eroe'**
  String get heroFallbackName;

  /// Riga sotto la barra della missione di oggi.
  ///
  /// In it, this message translates to:
  /// **'{done}/{due} completate · +{exp} EXP rimasti'**
  String heroMissionProgress(int done, int due, int exp);

  /// Etichetta della statistica delle habit completate oggi (mostrata in maiuscolo).
  ///
  /// In it, this message translates to:
  /// **'Fatte'**
  String get statDone;

  /// Etichetta della statistica degli EXP guadagnati oggi.
  ///
  /// In it, this message translates to:
  /// **'EXP'**
  String get statExp;

  /// Etichetta della statistica della streak più lunga.
  ///
  /// In it, this message translates to:
  /// **'Streak'**
  String get statStreak;

  /// Etichetta della statistica del livello dell'eroe.
  ///
  /// In it, this message translates to:
  /// **'Livello'**
  String get statLevel;

  /// Titolo della sezione delle habit di oggi nella Home.
  ///
  /// In it, this message translates to:
  /// **'Oggi'**
  String get homeTodayTitle;

  /// Azione che apre la lista di tutte le habit.
  ///
  /// In it, this message translates to:
  /// **'Vedi tutte'**
  String get homeSeeAll;

  /// Messaggio quando non resta nulla da fare oggi o nessuna habit è dovuta.
  ///
  /// In it, this message translates to:
  /// **'Tutto fatto per oggi'**
  String get homeAllDone;

  /// Messaggio quando il caricamento dei dati della Home fallisce.
  ///
  /// In it, this message translates to:
  /// **'Impossibile caricare le habit'**
  String get homeLoadError;

  /// Etichetta di accessibilità dell'avatar nella Home.
  ///
  /// In it, this message translates to:
  /// **'Apri il profilo'**
  String get homeOpenProfile;

  /// Etichetta di accessibilità della pill dei punti nella Home.
  ///
  /// In it, this message translates to:
  /// **'Reward points: {points}. Apri il Reward Shop'**
  String homeOpenRewards(int points);

  /// Etichetta di accessibilità dell'area statistiche nella Home.
  ///
  /// In it, this message translates to:
  /// **'Apri la missione di oggi'**
  String get homeOpenMission;

  /// Etichetta di accessibilità del pulsante che chiude uno sheet a tutta altezza.
  ///
  /// In it, this message translates to:
  /// **'Chiudi'**
  String get sheetClose;

  /// Titolo dello sheet della missione di oggi.
  ///
  /// In it, this message translates to:
  /// **'Missione di oggi'**
  String get missionTitle;

  /// Habit dovute completate, sotto la percentuale nel ring della missione.
  ///
  /// In it, this message translates to:
  /// **'{done} di {due}'**
  String missionRingCount(int done, int due);

  /// Riga sotto il ring quando tutte le habit dovute sono fatte.
  ///
  /// In it, this message translates to:
  /// **'Missione completata'**
  String get missionCompleted;

  /// Messaggio quando il caricamento delle statistiche fallisce.
  ///
  /// In it, this message translates to:
  /// **'Impossibile caricare le statistiche'**
  String get missionLoadError;

  /// Metrica della missione: EXP guadagnati oggi.
  ///
  /// In it, this message translates to:
  /// **'EXP oggi'**
  String get missionStatExpToday;

  /// Metrica della missione: record di streak di sempre.
  ///
  /// In it, this message translates to:
  /// **'Streak più lunga'**
  String get missionStatBestStreak;

  /// Metrica della missione: completamenti di oggi e dei sei giorni prima.
  ///
  /// In it, this message translates to:
  /// **'Completate 7 giorni'**
  String get missionStatLast7Days;

  /// Metrica della missione: quota settimanale già fatta.
  ///
  /// In it, this message translates to:
  /// **'Tasso settimanale'**
  String get missionStatWeeklyRate;

  /// Titolo del grafico dei completamenti della settimana.
  ///
  /// In it, this message translates to:
  /// **'Completate questa settimana'**
  String get missionChartCompletions;

  /// Titolo del grafico degli EXP della settimana.
  ///
  /// In it, this message translates to:
  /// **'EXP questa settimana'**
  String get missionChartExp;

  /// Titolo dell'elenco della costanza settimanale delle habit dovute oggi.
  ///
  /// In it, this message translates to:
  /// **'Costanza per habit'**
  String get missionConsistencyTitle;

  /// Stato di accessibilità di una riga di costanza: habit già completata oggi.
  ///
  /// In it, this message translates to:
  /// **'Completata oggi'**
  String get missionConsistencyDoneToday;

  /// Sopratitolo dell'overlay che appare dopo aver completato una habit.
  ///
  /// In it, this message translates to:
  /// **'Habit completata'**
  String get overlayExpTitle;

  /// Riga sotto la barra dell'overlay EXP: livello dell'eroe e EXP verso il prossimo.
  ///
  /// In it, this message translates to:
  /// **'Livello {level} · {exp}/{total} EXP'**
  String overlayExpProgress(int level, int exp, int total);

  /// Pulsante che chiude l'overlay EXP.
  ///
  /// In it, this message translates to:
  /// **'Continua'**
  String get overlayContinue;

  /// Etichetta di accessibilità dello sfondo toccabile che chiude un overlay.
  ///
  /// In it, this message translates to:
  /// **'Chiudi'**
  String get overlayDismiss;

  /// Sopratitolo dell'overlay di level up.
  ///
  /// In it, this message translates to:
  /// **'Level Up'**
  String get overlayLevelUpOverline;

  /// Etichetta sopra il numero nel medaglione dell'overlay di level up (resa in maiuscolo).
  ///
  /// In it, this message translates to:
  /// **'Livello'**
  String get overlayLevelLabel;

  /// Titolo dell'overlay di level up.
  ///
  /// In it, this message translates to:
  /// **'Sei salito di livello!'**
  String get overlayLevelUpTitle;

  /// Badge dei reward points guadagnati con il level up.
  ///
  /// In it, this message translates to:
  /// **'+{points} Reward Points'**
  String overlayLevelUpPoints(int points);

  /// Testo sotto il badge dell'overlay di level up, con il totale dei reward points.
  ///
  /// In it, this message translates to:
  /// **'Ora hai {points} punti. Spendili per sbloccare i premi che ti sei meritato.'**
  String overlayLevelUpBalance(int points);

  /// Pulsante principale dell'overlay di level up: apre il Reward Shop.
  ///
  /// In it, this message translates to:
  /// **'Vai al Reward Shop'**
  String get overlayGoToRewards;

  /// Azione secondaria dell'overlay di level up: chiude senza aprire il Reward Shop.
  ///
  /// In it, this message translates to:
  /// **'Continua più tardi'**
  String get overlayLater;

  /// Frequenza di una habit dovuta ogni giorno.
  ///
  /// In it, this message translates to:
  /// **'Ogni giorno'**
  String get habitFrequencyDaily;

  /// Frequenza di una habit dovuta 5 volte a settimana.
  ///
  /// In it, this message translates to:
  /// **'5x/sett'**
  String get habitFrequencyX5;

  /// Frequenza di una habit dovuta 3 volte a settimana.
  ///
  /// In it, this message translates to:
  /// **'3x/sett'**
  String get habitFrequencyX3;

  /// Frequenza di una habit dovuta 2 volte a settimana.
  ///
  /// In it, this message translates to:
  /// **'2x/sett'**
  String get habitFrequencyX2;

  /// Difficoltà facile di una habit.
  ///
  /// In it, this message translates to:
  /// **'Facile'**
  String get habitDifficultyEasy;

  /// Difficoltà media di una habit.
  ///
  /// In it, this message translates to:
  /// **'Media'**
  String get habitDifficultyMedium;

  /// Difficoltà alta di una habit.
  ///
  /// In it, this message translates to:
  /// **'Difficile'**
  String get habitDifficultyHard;

  /// Sottotitolo del dettaglio habit: frequenza e difficoltà (es. "3x/sett · Difficile").
  ///
  /// In it, this message translates to:
  /// **'{frequency} · {difficulty}'**
  String habitDetailSubtitle(String frequency, String difficulty);

  /// Etichetta della statistica EXP guadagnata per completamento nel dettaglio habit (mostrata in maiuscolo).
  ///
  /// In it, this message translates to:
  /// **'EXP per volta'**
  String get habitDetailStatExp;

  /// Etichetta della statistica streak nel dettaglio habit (mostrata in maiuscolo).
  ///
  /// In it, this message translates to:
  /// **'Streak'**
  String get habitDetailStatStreak;

  /// Etichetta della statistica dei completamenti totali nel dettaglio habit (mostrata in maiuscolo).
  ///
  /// In it, this message translates to:
  /// **'Totali'**
  String get habitDetailStatTotal;

  /// Azione principale del dettaglio habit: completa la habit adesso.
  ///
  /// In it, this message translates to:
  /// **'Completa ora'**
  String get habitDetailComplete;

  /// Azione principale del dettaglio habit quando la habit è già stata completata oggi (disabilitata).
  ///
  /// In it, this message translates to:
  /// **'Già completata oggi'**
  String get habitDetailCompleted;

  /// Azione del dettaglio habit che apre il form di modifica.
  ///
  /// In it, this message translates to:
  /// **'Modifica'**
  String get habitDetailEdit;

  /// Azione del dettaglio habit che archivia la habit.
  ///
  /// In it, this message translates to:
  /// **'Archivia'**
  String get habitDetailArchive;

  /// Azione che riporta una habit archiviata tra quelle attive.
  ///
  /// In it, this message translates to:
  /// **'Ripristina'**
  String get habitRestore;

  /// Titolo della lista di tutte le habit.
  ///
  /// In it, this message translates to:
  /// **'Tutte le habit'**
  String get allHabitsTitle;

  /// Etichetta di accessibilità dell'azione "+" della lista habit.
  ///
  /// In it, this message translates to:
  /// **'Nuova habit'**
  String get allHabitsAdd;

  /// Interruttore della lista habit che mostra anche quelle archiviate.
  ///
  /// In it, this message translates to:
  /// **'Mostra archiviate'**
  String get allHabitsShowArchived;

  /// Messaggio della lista habit quando non c'è nulla da mostrare.
  ///
  /// In it, this message translates to:
  /// **'Nessuna habit'**
  String get allHabitsEmpty;

  /// Tag di una habit archiviata nella lista.
  ///
  /// In it, this message translates to:
  /// **'Archiviata'**
  String get allHabitsArchivedTag;

  /// Messaggio quando la lista delle habit non si carica.
  ///
  /// In it, this message translates to:
  /// **'Impossibile caricare le habit'**
  String get allHabitsLoadError;

  /// Titolo del form di una nuova habit; è anche il nome dato a una habit salvata senza nome.
  ///
  /// In it, this message translates to:
  /// **'Nuova habit'**
  String get habitFormTitleNew;

  /// Titolo del form di modifica di una habit.
  ///
  /// In it, this message translates to:
  /// **'Modifica habit'**
  String get habitFormTitleEdit;

  /// Pulsante che chiude il form habit senza salvare.
  ///
  /// In it, this message translates to:
  /// **'Annulla'**
  String get habitFormCancel;

  /// Pulsante che salva il form habit.
  ///
  /// In it, this message translates to:
  /// **'Salva'**
  String get habitFormSave;

  /// Etichetta del campo nome del form habit, in maiuscolo.
  ///
  /// In it, this message translates to:
  /// **'NOME HABIT'**
  String get habitFormNameLabel;

  /// Esempio mostrato nel campo nome vuoto del form habit.
  ///
  /// In it, this message translates to:
  /// **'Es. Allenamento in palestra'**
  String get habitFormNameHint;

  /// Etichetta del selettore del colore della habit, in maiuscolo.
  ///
  /// In it, this message translates to:
  /// **'COLORE'**
  String get habitFormColorLabel;

  /// Etichetta del selettore dell'icona della habit, in maiuscolo.
  ///
  /// In it, this message translates to:
  /// **'ICONA'**
  String get habitFormIconLabel;

  /// Etichetta del selettore della difficoltà, in maiuscolo.
  ///
  /// In it, this message translates to:
  /// **'DIFFICOLTÀ'**
  String get habitFormDifficultyLabel;

  /// Etichetta del selettore della frequenza, in maiuscolo.
  ///
  /// In it, this message translates to:
  /// **'FREQUENZA'**
  String get habitFormFrequencyLabel;

  /// Etichetta di accessibilità di una cella del selettore icone: la sua posizione nell'elenco.
  ///
  /// In it, this message translates to:
  /// **'Icona {position} di {total}'**
  String habitFormIconOption(int position, int total);

  /// EXP guadagnata con una difficoltà, mostrata sull'opzione (es. "+20").
  ///
  /// In it, this message translates to:
  /// **'+{exp}'**
  String habitFormExpValue(int exp);

  /// Nota del form habit: l'EXP dipende dalla difficoltà e non si modifica.
  ///
  /// In it, this message translates to:
  /// **'L\'EXP è fissa per difficoltà. I reward points arrivano solo al level up.'**
  String get habitFormExpNote;

  /// Avviso mostrato in modifica quando si cambia la frequenza di una habit.
  ///
  /// In it, this message translates to:
  /// **'La nuova frequenza vale anche per la settimana in corso.'**
  String get habitFormFrequencyNote;

  /// Titolo del dialogo che chiede conferma prima di chiudere il form con modifiche non salvate.
  ///
  /// In it, this message translates to:
  /// **'Scartare le modifiche?'**
  String get formDiscardTitle;

  /// Testo del dialogo di conferma per scartare le modifiche a un form (habit o reward).
  ///
  /// In it, this message translates to:
  /// **'Quello che hai cambiato non verrà salvato.'**
  String get formDiscardBody;

  /// Pulsante del dialogo che chiude il form (habit o reward) scartando le modifiche.
  ///
  /// In it, this message translates to:
  /// **'Scarta'**
  String get formDiscardConfirm;

  /// Pulsante del dialogo che torna al form (habit o reward).
  ///
  /// In it, this message translates to:
  /// **'Continua a modificare'**
  String get formDiscardKeep;

  /// Messaggio del form di modifica quando la habit non esiste.
  ///
  /// In it, this message translates to:
  /// **'Questa habit non esiste più.'**
  String get habitFormNotFound;

  /// Messaggio del form di modifica quando la habit non si carica.
  ///
  /// In it, this message translates to:
  /// **'Impossibile caricare la habit.'**
  String get habitFormLoadError;

  /// Nome del colore habit che segue l'accento scelto dall'utente.
  ///
  /// In it, this message translates to:
  /// **'Accento'**
  String get habitHueRed;

  /// Nome del colore habit blu.
  ///
  /// In it, this message translates to:
  /// **'Blu'**
  String get habitHueBlue;

  /// Nome del colore habit teal.
  ///
  /// In it, this message translates to:
  /// **'Teal'**
  String get habitHueTeal;

  /// Nome del colore habit verde.
  ///
  /// In it, this message translates to:
  /// **'Verde'**
  String get habitHueGreen;

  /// Nome del colore habit oro.
  ///
  /// In it, this message translates to:
  /// **'Oro'**
  String get habitHueGold;

  /// Descrizione della difficoltà facile nel form habit.
  ///
  /// In it, this message translates to:
  /// **'Gesti quotidiani leggeri'**
  String get habitDifficultyHintEasy;

  /// Descrizione della difficoltà media nel form habit.
  ///
  /// In it, this message translates to:
  /// **'Un po’ di impegno'**
  String get habitDifficultyHintMedium;

  /// Descrizione della difficoltà difficile nel form habit.
  ///
  /// In it, this message translates to:
  /// **'Sforzo reale e costante'**
  String get habitDifficultyHintHard;

  /// Titolo dello sheet del Reward Shop.
  ///
  /// In it, this message translates to:
  /// **'Reward Shop'**
  String get rewardShopTitle;

  /// Etichetta di accessibilità del pulsante + del Reward Shop.
  ///
  /// In it, this message translates to:
  /// **'Nuova reward'**
  String get rewardShopAdd;

  /// Tab delle reward ancora da sbloccare.
  ///
  /// In it, this message translates to:
  /// **'Disponibili'**
  String get rewardShopTabAvailable;

  /// Tab delle reward già sbloccate.
  ///
  /// In it, this message translates to:
  /// **'Sbloccate'**
  String get rewardShopTabUnlocked;

  /// Etichetta della riga con i reward points dell'eroe.
  ///
  /// In it, this message translates to:
  /// **'Punti disponibili'**
  String get rewardShopBalance;

  /// Errore di caricamento del Reward Shop.
  ///
  /// In it, this message translates to:
  /// **'Impossibile caricare le reward'**
  String get rewardShopLoadError;

  /// Titolo dello stato vuoto della tab Disponibili.
  ///
  /// In it, this message translates to:
  /// **'Nessuna reward ancora'**
  String get rewardShopEmptyTitle;

  /// Testo dello stato vuoto della tab Disponibili.
  ///
  /// In it, this message translates to:
  /// **'Crea il primo premio che vuoi meritarti'**
  String get rewardShopEmptyBody;

  /// Pulsante dello stato vuoto: apre il form reward.
  ///
  /// In it, this message translates to:
  /// **'Crea reward'**
  String get rewardShopEmptyCta;

  /// Titolo dello stato vuoto della tab Sbloccate.
  ///
  /// In it, this message translates to:
  /// **'Nessuna reward sbloccata'**
  String get rewardShopUnlockedEmptyTitle;

  /// Testo dello stato vuoto della tab Sbloccate.
  ///
  /// In it, this message translates to:
  /// **'Le reward che sblocchi compaiono qui'**
  String get rewardShopUnlockedEmptyBody;

  /// Rarità piccola di una reward.
  ///
  /// In it, this message translates to:
  /// **'Piccola'**
  String get rewardTierSmall;

  /// Rarità media di una reward.
  ///
  /// In it, this message translates to:
  /// **'Media'**
  String get rewardTierMedium;

  /// Rarità grande di una reward.
  ///
  /// In it, this message translates to:
  /// **'Grande'**
  String get rewardTierLarge;

  /// Unità sotto il costo di una reward.
  ///
  /// In it, this message translates to:
  /// **'punti'**
  String get rewardCardPointsUnit;

  /// Titolo del form di una nuova reward; è anche il nome dato a una reward salvata senza nome.
  ///
  /// In it, this message translates to:
  /// **'Nuova reward'**
  String get rewardFormTitleNew;

  /// Titolo del form di modifica di una reward; è anche l'azione di accessibilità della card dello Shop (pressione prolungata).
  ///
  /// In it, this message translates to:
  /// **'Modifica reward'**
  String get rewardFormTitleEdit;

  /// Pulsante che chiude il form reward senza salvare.
  ///
  /// In it, this message translates to:
  /// **'Annulla'**
  String get rewardFormCancel;

  /// Pulsante che salva il form reward.
  ///
  /// In it, this message translates to:
  /// **'Salva'**
  String get rewardFormSave;

  /// Etichetta del campo nome del form reward.
  ///
  /// In it, this message translates to:
  /// **'NOME REWARD'**
  String get rewardFormNameLabel;

  /// Suggerimento nel campo nome vuoto del form reward.
  ///
  /// In it, this message translates to:
  /// **'Es. Cena fuori'**
  String get rewardFormNameHint;

  /// Etichetta del campo nota del form reward.
  ///
  /// In it, this message translates to:
  /// **'NOTA (FACOLTATIVA)'**
  String get rewardFormNoteLabel;

  /// Suggerimento nel campo nota vuoto del form reward.
  ///
  /// In it, this message translates to:
  /// **'Es. Il ristorante che voglio provare'**
  String get rewardFormNoteHint;

  /// Etichetta della scelta della rarità nel form reward.
  ///
  /// In it, this message translates to:
  /// **'RARITÀ'**
  String get rewardFormTierLabel;

  /// Costo di una rarità, mostrato sull'opzione (es. "25 punti").
  ///
  /// In it, this message translates to:
  /// **'{cost} punti'**
  String rewardFormTierCost(int cost);

  /// Nota del form reward: livelli necessari per la rarità scelta (ceil(costo / rpPerLevel)) e punti guadagnati a ogni livello (rpPerLevel).
  ///
  /// In it, this message translates to:
  /// **'≈ {levels} level up per sbloccarla. Guadagni {points} punti a ogni livello.'**
  String rewardFormLevelsNote(int levels, int points);

  /// Pulsante del form di modifica che elimina la reward.
  ///
  /// In it, this message translates to:
  /// **'Elimina reward'**
  String get rewardFormDelete;

  /// Titolo del dialogo che chiede conferma prima di eliminare una reward.
  ///
  /// In it, this message translates to:
  /// **'Eliminare questa reward?'**
  String get rewardFormDeleteTitle;

  /// Testo del dialogo di conferma per eliminare una reward.
  ///
  /// In it, this message translates to:
  /// **'Sparirà dallo Shop. L\'azione non si può annullare.'**
  String get rewardFormDeleteBody;

  /// Pulsante del dialogo che rinuncia a eliminare la reward.
  ///
  /// In it, this message translates to:
  /// **'Tienila'**
  String get rewardFormDeleteKeep;

  /// Pulsante del dialogo che elimina la reward.
  ///
  /// In it, this message translates to:
  /// **'Elimina'**
  String get rewardFormDeleteConfirm;

  /// Messaggio del form di modifica quando la reward non esiste o è già stata sbloccata.
  ///
  /// In it, this message translates to:
  /// **'Questa reward non esiste più.'**
  String get rewardFormNotFound;

  /// Messaggio del form reward quando salvare o eliminare non è riuscito per un errore (può funzionare riprovando).
  ///
  /// In it, this message translates to:
  /// **'Operazione non riuscita. Riprova.'**
  String get rewardFormActionError;

  /// Messaggio del form di modifica quando la reward non si carica.
  ///
  /// In it, this message translates to:
  /// **'Impossibile caricare la reward.'**
  String get rewardFormLoadError;

  /// Pulsante di una reward che l'eroe può permettersi.
  ///
  /// In it, this message translates to:
  /// **'Sblocca · {cost} punti'**
  String rewardCardUnlock(int cost);

  /// Pulsante di una reward troppo costosa: il tap mostra il toast.
  ///
  /// In it, this message translates to:
  /// **'Servono {cost} punti'**
  String rewardCardLocked(int cost);

  /// Data e livello del riscatto, sotto il nome (es. 28 giu · Liv. 4).
  ///
  /// In it, this message translates to:
  /// **'{date} · Liv. {level}'**
  String redeemedRowMeta(String date, int level);

  /// Costo pagato per una reward sbloccata.
  ///
  /// In it, this message translates to:
  /// **'−{cost}'**
  String redeemedRowCost(int cost);

  /// Sopratitolo dell'overlay di riscatto (reso in maiuscolo).
  ///
  /// In it, this message translates to:
  /// **'Reward sbloccata'**
  String get rewardUnlockedOverline;

  /// Testo dell'overlay di riscatto.
  ///
  /// In it, this message translates to:
  /// **'Te la sei guadagnata. Ora vai e goditela davvero.'**
  String get rewardUnlockedBody;

  /// Pulsante che chiude l'overlay di riscatto.
  ///
  /// In it, this message translates to:
  /// **'Fantastico'**
  String get rewardUnlockedCta;

  /// Titolo del toast mostrato su una reward troppo costosa.
  ///
  /// In it, this message translates to:
  /// **'Punti insufficienti'**
  String get insufficientPointsTitle;

  /// Testo del toast di punti insufficienti.
  ///
  /// In it, this message translates to:
  /// **'Ti mancano ancora {missing} punti. Completa qualche habit e sali di livello.'**
  String insufficientPointsBody(int missing);

  /// Nome del tier bronzo di una medaglia.
  ///
  /// In it, this message translates to:
  /// **'Bronzo'**
  String get medalTierBronze;

  /// Nome del tier argento di una medaglia.
  ///
  /// In it, this message translates to:
  /// **'Argento'**
  String get medalTierSilver;

  /// Nome del tier oro di una medaglia.
  ///
  /// In it, this message translates to:
  /// **'Oro'**
  String get medalTierGold;

  /// Nome della traccia medaglie sul record di streak.
  ///
  /// In it, this message translates to:
  /// **'Streak'**
  String get medalTrackStreak;

  /// Nome della traccia medaglie sui completamenti totali.
  ///
  /// In it, this message translates to:
  /// **'Completamenti'**
  String get medalTrackTotal;

  /// Nome della traccia medaglie sul livello dell'eroe.
  ///
  /// In it, this message translates to:
  /// **'Livello'**
  String get medalTrackLevel;

  /// Nome della traccia medaglie sulle reward riscattate.
  ///
  /// In it, this message translates to:
  /// **'Ricompense'**
  String get medalTrackReward;

  /// Valore corrente della traccia streak, con unità.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, one{{count} giorno} other{{count} giorni}}'**
  String medalValueStreak(int count);

  /// Valore corrente della traccia completamenti, con unità.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, one{{count} totale} other{{count} totali}}'**
  String medalValueTotal(int count);

  /// Valore corrente della traccia livello, con unità.
  ///
  /// In it, this message translates to:
  /// **'Liv. {count}'**
  String medalValueLevel(int count);

  /// Valore corrente della traccia ricompense, con unità.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, one{{count} riscattata} other{{count} riscattate}}'**
  String medalValueReward(int count);

  /// Quanto manca al prossimo tier della traccia streak.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, one{Manca {count} giorno} other{Mancano {count} giorni}}'**
  String medalRemainingStreak(int count);

  /// Quanto manca al prossimo tier della traccia completamenti.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, one{Manca {count} completamento} other{Mancano {count} completamenti}}'**
  String medalRemainingTotal(int count);

  /// Quanto manca al prossimo tier della traccia livello.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, one{Manca {count} livello} other{Mancano {count} livelli}}'**
  String medalRemainingLevel(int count);

  /// Quanto manca al prossimo tier della traccia ricompense.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, one{Manca {count} riscatto} other{Mancano {count} riscatti}}'**
  String medalRemainingReward(int count);

  /// Testo della traccia medaglie quando l'oro è stato ottenuto.
  ///
  /// In it, this message translates to:
  /// **'Traguardo massimo raggiunto'**
  String get medalMaxReached;

  /// Segnaposto della striscia medaglie quando una traccia non ha ancora nessun tier.
  ///
  /// In it, this message translates to:
  /// **'—'**
  String get medalNone;

  /// Etichetta di una traccia medaglie senza ancora nessun tier, per l'accessibilità.
  ///
  /// In it, this message translates to:
  /// **'bloccata'**
  String get medalStateLocked;

  /// Titolo della striscia delle medaglie.
  ///
  /// In it, this message translates to:
  /// **'Medaglie'**
  String get medalsTitle;

  /// Link della striscia delle medaglie verso l'elenco completo.
  ///
  /// In it, this message translates to:
  /// **'Vedi tutte →'**
  String get medalsSeeAll;

  /// Nome dell'accento Terracotta nel selettore del Profilo.
  ///
  /// In it, this message translates to:
  /// **'Terra'**
  String get accentTerracotta;

  /// Nome dell'accento Ambra nel selettore del Profilo.
  ///
  /// In it, this message translates to:
  /// **'Ambra'**
  String get accentAmber;

  /// Nome dell'accento Salvia nel selettore del Profilo.
  ///
  /// In it, this message translates to:
  /// **'Salvia'**
  String get accentSage;

  /// Nome dell'accento Ardesia nel selettore del Profilo.
  ///
  /// In it, this message translates to:
  /// **'Ardesia'**
  String get accentSlate;

  /// Nome dell'accento Rosa nel selettore del Profilo.
  ///
  /// In it, this message translates to:
  /// **'Rosa'**
  String get accentRose;

  /// Titolo della schermata Profilo.
  ///
  /// In it, this message translates to:
  /// **'Profilo'**
  String get profileTitle;

  /// Riga sotto il nome nel Profilo: EXP del livello corrente e quanti ne mancano al prossimo.
  ///
  /// In it, this message translates to:
  /// **'{exp} / {total} EXP · {missing} al livello {next}'**
  String profileExpLine(int exp, int total, int missing, int next);

  /// Etichetta della StatCard con tutti i completamenti mai fatti.
  ///
  /// In it, this message translates to:
  /// **'Completamenti totali'**
  String get profileStatTotal;

  /// Etichetta della StatCard con il record di streak.
  ///
  /// In it, this message translates to:
  /// **'Streak più lunga'**
  String get profileStatBestStreak;

  /// Etichetta della StatCard con il numero di habit non archiviate.
  ///
  /// In it, this message translates to:
  /// **'Habit attive'**
  String get profileStatActiveHabits;

  /// Etichetta della StatCard con il numero di medaglie ottenute (ogni tier raggiunto conta una).
  ///
  /// In it, this message translates to:
  /// **'Medaglie'**
  String get profileStatMedals;

  /// Titolo della sezione con i cinque colori d'accento.
  ///
  /// In it, this message translates to:
  /// **'Accento'**
  String get profileAccentTitle;

  /// Riga con l'interruttore del tema scuro (Profilo e Impostazioni).
  ///
  /// In it, this message translates to:
  /// **'Tema scuro'**
  String get profileThemeDark;

  /// Etichetta di accessibilità dell'ingranaggio del Profilo.
  ///
  /// In it, this message translates to:
  /// **'Apri le impostazioni'**
  String get profileOpenSettings;

  /// Titolo della schermata Impostazioni.
  ///
  /// In it, this message translates to:
  /// **'Impostazioni'**
  String get settingsTitle;

  /// Riga delle Impostazioni con lo stato della sincronizzazione cloud.
  ///
  /// In it, this message translates to:
  /// **'Sync cloud'**
  String get settingsSyncLabel;

  /// Stato della sincronizzazione cloud finché non esiste (segnaposto fino a PLU-24).
  ///
  /// In it, this message translates to:
  /// **'Non attivo'**
  String get settingsSyncOff;

  /// Riga delle Impostazioni con gli orari dei promemoria.
  ///
  /// In it, this message translates to:
  /// **'Notifiche promemoria'**
  String get settingsRemindersLabel;

  /// Titolo della sezione Crediti nelle Impostazioni.
  ///
  /// In it, this message translates to:
  /// **'Crediti'**
  String get creditsTitle;

  /// Attribuzione richiesta dalla licenza CC BY 4.0 delle icone Streamline.
  ///
  /// In it, this message translates to:
  /// **'Icone: Streamline (https://github.com/webalys-hq/streamline-vectors), licenza CC BY 4.0 (https://creativecommons.org/licenses/by/4.0/).'**
  String get creditsIcons;

  /// Attribuzione del font Space Mono.
  ///
  /// In it, this message translates to:
  /// **'Font: Space Mono, licenza SIL Open Font License 1.1 (https://openfontlicense.org).'**
  String get creditsFont;

  /// Riga che apre la pagina con le licenze dei pacchetti usati.
  ///
  /// In it, this message translates to:
  /// **'Licenze open source'**
  String get creditsLicenses;

  /// Registrazione: tasto per tornare al passo precedente (accessibilità).
  ///
  /// In it, this message translates to:
  /// **'Indietro'**
  String get registerBack;

  /// Registrazione: avanzamento, letto dagli screen reader.
  ///
  /// In it, this message translates to:
  /// **'Passo {step} di {total}'**
  String registerProgress(int step, int total);

  /// Registrazione, passi 1-3: pulsante per continuare.
  ///
  /// In it, this message translates to:
  /// **'Avanti'**
  String get registerNext;

  /// Registrazione, passo 4: pulsante per continuare.
  ///
  /// In it, this message translates to:
  /// **'Quasi fatto'**
  String get registerAlmostDone;

  /// Registrazione, passo 1: soprattitolo.
  ///
  /// In it, this message translates to:
  /// **'Passo 1 · Il tuo eroe'**
  String get registerNameEyebrow;

  /// Registrazione, passo 1: titolo.
  ///
  /// In it, this message translates to:
  /// **'Come ti chiami, eroe?'**
  String get registerNameTitle;

  /// Registrazione, passo 1: descrizione.
  ///
  /// In it, this message translates to:
  /// **'Il nome con cui salirai di livello. Facoltativo.'**
  String get registerNameBody;

  /// Registrazione, passo 1: etichetta di accessibilità del campo nome.
  ///
  /// In it, this message translates to:
  /// **'Nome eroe'**
  String get registerNameLabel;

  /// Registrazione, passo 1: segnaposto del campo nome.
  ///
  /// In it, this message translates to:
  /// **'Il tuo nome eroe'**
  String get registerNameHint;

  /// Registrazione, passo 2: soprattitolo.
  ///
  /// In it, this message translates to:
  /// **'Passo 2 · Aspetto'**
  String get registerLookEyebrow;

  /// Registrazione, passo 2: titolo.
  ///
  /// In it, this message translates to:
  /// **'Dai un volto al tuo eroe'**
  String get registerLookTitle;

  /// Registrazione, passo 2: descrizione.
  ///
  /// In it, this message translates to:
  /// **'Iniziale o icona, e il colore del personaggio.'**
  String get registerLookBody;

  /// Registrazione, passo 3: soprattitolo.
  ///
  /// In it, this message translates to:
  /// **'Passo 3 · Classe'**
  String get registerClassEyebrow;

  /// Registrazione, passo 3: titolo.
  ///
  /// In it, this message translates to:
  /// **'Scegli la tua classe'**
  String get registerClassTitle;

  /// Registrazione, passo 3: descrizione.
  ///
  /// In it, this message translates to:
  /// **'Definisce lo stile e suggerisce le prime habit.'**
  String get registerClassBody;

  /// Registrazione, passo 4: soprattitolo.
  ///
  /// In it, this message translates to:
  /// **'Passo 4 · Prime imprese'**
  String get registerHabitsEyebrow;

  /// Registrazione, passo 4: titolo.
  ///
  /// In it, this message translates to:
  /// **'Le tue prime habit'**
  String get registerHabitsTitle;

  /// Registrazione, passo 4: descrizione.
  ///
  /// In it, this message translates to:
  /// **'Attiva quelle che vuoi iniziare oggi.'**
  String get registerHabitsBody;

  /// Registrazione, passo 5: soprattitolo.
  ///
  /// In it, this message translates to:
  /// **'Passo 5 · Account'**
  String get registerAccountEyebrow;

  /// Registrazione, passo 5: titolo.
  ///
  /// In it, this message translates to:
  /// **'Salva i tuoi progressi'**
  String get registerAccountTitle;

  /// Registrazione, passo 5: descrizione.
  ///
  /// In it, this message translates to:
  /// **'Per ora i progressi restano su questo telefono. Potrai creare un account più avanti.'**
  String get registerAccountBody;

  /// Registrazione, passo 5: crea l'eroe senza account.
  ///
  /// In it, this message translates to:
  /// **'Salta per ora'**
  String get registerSkip;

  /// Registrazione, passo 5: salvataggio dell'eroe fallito.
  ///
  /// In it, this message translates to:
  /// **'Non è stato possibile salvare. Riprova.'**
  String get registerSaveError;

  /// Registrazione, passo 4: quante habit sono scelte.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{1 selezionata} other{{count} selezionate}}'**
  String registerSelectedCount(int count);

  /// Catalogo delle prime habit: allenamento.
  ///
  /// In it, this message translates to:
  /// **'Allenamento'**
  String get starterHabitWorkout;

  /// Catalogo delle prime habit: lettura.
  ///
  /// In it, this message translates to:
  /// **'Lettura 20 min'**
  String get starterHabitReading;

  /// Catalogo delle prime habit: meditazione.
  ///
  /// In it, this message translates to:
  /// **'Meditazione'**
  String get starterHabitMeditation;

  /// Catalogo delle prime habit: progetto creativo.
  ///
  /// In it, this message translates to:
  /// **'Progetto creativo'**
  String get starterHabitCreative;

  /// Catalogo delle prime habit: corsa.
  ///
  /// In it, this message translates to:
  /// **'Corsa'**
  String get starterHabitRun;

  /// Catalogo delle prime habit: acqua.
  ///
  /// In it, this message translates to:
  /// **'Bere acqua'**
  String get starterHabitWater;

  /// Catalogo delle prime habit: studio.
  ///
  /// In it, this message translates to:
  /// **'Studio 30 min'**
  String get starterHabitStudy;

  /// Catalogo delle prime habit: sonno.
  ///
  /// In it, this message translates to:
  /// **'Dormire presto'**
  String get starterHabitSleep;

  /// Registrazione, passo 2: l'avatar mostra l'iniziale.
  ///
  /// In it, this message translates to:
  /// **'Iniziale'**
  String get registerAvatarInitial;

  /// Registrazione, passo 2: l'avatar mostra un'icona.
  ///
  /// In it, this message translates to:
  /// **'Icona'**
  String get registerAvatarIcon;

  /// Nome della classe guerriero.
  ///
  /// In it, this message translates to:
  /// **'Guerriero'**
  String get heroClassWarrior;

  /// Nome della classe studioso.
  ///
  /// In it, this message translates to:
  /// **'Studioso'**
  String get heroClassScholar;

  /// Nome della classe monaco.
  ///
  /// In it, this message translates to:
  /// **'Monaco'**
  String get heroClassMonk;

  /// Nome della classe creatore.
  ///
  /// In it, this message translates to:
  /// **'Creatore'**
  String get heroClassCreator;

  /// Nome della classe esploratore.
  ///
  /// In it, this message translates to:
  /// **'Esploratore'**
  String get heroClassExplorer;

  /// Descrizione breve della classe guerriero.
  ///
  /// In it, this message translates to:
  /// **'Forza & fitness'**
  String get heroClassWarriorTagline;

  /// Descrizione breve della classe studioso.
  ///
  /// In it, this message translates to:
  /// **'Mente & apprendimento'**
  String get heroClassScholarTagline;

  /// Descrizione breve della classe monaco.
  ///
  /// In it, this message translates to:
  /// **'Equilibrio & mindfulness'**
  String get heroClassMonkTagline;

  /// Descrizione breve della classe creatore.
  ///
  /// In it, this message translates to:
  /// **'Creatività & progetti'**
  String get heroClassCreatorTagline;

  /// Descrizione breve della classe esploratore.
  ///
  /// In it, this message translates to:
  /// **'Energia & avventura'**
  String get heroClassExplorerTagline;

  /// Onboarding dopo la registrazione: intestazione.
  ///
  /// In it, this message translates to:
  /// **'Come funziona'**
  String get onboardingHeader;

  /// Onboarding: card corrente sul totale.
  ///
  /// In it, this message translates to:
  /// **'{position} / {total}'**
  String onboardingPosition(int position, int total);

  /// Onboarding, card 1: titolo.
  ///
  /// In it, this message translates to:
  /// **'Completa le tue habit'**
  String get onboardingCompleteTitle;

  /// Onboarding, card 1: testo.
  ///
  /// In it, this message translates to:
  /// **'Ogni habit che spunti vale un’EXP fissa in base alla difficoltà.'**
  String get onboardingCompleteBody;

  /// Onboarding, card 2: titolo.
  ///
  /// In it, this message translates to:
  /// **'Accumula EXP e sali di livello'**
  String get onboardingExpTitle;

  /// Onboarding, card 2: testo.
  ///
  /// In it, this message translates to:
  /// **'L’EXP riempie la tua barra. Più habit completi, più veloce cresci.'**
  String get onboardingExpBody;

  /// Onboarding, card 3: titolo.
  ///
  /// In it, this message translates to:
  /// **'Ogni livello ti dà reward points'**
  String get onboardingPointsTitle;

  /// Onboarding, card 3: testo.
  ///
  /// In it, this message translates to:
  /// **'A ogni level up ricevi punti. È l’unica valuta del gioco.'**
  String get onboardingPointsBody;

  /// Onboarding, card 4: titolo.
  ///
  /// In it, this message translates to:
  /// **'Sblocca i premi che vuoi tu'**
  String get onboardingRewardsTitle;

  /// Onboarding, card 4: testo.
  ///
  /// In it, this message translates to:
  /// **'Spendi i punti sulle ricompense reali che crei tu. Poi il ciclo ricomincia.'**
  String get onboardingRewardsBody;

  /// Onboarding: pulsante dell'ultima card.
  ///
  /// In it, this message translates to:
  /// **'Inizia ora'**
  String get onboardingStart;

  /// Onboarding: chiude senza leggere il resto.
  ///
  /// In it, this message translates to:
  /// **'Salta'**
  String get onboardingSkip;

  /// Title of the morning reminder notification
  ///
  /// In it, this message translates to:
  /// **'La missione di oggi ti aspetta'**
  String get reminderMorningTitle;

  /// Body of the morning reminder notification
  ///
  /// In it, this message translates to:
  /// **'Apri LevelUp e scegli da quale habit partire.'**
  String get reminderMorningBody;

  /// Title of the evening reminder notification
  ///
  /// In it, this message translates to:
  /// **'Missione di oggi ancora aperta'**
  String get reminderEveningTitle;

  /// Body of the evening reminder notification
  ///
  /// In it, this message translates to:
  /// **'C’è ancora tempo: completa le habit rimaste e guadagna EXP.'**
  String get reminderEveningBody;

  /// Name of the Android notification channel of the reminders
  ///
  /// In it, this message translates to:
  /// **'Promemoria giornalieri'**
  String get reminderChannelName;

  /// Note in the settings when reminders are wanted but the system blocks notifications
  ///
  /// In it, this message translates to:
  /// **'Le notifiche di LevelUp sono bloccate. Attivale nelle impostazioni del telefono.'**
  String get reminderDenied;

  /// Button that opens the notification settings of the system
  ///
  /// In it, this message translates to:
  /// **'Apri le impostazioni del telefono'**
  String get reminderOpenSettings;

  /// Shown in the settings when the reminder switch cannot be saved
  ///
  /// In it, this message translates to:
  /// **'Non è stato possibile salvare. Riprova.'**
  String get reminderSaveError;

  /// Question of the dialog after the onboarding
  ///
  /// In it, this message translates to:
  /// **'Vuoi un promemoria mattina e sera?'**
  String get reminderInviteTitle;

  /// Accepts the reminders
  ///
  /// In it, this message translates to:
  /// **'Attiva'**
  String get reminderInviteAccept;

  /// Declines the reminders for now
  ///
  /// In it, this message translates to:
  /// **'Non ora'**
  String get reminderInviteLater;

  /// Button under the blocked notifications note that gives the reminders up
  ///
  /// In it, this message translates to:
  /// **'Disattiva i promemoria'**
  String get reminderTurnOff;

  /// Label of the language choice in Settings
  ///
  /// In it, this message translates to:
  /// **'Lingua'**
  String get settingsLanguageLabel;

  /// Follow the language of the device
  ///
  /// In it, this message translates to:
  /// **'Dispositivo'**
  String get languageDevice;

  /// Italian, in Italian
  ///
  /// In it, this message translates to:
  /// **'Italiano'**
  String get languageItalian;

  /// English, in English
  ///
  /// In it, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// Title of the toast of a failed save
  ///
  /// In it, this message translates to:
  /// **'Non è andata'**
  String get errorToastTitle;

  /// Toast: the habit could not be completed
  ///
  /// In it, this message translates to:
  /// **'Habit non completata. Riprova.'**
  String get errorToastCompletion;

  /// Toast: the reward could not be redeemed
  ///
  /// In it, this message translates to:
  /// **'Reward non riscattata. Riprova.'**
  String get errorToastRedeem;

  /// Toast when a habit could not be archived.
  ///
  /// In it, this message translates to:
  /// **'La habit non è stata archiviata. Riprova.'**
  String get errorToastArchive;

  /// Toast when a habit could not be restored.
  ///
  /// In it, this message translates to:
  /// **'La habit non è stata ripristinata. Riprova.'**
  String get errorToastRestore;

  /// Name of an icon, read by screen readers.
  ///
  /// In it, this message translates to:
  /// **'{icon, select, gym{Palestra} book{Libro} code{Codice} yoga{Yoga} run{Corsa} candy{Dolci} water{Acqua} leaf{Foglia} sleep{Sonno} pencil{Matita} paint{Pittura} wallet{Portafoglio} phone{Telefono} target{Bersaglio} star{Stella} crown{Corona} rocket{Razzo} moon{Luna} trophy{Trofeo} medal{Medaglia} list{Elenco} lock{Lucchetto} other{Icona}}'**
  String iconName(String icon);

  /// Toast when the habit form could not save.
  ///
  /// In it, this message translates to:
  /// **'La habit non è stata salvata. Riprova.'**
  String get errorToastHabitSave;

  /// Title of the screen shown when the app cannot start
  ///
  /// In it, this message translates to:
  /// **'L\'app non si è avviata'**
  String get startupErrorTitle;

  /// Body of the screen shown when the app cannot start
  ///
  /// In it, this message translates to:
  /// **'I tuoi dati non sono stati cancellati. Riprova.'**
  String get startupErrorMessage;

  /// Button that tries to start the app again
  ///
  /// In it, this message translates to:
  /// **'Riprova'**
  String get startupErrorRetry;

  /// Shown in place of the Profile when the hero cannot be read
  ///
  /// In it, this message translates to:
  /// **'Profilo non disponibile.'**
  String get profileUnavailable;

  /// Settings row that opens the name and avatar form
  ///
  /// In it, this message translates to:
  /// **'Nome e avatar'**
  String get settingsProfileLabel;

  /// Title of the name and avatar form
  ///
  /// In it, this message translates to:
  /// **'Nome e avatar'**
  String get profileEditTitle;

  /// Shown when the name and avatar cannot be saved
  ///
  /// In it, this message translates to:
  /// **'Non è stato possibile salvare. Riprova.'**
  String get profileEditSaveError;

  /// Read by screen readers for a day of the completions chart
  ///
  /// In it, this message translates to:
  /// **'{count, plural, =1{1 completamento} other{{count} completamenti}}'**
  String missionChartDayCompletions(int count);

  /// Read by screen readers for a day of the EXP chart
  ///
  /// In it, this message translates to:
  /// **'{count} EXP'**
  String missionChartDayExp(int count);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'it'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'it':
      return AppLocalizationsIt();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
