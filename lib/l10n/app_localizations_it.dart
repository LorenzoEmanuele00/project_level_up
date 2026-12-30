// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class AppLocalizationsIt extends AppLocalizations {
  AppLocalizationsIt([String locale = 'it']) : super(locale);

  @override
  String get appTitle => 'LevelUp';

  @override
  String habitExpGain(int exp) {
    final intl.NumberFormat expNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String expString = expNumberFormat.format(exp);

    return '+$expString EXP';
  }

  @override
  String habitCheckComplete(String name) {
    return 'Completa $name';
  }

  @override
  String habitCheckDone(String name) {
    return '$name completata';
  }

  @override
  String homeGreetingMorning(String name) {
    return 'Buongiorno, $name';
  }

  @override
  String homeGreetingAfternoon(String name) {
    return 'Buon pomeriggio, $name';
  }

  @override
  String homeGreetingEvening(String name) {
    return 'Buonasera, $name';
  }

  @override
  String get heroFallbackName => 'Eroe';

  @override
  String heroMissionProgress(int done, int due, int exp) {
    final intl.NumberFormat expNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String expString = expNumberFormat.format(exp);

    return '$done/$due completate · +$expString EXP rimasti';
  }

  @override
  String get statDone => 'Fatte';

  @override
  String get statExp => 'EXP';

  @override
  String get statStreak => 'Streak';

  @override
  String get statLevel => 'Livello';

  @override
  String get homeTodayTitle => 'Oggi';

  @override
  String get homeSeeAll => 'Vedi tutte';

  @override
  String get homeAllDone => 'Tutto fatto per oggi';

  @override
  String get homeLoadError => 'Impossibile caricare le habit';

  @override
  String get homeOpenProfile => 'Apri il profilo';

  @override
  String homeOpenRewards(int points) {
    final intl.NumberFormat pointsNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String pointsString = pointsNumberFormat.format(points);

    return 'Reward points: $pointsString. Apri il Reward Shop';
  }

  @override
  String get homeOpenMission => 'Apri la missione di oggi';

  @override
  String get sheetClose => 'Chiudi';

  @override
  String get missionTitle => 'Missione di oggi';

  @override
  String missionRingCount(int done, int due) {
    final intl.NumberFormat doneNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String doneString = doneNumberFormat.format(done);
    final intl.NumberFormat dueNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String dueString = dueNumberFormat.format(due);

    return '$doneString di $dueString';
  }

  @override
  String get missionCompleted => 'Missione completata';

  @override
  String get missionLoadError => 'Impossibile caricare le statistiche';

  @override
  String get missionStatExpToday => 'EXP oggi';

  @override
  String get missionStatBestStreak => 'Streak più lunga';

  @override
  String get missionStatLast7Days => 'Completate 7 giorni';

  @override
  String get missionStatWeeklyRate => 'Tasso settimanale';

  @override
  String get missionChartCompletions => 'Completate questa settimana';

  @override
  String get missionChartExp => 'EXP questa settimana';

  @override
  String get missionConsistencyTitle => 'Costanza per habit';

  @override
  String get missionConsistencyDoneToday => 'Completata oggi';

  @override
  String get overlayExpTitle => 'Habit completata';

  @override
  String overlayExpProgress(int level, int exp, int total) {
    final intl.NumberFormat expNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String expString = expNumberFormat.format(exp);
    final intl.NumberFormat totalNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String totalString = totalNumberFormat.format(total);

    return 'Livello $level · $expString/$totalString EXP';
  }

  @override
  String get overlayContinue => 'Continua';

  @override
  String get overlayDismiss => 'Chiudi';

  @override
  String get overlayLevelUpOverline => 'Level Up';

  @override
  String get overlayLevelLabel => 'Livello';

  @override
  String get overlayLevelUpTitle => 'Sei salito di livello!';

  @override
  String overlayLevelUpPoints(int points) {
    final intl.NumberFormat pointsNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String pointsString = pointsNumberFormat.format(points);

    return '+$pointsString Reward Points';
  }

  @override
  String overlayLevelUpBalance(int points) {
    final intl.NumberFormat pointsNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String pointsString = pointsNumberFormat.format(points);

    return 'Ora hai $pointsString punti. Spendili per sbloccare i premi che ti sei meritato.';
  }

  @override
  String get overlayGoToRewards => 'Vai al Reward Shop';

  @override
  String get overlayLater => 'Continua più tardi';

  @override
  String get habitFrequencyDaily => 'Ogni giorno';

  @override
  String get habitFrequencyX5 => '5x/sett';

  @override
  String get habitFrequencyX3 => '3x/sett';

  @override
  String get habitFrequencyX2 => '2x/sett';

  @override
  String get habitDifficultyEasy => 'Facile';

  @override
  String get habitDifficultyMedium => 'Media';

  @override
  String get habitDifficultyHard => 'Difficile';

  @override
  String habitDetailSubtitle(String frequency, String difficulty) {
    return '$frequency · $difficulty';
  }

  @override
  String get habitDetailStatExp => 'EXP per volta';

  @override
  String get habitDetailStatStreak => 'Streak';

  @override
  String get habitDetailStatTotal => 'Totali';

  @override
  String get habitDetailComplete => 'Completa ora';

  @override
  String get habitDetailCompleted => 'Già completata oggi';

  @override
  String get habitDetailEdit => 'Modifica';

  @override
  String get habitDetailArchive => 'Archivia';

  @override
  String get habitRestore => 'Ripristina';

  @override
  String get allHabitsTitle => 'Tutte le habit';

  @override
  String get allHabitsAdd => 'Nuova habit';

  @override
  String get allHabitsShowArchived => 'Mostra archiviate';

  @override
  String get allHabitsEmpty => 'Nessuna habit';

  @override
  String get allHabitsArchivedTag => 'Archiviata';

  @override
  String get allHabitsLoadError => 'Impossibile caricare le habit';

  @override
  String get habitFormTitleNew => 'Nuova habit';

  @override
  String get habitFormTitleEdit => 'Modifica habit';

  @override
  String get habitFormCancel => 'Annulla';

  @override
  String get habitFormSave => 'Salva';

  @override
  String get habitFormNameLabel => 'NOME HABIT';

  @override
  String get habitFormNameHint => 'Es. Allenamento in palestra';

  @override
  String get habitFormColorLabel => 'COLORE';

  @override
  String get habitFormIconLabel => 'ICONA';

  @override
  String get habitFormDifficultyLabel => 'DIFFICOLTÀ';

  @override
  String get habitFormFrequencyLabel => 'FREQUENZA';

  @override
  String habitFormIconOption(int position, int total) {
    return 'Icona $position di $total';
  }

  @override
  String habitFormExpValue(int exp) {
    final intl.NumberFormat expNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String expString = expNumberFormat.format(exp);

    return '+$expString';
  }

  @override
  String get habitFormExpNote =>
      'L\'EXP è fissa per difficoltà. I reward points arrivano solo al level up.';

  @override
  String get habitFormFrequencyNote =>
      'La nuova frequenza vale anche per la settimana in corso.';

  @override
  String get formDiscardTitle => 'Scartare le modifiche?';

  @override
  String get formDiscardBody => 'Quello che hai cambiato non verrà salvato.';

  @override
  String get formDiscardConfirm => 'Scarta';

  @override
  String get formDiscardKeep => 'Continua a modificare';

  @override
  String get habitFormNotFound => 'Questa habit non esiste più.';

  @override
  String get habitFormLoadError => 'Impossibile caricare la habit.';

  @override
  String get habitHueRed => 'Accento';

  @override
  String get habitHueBlue => 'Blu';

  @override
  String get habitHueTeal => 'Teal';

  @override
  String get habitHueGreen => 'Verde';

  @override
  String get habitHueGold => 'Oro';

  @override
  String get habitDifficultyHintEasy => 'Gesti quotidiani leggeri';

  @override
  String get habitDifficultyHintMedium => 'Un po’ di impegno';

  @override
  String get habitDifficultyHintHard => 'Sforzo reale e costante';

  @override
  String get rewardShopTitle => 'Reward Shop';

  @override
  String get rewardShopAdd => 'Nuova reward';

  @override
  String get rewardShopTabAvailable => 'Disponibili';

  @override
  String get rewardShopTabUnlocked => 'Sbloccate';

  @override
  String get rewardShopBalance => 'Punti disponibili';

  @override
  String get rewardShopLoadError => 'Impossibile caricare le reward';

  @override
  String get rewardShopEmptyTitle => 'Nessuna reward ancora';

  @override
  String get rewardShopEmptyBody => 'Crea il primo premio che vuoi meritarti';

  @override
  String get rewardShopEmptyCta => 'Crea reward';

  @override
  String get rewardShopUnlockedEmptyTitle => 'Nessuna reward sbloccata';

  @override
  String get rewardShopUnlockedEmptyBody =>
      'Le reward che sblocchi compaiono qui';

  @override
  String get rewardTierSmall => 'Piccola';

  @override
  String get rewardTierMedium => 'Media';

  @override
  String get rewardTierLarge => 'Grande';

  @override
  String get rewardCardPointsUnit => 'punti';

  @override
  String get rewardFormTitleNew => 'Nuova reward';

  @override
  String get rewardFormTitleEdit => 'Modifica reward';

  @override
  String get rewardFormCancel => 'Annulla';

  @override
  String get rewardFormSave => 'Salva';

  @override
  String get rewardFormNameLabel => 'NOME REWARD';

  @override
  String get rewardFormNameHint => 'Es. Cena fuori';

  @override
  String get rewardFormNoteLabel => 'NOTA (FACOLTATIVA)';

  @override
  String get rewardFormNoteHint => 'Es. Il ristorante che voglio provare';

  @override
  String get rewardFormTierLabel => 'RARITÀ';

  @override
  String rewardFormTierCost(int cost) {
    final intl.NumberFormat costNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String costString = costNumberFormat.format(cost);

    return '$costString punti';
  }

  @override
  String rewardFormLevelsNote(int levels, int points) {
    final intl.NumberFormat levelsNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String levelsString = levelsNumberFormat.format(levels);
    final intl.NumberFormat pointsNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String pointsString = pointsNumberFormat.format(points);

    return '≈ $levelsString level up per sbloccarla. Guadagni $pointsString punti a ogni livello.';
  }

  @override
  String get rewardFormDelete => 'Elimina reward';

  @override
  String get rewardFormDeleteTitle => 'Eliminare questa reward?';

  @override
  String get rewardFormDeleteBody =>
      'Sparirà dallo Shop. L\'azione non si può annullare.';

  @override
  String get rewardFormDeleteKeep => 'Tienila';

  @override
  String get rewardFormDeleteConfirm => 'Elimina';

  @override
  String get rewardFormNotFound => 'Questa reward non esiste più.';

  @override
  String get rewardFormActionError => 'Operazione non riuscita. Riprova.';

  @override
  String get rewardFormLoadError => 'Impossibile caricare la reward.';

  @override
  String rewardCardUnlock(int cost) {
    final intl.NumberFormat costNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String costString = costNumberFormat.format(cost);

    return 'Sblocca · $costString punti';
  }

  @override
  String rewardCardLocked(int cost) {
    final intl.NumberFormat costNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String costString = costNumberFormat.format(cost);

    return 'Servono $costString punti';
  }

  @override
  String redeemedRowMeta(String date, int level) {
    final intl.NumberFormat levelNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String levelString = levelNumberFormat.format(level);

    return '$date · Liv. $levelString';
  }

  @override
  String redeemedRowCost(int cost) {
    final intl.NumberFormat costNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String costString = costNumberFormat.format(cost);

    return '−$costString';
  }

  @override
  String get rewardUnlockedOverline => 'Reward sbloccata';

  @override
  String get rewardUnlockedBody =>
      'Te la sei guadagnata. Ora vai e goditela davvero.';

  @override
  String get rewardUnlockedCta => 'Fantastico';

  @override
  String get insufficientPointsTitle => 'Punti insufficienti';

  @override
  String insufficientPointsBody(int missing) {
    final intl.NumberFormat missingNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String missingString = missingNumberFormat.format(missing);

    return 'Ti mancano ancora $missingString punti. Completa qualche habit e sali di livello.';
  }

  @override
  String get medalTierBronze => 'Bronzo';

  @override
  String get medalTierSilver => 'Argento';

  @override
  String get medalTierGold => 'Oro';

  @override
  String get medalTrackStreak => 'Streak';

  @override
  String get medalTrackTotal => 'Completamenti';

  @override
  String get medalTrackLevel => 'Livello';

  @override
  String get medalTrackReward => 'Ricompense';

  @override
  String medalValueStreak(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString giorni',
      one: '$countString giorno',
    );
    return '$_temp0';
  }

  @override
  String medalValueTotal(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString totali',
      one: '$countString totale',
    );
    return '$_temp0';
  }

  @override
  String medalValueLevel(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'Liv. $countString';
  }

  @override
  String medalValueReward(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString riscattate',
      one: '$countString riscattata',
    );
    return '$_temp0';
  }

  @override
  String medalRemainingStreak(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Mancano $countString giorni',
      one: 'Manca $countString giorno',
    );
    return '$_temp0';
  }

  @override
  String medalRemainingTotal(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Mancano $countString completamenti',
      one: 'Manca $countString completamento',
    );
    return '$_temp0';
  }

  @override
  String medalRemainingLevel(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Mancano $countString livelli',
      one: 'Manca $countString livello',
    );
    return '$_temp0';
  }

  @override
  String medalRemainingReward(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Mancano $countString riscatti',
      one: 'Manca $countString riscatto',
    );
    return '$_temp0';
  }

  @override
  String get medalMaxReached => 'Traguardo massimo raggiunto';

  @override
  String get medalNone => '—';

  @override
  String get medalStateLocked => 'bloccata';

  @override
  String get medalsTitle => 'Medaglie';

  @override
  String get medalsSeeAll => 'Vedi tutte →';

  @override
  String get accentTerracotta => 'Terra';

  @override
  String get accentAmber => 'Ambra';

  @override
  String get accentSage => 'Salvia';

  @override
  String get accentSlate => 'Ardesia';

  @override
  String get accentRose => 'Rosa';

  @override
  String get profileTitle => 'Profilo';

  @override
  String profileExpLine(int exp, int total, int missing, int next) {
    return '$exp / $total EXP · $missing al livello $next';
  }

  @override
  String get profileStatTotal => 'Completamenti totali';

  @override
  String get profileStatBestStreak => 'Streak più lunga';

  @override
  String get profileStatActiveHabits => 'Habit attive';

  @override
  String get profileStatMedals => 'Medaglie';

  @override
  String get profileAccentTitle => 'Accento';

  @override
  String get profileThemeDark => 'Tema scuro';

  @override
  String get profileOpenSettings => 'Apri le impostazioni';

  @override
  String get settingsTitle => 'Impostazioni';

  @override
  String get settingsSyncLabel => 'Sync cloud';

  @override
  String get settingsSyncOff => 'Non attivo';

  @override
  String get settingsRemindersLabel => 'Notifiche promemoria';

  @override
  String get creditsTitle => 'Crediti';

  @override
  String get creditsIcons =>
      'Icone: Streamline (https://github.com/webalys-hq/streamline-vectors), licenza CC BY 4.0 (https://creativecommons.org/licenses/by/4.0/).';

  @override
  String get creditsFont =>
      'Font: Space Mono, licenza SIL Open Font License 1.1 (https://openfontlicense.org).';

  @override
  String get creditsLicenses => 'Licenze open source';

  @override
  String get registerBack => 'Indietro';

  @override
  String registerProgress(int step, int total) {
    return 'Passo $step di $total';
  }

  @override
  String get registerNext => 'Avanti';

  @override
  String get registerAlmostDone => 'Quasi fatto';

  @override
  String get registerNameEyebrow => 'Passo 1 · Il tuo eroe';

  @override
  String get registerNameTitle => 'Come ti chiami, eroe?';

  @override
  String get registerNameBody =>
      'Il nome con cui salirai di livello. Facoltativo.';

  @override
  String get registerNameLabel => 'Nome eroe';

  @override
  String get registerNameHint => 'Il tuo nome eroe';

  @override
  String get registerLookEyebrow => 'Passo 2 · Aspetto';

  @override
  String get registerLookTitle => 'Dai un volto al tuo eroe';

  @override
  String get registerLookBody =>
      'Iniziale o icona, e il colore del personaggio.';

  @override
  String get registerClassEyebrow => 'Passo 3 · Classe';

  @override
  String get registerClassTitle => 'Scegli la tua classe';

  @override
  String get registerClassBody =>
      'Definisce lo stile e suggerisce le prime habit.';

  @override
  String get registerHabitsEyebrow => 'Passo 4 · Prime imprese';

  @override
  String get registerHabitsTitle => 'Le tue prime habit';

  @override
  String get registerHabitsBody => 'Attiva quelle che vuoi iniziare oggi.';

  @override
  String get registerAccountEyebrow => 'Passo 5 · Account';

  @override
  String get registerAccountTitle => 'Salva i tuoi progressi';

  @override
  String get registerAccountBody =>
      'Per ora i progressi restano su questo telefono. Potrai creare un account più avanti.';

  @override
  String get registerSkip => 'Salta per ora';

  @override
  String get registerSaveError => 'Non è stato possibile salvare. Riprova.';

  @override
  String registerSelectedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count selezionate',
      one: '1 selezionata',
    );
    return '$_temp0';
  }

  @override
  String get starterHabitWorkout => 'Allenamento';

  @override
  String get starterHabitReading => 'Lettura 20 min';

  @override
  String get starterHabitMeditation => 'Meditazione';

  @override
  String get starterHabitCreative => 'Progetto creativo';

  @override
  String get starterHabitRun => 'Corsa';

  @override
  String get starterHabitWater => 'Bere acqua';

  @override
  String get starterHabitStudy => 'Studio 30 min';

  @override
  String get starterHabitSleep => 'Dormire presto';

  @override
  String get registerAvatarInitial => 'Iniziale';

  @override
  String get registerAvatarIcon => 'Icona';

  @override
  String get heroClassWarrior => 'Guerriero';

  @override
  String get heroClassScholar => 'Studioso';

  @override
  String get heroClassMonk => 'Monaco';

  @override
  String get heroClassCreator => 'Creatore';

  @override
  String get heroClassExplorer => 'Esploratore';

  @override
  String get heroClassWarriorTagline => 'Forza & fitness';

  @override
  String get heroClassScholarTagline => 'Mente & apprendimento';

  @override
  String get heroClassMonkTagline => 'Equilibrio & mindfulness';

  @override
  String get heroClassCreatorTagline => 'Creatività & progetti';

  @override
  String get heroClassExplorerTagline => 'Energia & avventura';

  @override
  String get onboardingHeader => 'Come funziona';

  @override
  String onboardingPosition(int position, int total) {
    return '$position / $total';
  }

  @override
  String get onboardingCompleteTitle => 'Completa le tue habit';

  @override
  String get onboardingCompleteBody =>
      'Ogni habit che spunti vale un’EXP fissa in base alla difficoltà.';

  @override
  String get onboardingExpTitle => 'Accumula EXP e sali di livello';

  @override
  String get onboardingExpBody =>
      'L’EXP riempie la tua barra. Più habit completi, più veloce cresci.';

  @override
  String get onboardingPointsTitle => 'Ogni livello ti dà reward points';

  @override
  String get onboardingPointsBody =>
      'A ogni level up ricevi punti. È l’unica valuta del gioco.';

  @override
  String get onboardingRewardsTitle => 'Sblocca i premi che vuoi tu';

  @override
  String get onboardingRewardsBody =>
      'Spendi i punti sulle ricompense reali che crei tu. Poi il ciclo ricomincia.';

  @override
  String get onboardingStart => 'Inizia ora';

  @override
  String get onboardingSkip => 'Salta';

  @override
  String get reminderMorningTitle => 'La missione di oggi ti aspetta';

  @override
  String get reminderMorningBody =>
      'Apri LevelUp e scegli da quale habit partire.';

  @override
  String get reminderEveningTitle => 'Missione di oggi ancora aperta';

  @override
  String get reminderEveningBody =>
      'C’è ancora tempo: completa le habit rimaste e guadagna EXP.';

  @override
  String get reminderChannelName => 'Promemoria giornalieri';

  @override
  String get reminderDenied =>
      'Le notifiche di LevelUp sono bloccate. Attivale nelle impostazioni del telefono.';

  @override
  String get reminderOpenSettings => 'Apri le impostazioni del telefono';

  @override
  String get reminderSaveError => 'Non è stato possibile salvare. Riprova.';

  @override
  String get reminderInviteTitle => 'Vuoi un promemoria mattina e sera?';

  @override
  String get reminderInviteAccept => 'Attiva';

  @override
  String get reminderInviteLater => 'Non ora';

  @override
  String get reminderTurnOff => 'Disattiva i promemoria';

  @override
  String get settingsLanguageLabel => 'Lingua';

  @override
  String get languageDevice => 'Dispositivo';

  @override
  String get languageItalian => 'Italiano';

  @override
  String get languageEnglish => 'English';

  @override
  String get errorToastTitle => 'Non è andata';

  @override
  String get errorToastCompletion => 'Habit non completata. Riprova.';

  @override
  String get errorToastRedeem => 'Reward non riscattata. Riprova.';

  @override
  String get errorToastArchive => 'La habit non è stata archiviata. Riprova.';

  @override
  String get errorToastRestore => 'La habit non è stata ripristinata. Riprova.';

  @override
  String iconName(String icon) {
    String _temp0 = intl.Intl.selectLogic(icon, {
      'gym': 'Palestra',
      'book': 'Libro',
      'code': 'Codice',
      'yoga': 'Yoga',
      'run': 'Corsa',
      'candy': 'Dolci',
      'water': 'Acqua',
      'leaf': 'Foglia',
      'sleep': 'Sonno',
      'pencil': 'Matita',
      'paint': 'Pittura',
      'wallet': 'Portafoglio',
      'phone': 'Telefono',
      'target': 'Bersaglio',
      'star': 'Stella',
      'crown': 'Corona',
      'rocket': 'Razzo',
      'moon': 'Luna',
      'trophy': 'Trofeo',
      'medal': 'Medaglia',
      'list': 'Elenco',
      'lock': 'Lucchetto',
      'other': 'Icona',
    });
    return '$_temp0';
  }

  @override
  String get errorToastHabitSave => 'La habit non è stata salvata. Riprova.';

  @override
  String get startupErrorTitle => 'L\'app non si è avviata';

  @override
  String get startupErrorMessage =>
      'I tuoi dati non sono stati cancellati. Riprova.';

  @override
  String get startupErrorRetry => 'Riprova';

  @override
  String get profileUnavailable => 'Profilo non disponibile.';

  @override
  String get settingsProfileLabel => 'Nome e avatar';

  @override
  String get profileEditTitle => 'Nome e avatar';

  @override
  String get profileEditSaveError => 'Non è stato possibile salvare. Riprova.';

  @override
  String missionChartDayCompletions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count completamenti',
      one: '1 completamento',
    );
    return '$_temp0';
  }

  @override
  String missionChartDayExp(int count) {
    return '$count EXP';
  }
}
