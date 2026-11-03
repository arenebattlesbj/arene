// Généré par packages/contracts depuis src/schema.ts : ne pas modifier à la main.
// Pour régénérer : pnpm --filter @arene/contracts generate
using System;
using UnityEngine;

namespace Arene.Contracts
{
    /// <summary>Valeurs possibles de Side (chaînes, comme en JSON).</summary>
    public static class Side
    {
        public const string A = "A";
        public const string B = "B";
    }

    /// <summary>Valeurs possibles de RoundWinner (chaînes, comme en JSON).</summary>
    public static class RoundWinner
    {
        public const string A = "A";
        public const string B = "B";
        public const string Draw = "DRAW";
    }

    /// <summary>Valeurs possibles de BattleStatus (chaînes, comme en JSON).</summary>
    public static class BattleStatus
    {
        public const string Draft = "DRAFT";
        public const string Scheduled = "SCHEDULED";
        public const string Preparation = "PREPARATION";
        public const string Live = "LIVE";
        public const string Ended = "ENDED";
        public const string Archived = "ARCHIVED";
        public const string Postponed = "POSTPONED";
        public const string Cancelled = "CANCELLED";
        public const string Interrupted = "INTERRUPTED";
        public const string Suspended = "SUSPENDED";
    }

    /// <summary>Valeurs possibles de RoundKind (chaînes, comme en JSON).</summary>
    public static class RoundKind
    {
        public const string Normal = "NORMAL";
        public const string Tiebreak = "TIEBREAK";
    }

    /// <summary>Valeurs possibles de Moment (chaînes, comme en JSON).</summary>
    public static class Moment
    {
        public const string CreatorsEntrance = "CREATORS_ENTRANCE";
        public const string FinalCountdown = "FINAL_COUNTDOWN";
        public const string Truth = "TRUTH";
    }

    /// <summary>Valeurs possibles de GiftTier (chaînes, comme en JSON).</summary>
    public static class GiftTier
    {
        public const string Standard = "STANDARD";
        public const string Rare = "RARE";
        public const string Legendary = "LEGENDARY";
    }

    /// <summary>Valeurs possibles de BattleReaction (chaînes, comme en JSON).</summary>
    public static class BattleReaction
    {
        public const string Fire = "FIRE";
        public const string HeartEyes = "HEART_EYES";
        public const string Clap = "CLAP";
        public const string Drum = "DRUM";
        public const string Wow = "WOW";
    }

    /// <summary>Valeurs possibles de CampColor (chaînes, comme en JSON).</summary>
    public static class CampColor
    {
        public const string Lagoon = "lagoon";
        public const string ElectricBlue = "electric_blue";
        public const string Jade = "jade";
        public const string Violet = "violet";
        public const string Rose = "rose";
        public const string Coral = "coral";
        public const string Turquoise = "turquoise";
        public const string Citron = "citron";
    }

    /// <summary>Valeurs possibles de VerdictSource (chaînes, comme en JSON).</summary>
    public static class VerdictSource
    {
        public const string Duel = "duel";
        public const string Battle = "battle";
    }

    /// <summary>En-tête commun. seq vaut 0 pour un événement éphémère ; at est l'heure du serveur (ISO 8601).</summary>
    [Serializable]
    public class ArenaEvent
    {
        public string type;
        public string battleId;
        public string sourceType;
        public string sourceId;
        public int seq;
        public string at;
    }

    /// <summary>Poids immuable annoncé avant les manches et identité figée des deux camps.</summary>
    [Serializable]
    public class BattleConfigured : ArenaEvent
    {
        public const string Type = "BATTLE_CONFIGURED";
        public bool specialEvent;
        public int publicWeightPercent;
        public int juryWeightPercent;
        public string creatorAName;
        public string creatorACampName;
        public string creatorACampColorId;
        public string creatorBName;
        public string creatorBCampName;
        public string creatorBCampColorId;
    }

    /// <summary>La bataille change de statut. Seul le serveur valide un changement de statut.</summary>
    [Serializable]
    public class BattleStatusChanged : ArenaEvent
    {
        public const string Type = "BATTLE_STATUS_CHANGED";
        public string status;
    }

    /// <summary>La régie déclenche un moment mis en scène (entrée des créateurs, compte à rebours final, moment de vérité).</summary>
    [Serializable]
    public class MomentTriggered : ArenaEvent
    {
        public const string Type = "MOMENT_TRIGGERED";
        public string moment;
    }

    /// <summary>Une manche commence. weight vaut 2 pour la manche 3 ; kind TIEBREAK pour la manche décisive en cas d'égalité.</summary>
    [Serializable]
    public class RoundStarted : ArenaEvent
    {
        public const string Type = "ROUND_STARTED";
        public int round;
        public int weight;
        public string kind;
    }

