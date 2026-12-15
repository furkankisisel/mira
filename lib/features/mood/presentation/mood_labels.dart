import '../../../l10n/app_localizations.dart';
import '../data/mood_models.dart';

extension MoodLevelLabel on MoodLevel {
  String label(AppLocalizations l10n) => switch (this) {
        MoodLevel.excellent => l10n.moodExcellent,
        MoodLevel.good => l10n.moodGood,
        MoodLevel.neutral => l10n.moodNeutral,
        MoodLevel.bad => l10n.moodBad,
        MoodLevel.terrible => l10n.moodTerrible,
      };
}

extension SubEmotionLabel on SubEmotion {
  String label(AppLocalizations l10n) {
    switch (this) {
      // Positives
      case SubEmotion.cheerful:
        return l10n.subEmotionCheerful;
      case SubEmotion.hopeful:
        return l10n.subEmotionHopeful;
      case SubEmotion.amazing:
        return l10n.subEmotionAmazing;
      case SubEmotion.peaceful:
        return l10n.subEmotionPeaceful;
      case SubEmotion.confident:
        return l10n.subEmotionConfident;
      case SubEmotion.happy:
        return l10n.subEmotionHappy;
      case SubEmotion.euphoric:
        return l10n.subEmotionEuphoric;
      case SubEmotion.blessed:
        return l10n.subEmotionBlessed;
      case SubEmotion.unstoppable:
        return l10n.subEmotionUnstoppable;
      case SubEmotion.enthusiastic:
        return l10n.subEmotionEnthusiastic;
      case SubEmotion.excited:
        return l10n.subEmotionExcited;
      case SubEmotion.determined:
        return l10n.subEmotionDetermined;
      case SubEmotion.proud:
        return l10n.subEmotionProud;
      case SubEmotion.calm:
        return l10n.subEmotionCalm;
      case SubEmotion.motivated:
        return l10n.subEmotionMotivated;
      case SubEmotion.grateful:
        return l10n.subEmotionGrateful;
      case SubEmotion.loving:
        return l10n.subEmotionLoving;

      // Negatives/Neutrals
      case SubEmotion.exhausted:
        return l10n.subEmotionExhausted;
      case SubEmotion.helpless:
        return l10n.subEmotionHelpless;
      case SubEmotion.hopeless:
        return l10n.subEmotionHopeless;
      case SubEmotion.hurt:
        return l10n.subEmotionHurt;
      case SubEmotion.drained:
        return l10n.subEmotionDrained;
      case SubEmotion.angry:
        return l10n.subEmotionAngry;
      case SubEmotion.sad:
        return l10n.subEmotionSad;
      case SubEmotion.anxious:
        return l10n.subEmotionAnxious;
      case SubEmotion.stressed:
        return l10n.subEmotionStressed;
      case SubEmotion.demoralized:
        return l10n.subEmotionDemoralized;
      case SubEmotion.indecisive:
        return l10n.subEmotionIndecisive;
      case SubEmotion.tired:
        return l10n.subEmotionTired;
      case SubEmotion.ordinary:
        return l10n.subEmotionOrdinary;
      case SubEmotion.empty:
        return l10n.subEmotionEmpty;
      case SubEmotion.overwhelmed:
        return l10n.subEmotionOverwhelmed;
      case SubEmotion.lonely:
        return l10n.subEmotionLonely;
      case SubEmotion.regretful:
        return l10n.subEmotionRegretful;
      case SubEmotion.insecure:
        return l10n.subEmotionInsecure;
      case SubEmotion.guilty:
        return l10n.subEmotionGuilty;
      case SubEmotion.bored:
        return l10n.subEmotionBored;
      case SubEmotion.numb:
        return l10n.subEmotionNumb;
      case SubEmotion.confused:
        return l10n.subEmotionConfused;
      case SubEmotion.distracted:
        return l10n.subEmotionDistracted;
      case SubEmotion.energetic:
        return l10n.subEmotionEnergetic;
    }
  }
}

extension ReasonLabel on ReasonCategory {
  String label(AppLocalizations l10n) {
    switch (this) {
      case ReasonCategory.health:
        return l10n.reasonHealth;
      case ReasonCategory.academic:
        return l10n.reasonAcademic;
      case ReasonCategory.work:
        return l10n.reasonWork;
      case ReasonCategory.finance:
        return l10n.reasonFinance;
      case ReasonCategory.relationship:
        return l10n.reasonRelationship;
      case ReasonCategory.social:
        return l10n.reasonSocial;
      case ReasonCategory.personalGrowth:
        return l10n.reasonPersonalGrowth;
      case ReasonCategory.weather:
        return l10n.reasonWeather;
      case ReasonCategory.other:
        return l10n.reasonOther;
    }
  }
}