    /// <summary>Un créateur commence son passage, jusqu'à endsAt.</summary>
    [Serializable]
    public class PerformanceStarted : ArenaEvent
    {
        public const string Type = "PERFORMANCE_STARTED";
        public int round;
        public string side;
        public string endsAt;
    }

    /// <summary>La fenêtre de vote s'ouvre jusqu'à closesAt. Seule l'horloge du serveur la ferme ; le décompte reste caché.</summary>
    [Serializable]
    public class VoteOpened : ArenaEvent
    {
        public const string Type = "VOTE_OPENED";
        public int round;
        public string closesAt;
    }

    /// <summary>L'horloge du serveur ferme le vote. Tout vote reçu ensuite est refusé.</summary>
    [Serializable]
    public class VoteClosed : ArenaEvent
    {
        public const string Type = "VOTE_CLOSED";
        public int round;
    }

    /// <summary>La régie met la manche en pause (coupure d'un créateur), au plus jusqu'à resumeBy.</summary>
    [Serializable]
    public class RoundPaused : ArenaEvent
    {
        public const string Type = "ROUND_PAUSED";
        public int round;
        public string reason;
        public string resumeBy;
    }

    /// <summary>La manche reprend là où elle s'était arrêtée.</summary>
    [Serializable]
    public class RoundResumed : ArenaEvent
    {
        public const string Type = "ROUND_RESUMED";
        public int round;
    }

    /// <summary>La régie décide de rejouer la manche depuis le début.</summary>
    [Serializable]
    public class RoundReplayed : ArenaEvent
    {
        public const string Type = "ROUND_REPLAYED";
        public int round;
    }

    /// <summary>Moment de vérité : résultat de la manche (DRAW si nulle), parts et scores en entiers sur 10 000, points cumulés de la bataille.</summary>
    [Serializable]
    public class RoundRevealed : ArenaEvent
    {
        public const string Type = "ROUND_REVEALED";
        public int round;
        public string winner;
        public int publicShareA;
        public int juryShareA;
        public bool juryCounted;
        public int scoreA;
        public int scoreB;
        public int pointsA;
        public int pointsB;
    }

    /// <summary>Le public choisit un défi parmi les options préparées par la régie, jusqu'à closesAt.</summary>
    [Serializable]
    public class ChallengePollOpened : ArenaEvent
    {
        public const string Type = "CHALLENGE_POLL_OPENED";
        public string pollId;
        public string[] options;
        public string closesAt;
    }

    /// <summary>Le défi choisi par le public, selon la règle annoncée avant la bataille.</summary>
    [Serializable]
    public class ChallengeSelected : ArenaEvent
    {
        public const string Type = "CHALLENGE_SELECTED";
        public string pollId;
        public string option;
    }

    /// <summary>La tribune d'un camp franchit un palier d'énergie (25, 50, 75, 100). Le palier 100 exige assez de supporters différents (D-012).</summary>
    [Serializable]
    public class ArenaTierReached : ArenaEvent
    {
        public const string Type = "ARENA_TIER_REACHED";
        public string side;
        public int tier;
    }

    /// <summary>Un cadeau est confirmé par le serveur (paiement vérifié s'il est payant). Il fait monter l'énergie, jamais le score.</summary>
    [Serializable]
    public class GiftConfirmed : ArenaEvent
    {
        public const string Type = "GIFT_CONFIRMED";
        public string giftId;
        public string side;
        public string donorName;
        public string itemCode;
        public string giftTier;
        public int energyGain;
    }

    /// <summary>Fin de la bataille : vainqueur au score officiel (jury et vote gratuit).</summary>
    [Serializable]
    public class BattleEnded : ArenaEvent
    {
        public const string Type = "BATTLE_ENDED";
        public string winner;
        public int pointsA;
        public int pointsB;
        public bool decidedByTiebreak;
    }

    /// <summary>Coupe des supporters : le camp qui a produit le plus d'énergie sur la bataille (D-012).</summary>
    [Serializable]
    public class SupportersCupAwarded : ArenaEvent
    {
        public const string Type = "SUPPORTERS_CUP_AWARDED";
        public string side;
        public int energyA;
        public int energyB;
    }

    /// <summary>Le gage du perdant, choisi par le public dans la liste validée par la régie (D-013).</summary>
    [Serializable]
    public class GageSelected : ArenaEvent
    {
        public const string Type = "GAGE_SELECTED";
        public string label;
    }

    /// <summary>La modération coupe le direct d'un créateur.</summary>
    [Serializable]
    public class StreamCut : ArenaEvent
    {
        public const string Type = "STREAM_CUT";
        public string side;
        public string reason;
    }

    /// <summary>Paquet officiel chiffré d’un duel ou d’un Grand direct ; il ne révèle ni résultat ni clé.</summary>
    [Serializable]
    public class VerdictSealed : ArenaEvent
    {
        public const string Type = "VERDICT_SEALED";
        public string verdictId;
        public string revealAt;
        public string nonce;
        public string ciphertext;
        public string authTag;
    }

    /// <summary>Clé et résultat officiel libérés au moment de vérité ; seq 2 suit le paquet scellé.</summary>
    [Serializable]
    public class VerdictRevealed : ArenaEvent
    {
        public const string Type = "VERDICT_REVEALED";
        public string verdictId;
        public string revealedAt;
        public string key;
        public string resultJson;
    }

    /// <summary>Énergie des deux camps, sur 10 000. Éphémère : envoyé plusieurs fois par seconde, jamais enregistré.</summary>
    [Serializable]
    public class EnergyTick : ArenaEvent
    {
        public const string Type = "ENERGY_TICK";
        public int energyA;
        public int energyB;
    }

    /// <summary>Réaction prédéfinie d'un spectateur. Éphémère, sans identité ni effet sur le résultat ou l'énergie.</summary>
    [Serializable]
    public class Reaction : ArenaEvent
    {
        public const string Type = "REACTION";
        public string reaction;
    }

    /// <summary>Nombre de spectateurs connectés et de supporters de chaque camp. Éphémère.</summary>
    [Serializable]
    public class AudienceCount : ArenaEvent
    {
        public const string Type = "AUDIENCE_COUNT";
        public int viewers;
        public int supportersA;
        public int supportersB;
    }

    public static class ArenaEvents
    {
        /// <summary>Lit un événement JSON et renvoie sa classe précise, ou l'en-tête seul si le type est inconnu.</summary>
        public static ArenaEvent Parse(string json)
        {
            var header = JsonUtility.FromJson<ArenaEvent>(json);
            switch (header.type)
            {
                case BattleConfigured.Type: return JsonUtility.FromJson<BattleConfigured>(json);
                case BattleStatusChanged.Type: return JsonUtility.FromJson<BattleStatusChanged>(json);
                case MomentTriggered.Type: return JsonUtility.FromJson<MomentTriggered>(json);
                case RoundStarted.Type: return JsonUtility.FromJson<RoundStarted>(json);
                case PerformanceStarted.Type: return JsonUtility.FromJson<PerformanceStarted>(json);
                case VoteOpened.Type: return JsonUtility.FromJson<VoteOpened>(json);
                case VoteClosed.Type: return JsonUtility.FromJson<VoteClosed>(json);
                case RoundPaused.Type: return JsonUtility.FromJson<RoundPaused>(json);
                case RoundResumed.Type: return JsonUtility.FromJson<RoundResumed>(json);
                case RoundReplayed.Type: return JsonUtility.FromJson<RoundReplayed>(json);
                case RoundRevealed.Type: return JsonUtility.FromJson<RoundRevealed>(json);
                case ChallengePollOpened.Type: return JsonUtility.FromJson<ChallengePollOpened>(json);
                case ChallengeSelected.Type: return JsonUtility.FromJson<ChallengeSelected>(json);
                case ArenaTierReached.Type: return JsonUtility.FromJson<ArenaTierReached>(json);
                case GiftConfirmed.Type: return JsonUtility.FromJson<GiftConfirmed>(json);
                case BattleEnded.Type: return JsonUtility.FromJson<BattleEnded>(json);
                case SupportersCupAwarded.Type: return JsonUtility.FromJson<SupportersCupAwarded>(json);
                case GageSelected.Type: return JsonUtility.FromJson<GageSelected>(json);
                case StreamCut.Type: return JsonUtility.FromJson<StreamCut>(json);
                case VerdictSealed.Type: return JsonUtility.FromJson<VerdictSealed>(json);
                case VerdictRevealed.Type: return JsonUtility.FromJson<VerdictRevealed>(json);
                case EnergyTick.Type: return JsonUtility.FromJson<EnergyTick>(json);
                case Reaction.Type: return JsonUtility.FromJson<Reaction>(json);
                case AudienceCount.Type: return JsonUtility.FromJson<AudienceCount>(json);
                default: return header;
            }
        }

        /// <summary>Vrai pour un événement officiel (numéroté et enregistré).</summary>
        public static bool IsOfficial(string type)
        {
            switch (type)
            {
                case BattleConfigured.Type:
                case BattleStatusChanged.Type:
                case MomentTriggered.Type:
                case RoundStarted.Type:
                case PerformanceStarted.Type:
                case VoteOpened.Type:
                case VoteClosed.Type:
                case RoundPaused.Type:
                case RoundResumed.Type:
                case RoundReplayed.Type:
                case RoundRevealed.Type:
                case ChallengePollOpened.Type:
                case ChallengeSelected.Type:
                case ArenaTierReached.Type:
                case GiftConfirmed.Type:
                case BattleEnded.Type:
                case SupportersCupAwarded.Type:
                case GageSelected.Type:
                case StreamCut.Type:
                case VerdictSealed.Type:
                case VerdictRevealed.Type:
                    return true;
                default:
                    return false;
            }
        }
    }
}
