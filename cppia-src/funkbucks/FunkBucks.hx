package funkbucks;

import Date;
import balphabet.BAText;
import flixel.FlxG;
import flixel.tweens.FlxEase;
import flixel.tweens.FlxTween;
import flixel.util.FlxSort;
import flixel.util.FlxTimer;
import funkbucks.FBSave;
import funkbucks.objects.Keycap;
import funkbucks.objects.PinSprite;
import funkbucks.states.Shop;
import funkin.Highscore;
import funkin.assets.Assets;
import funkin.assets.Paths;
import funkin.audio.FunkinSound;
import funkin.graphics.FunkinCamera;
import funkin.graphics.FunkinSprite;
import funkin.modding.PolymodHandler;
import funkin.modding.events.ScriptEvent;
import funkin.modding.module.Module;
import funkin.play.PlayState;
import funkin.play.PlayStatePlaylist;
import funkin.play.scoring.Scoring;
import funkin.play.scoring.Scoring.ScoringRank;
import funkin.save.Save;
import funkin.ui.mainmenu.MainMenuState;
import funkin.ui.transition.Transition;
import funkin.ui.transition.Transition.FadeType;
import funkin.ui.transition.Transition.TransitionType;
import funkin.util.ReflectUtil;
import funkin.util.SerializerUtil;
import funkin.util.TouchUtil;
import funkin.util.VersionUtil;
import lime.app.Application;
import polymod.hscript.PolymodScriptBridge;
using StringTools;

//@:nullSafety
class FunkBucks extends Module
{
    var menuPin:PinSprite;
    var menuPin2:PinSprite;

    public static final penalties:Array<Float> = [1.0, 0.66, 0.33, 0.0, -0.5, -1];
    public static final penaltyColors:Array<String> = ['FFFFFF', 'FFAAAA', 'FF5555', 'FF0000', 'AA0000', '550000'];
    public static final opheliaAngerCooldown:Int = 1000 * 60 * 60 * 4;
    public static final maxMelodyStonePity:Int = 100;
    public static final bucksForMelodyStone:Int = 1000;
    public static final dailySongCount:Int = 5;
    public static final skipTalking:Array<Int> = [33, 44, 46, 63];

    // Yeeeeaaaah I don't want people changing this
    @:unreflective static final supportedModdedVariations:Array<String> = ['remnants', 'bfremnants', 'gooey', 'spookymod', 'reimu', 'qt', 'hundrec'];

	public static var pinData:Array<PinRarity> = [];
    public static var boxData:Array<BoxData> = [];
    public static var isMouseActive:Bool = false;
    public static var isMouseTooFast:Bool = false;
    public static var dialogueActive:Bool = false;

    // KILLING MODSTORE
    // all of this is useless now.
    // Version number failsafe in case failedToFetchVersion is True...
    public static var versionFailsafe:String = '2.0.0';
    // Mod version as fetched from the metadata.
    @:persistent public static var modVersion:String = '0.0.0';
    // Whether or not the metadata could be fetched if not.
    @:persistent public static var failedToFetchVersion:Bool = true;
    // Whether or not there is a new version available or not.
    @:persistent public static var isModOutdated:Bool = false;
    // If so, what is that version,
    @:persistent public static var updateNewVersion:String = '0.0.0';
    // and what are its patchnotes? (If any)
    @:persistent public static var updatePatchnotes:String = '';
    // Whether or not the update toast in the Shop has been shown.
    @:persistent public static var hasShownUpdateToast:Bool = false;

    /**
     * Set this value to determine how to show the pins on the Pin Board.
     * 
     * Null is default behavior. False shows them as locked and True shows them as unlocked.
     * 
     * A red * indicates if this is on.
     */
    public static var debug_pins:Null<Bool> = true;

    /**
     * Set this value to True to test opening boxes.
     * 
     * Boxes opened with this enabled:
     * - don't cost anything,
     * - don't count towards your opened total,
     * - don't take away from your free boxes count,
     * - and the pins unlocked do not actually unlock but rather show up as NEW no matter what.
     * 
     * A red * indicates if this is on.
     */
    public static var debug_boxes:Bool = true;

    /**
     * Add pin IDs to this array when you want to show unlocked pins the next time the player enters the shop.
     * 
     * Remember that the PinUnlockState marks pins as unlocked inside itself, so be sure you want the player to have that pin!
     */
    public static var pinUnlockQueue:Array<String> = [];

    /**
     * The order in which April will sell her pins in the 'Exchange' option, with the ID and Melody Stone price.
     */
    public static final aprilPinOrder:Array<Array<Dynamic>> = [
        ['april', 2], 
        ['funkbuck-pixel', 4],
        ['ophelia-business', 10]
    ];

    public function new():Void
    {
        super('FunkBucks', -2000000000);

        FlxG.signals.postGameStart.addOnce(gameStartCalls);

        Application.current.onExit.add((exitCode:Int) ->
        {
            for (pin in FunkBucks.pinUnlockQueue)
            {
                trace('Game closing! Setting "$pin" to be unlocked!');
                FBSave.setPin(pin);
            }
        }, true, 1000000);
    }

    override function onCreate(event:ScriptEvent):Void
    {
        FBSave.load();
        trace(FunkXP.calculateXP());

        loadData();

        super.onCreate(event);
    }

    // Called only ONCE at the start of the game.
    function gameStartCalls():Void
    {
        // Nothing cause RIP versionCheck.
    }

    /**
     * load the pin and box data graaahhh
     */
    function loadData():Void
    {
        final pinRarities:Array<String> = Assets.listDataFilesInPath('data/funkbucks/pins', '.json');
        for (rarity in pinRarities)
        {
            final rarityData:PinRarity = SerializerUtil.fromJSON(Assets.getText(Paths.json('data/funkbucks/pins$rarity.json')));
            FunkBucks.pinData.push(rarityData);
        }
        var rarityByOrder = function(a:PinRarity, b:PinRarity)
        {
            return FlxSort.byValues(-1, a.order, b.order);
        }
        FunkBucks.pinData.sort(rarityByOrder);

        FunkBucks.boxData = SerializerUtil.fromJSON(Assets.getText(Paths.json('data/funkbucks/boxes.json')));
        var orderByOrder = function(a:BoxData, b:BoxData)
        {
            return FlxSort.byValues(-1, a.order, b.order);
        }
        FunkBucks.boxData.sort(orderByOrder);
    }

    public static function getAllPinIDs():Array<String>
    {
        var ids:Array<String> = [];
        for (rarity in FunkBucks.pinData)
        {
            for (pin in rarity.pins)
            {
                ids.push(pin.id);
            }
        }
        return ids;
    }

    public static function getAllBoxIDs():Array<String>
    {
        var ids:Array<String> = [];
        for (box in FunkBucks.boxData)
        {
            ids.push(box.id);
        }
        return ids;
    }

    /**
     * Gets a pin's data by its ID.
     * @param pinID The pin's ID.
     * @return The pin's data, rarity included.
     */
    public static function fetchPinByID(pinID:String):Null<PinData>
    {
        for (rarity in FunkBucks.pinData)
        {
            for (pin in rarity.pins)
            {
                if (pin.id == pinID)
                {
                    pin.rarity = rarity.name;
                    return pin;
                }
            }
        }
        trace('Could not find pin by name $pinID! Returning null, watch out!');
        return null;
    }
    
    /**
     * Gets all pins of a given rarity.
     * @param rarity The rarity name.
     * @param includeSpecials Should the return include special pins.
     * @return Array of pin IDs.
     */
    public static function fetchAllPinsByRarity(rarityName:String, includeSpecials:Bool = false):Array<String>
    {
        var pinIDs:Array<String> = [];
        for (rarity in FunkBucks.pinData)
        {
            if (rarity.name != rarityName) continue;
            for (pin in rarity.pins)
            {
                if (pin.special && !includeSpecials) continue;
                pinIDs.push(pin.id);
            }
        }
        return pinIDs;
    }

    /**
     * It's actually the direct multiplier. Having a 5% discount would return 0.95, not 0.05.
     * For the time being, the only decrease is your FunkXP level, for every 5 levels you gain -5%.
     */
    public static function getBoxDiscount():Float
    {
        return 1.0 - 0.05 * Math.floor(FunkXP.level / 5);
    }

    /**
     * Also a direct multiplier. Having a 5% bonus would return 1.05, not 0.05.
     * For the time being, the only increase is your FunkXP level, for every level you gain +1%.
     */
    public static function getFunkBuckBonus():Float
    {
        return 1.0 + 0.01 * FunkXP.level;
    }

    /**
     * Can you believe it, workschedules in MY funkin mod?
     * @return Name of the shopkeeper at work.
     */
    public static function getShopkeeper():String
    {
        // hehe
        return 'april';

        var date:Date = Date.now();
        var day:Int = date.getDay();
        var hour:Int = date.getHours();
        if (day == 6 || day == 0 || (day == 5 && hour >= 18) || (day == 1 && hour < 12))
        {
            return 'april';
        }
        return 'ophelia';
    }

    override function onUpdate(event:UpdateScriptEvent):Void
    {
        super.onUpdate(event);

        #if !mobile
        if (FlxG.keys.pressed.ANY)
        {
            FunkBucks.isMouseActive = false;
        }
        else if (Math.abs(FlxG.mouse.deltaViewX) > 24 || Math.abs(FlxG.mouse.deltaViewY) > 24)
        {
            FunkBucks.isMouseActive = true;
        }
        FunkBucks.isMouseTooFast = Math.abs(FlxG.mouse.deltaViewX) > 0 || Math.abs(FlxG.mouse.deltaViewY) > 0;
        #else  
        FunkBucks.isMouseActive = true;
        FunkBucks.isMouseTooFast = false;
        #end

        if (FlxG.keys.pressed.CONTROL && FlxG.keys.pressed.SHIFT && FlxG.keys.justPressed.SIX)
        {
            @:privateAccess
            trace(FBSave.data);
        }

        if (FlxG.state is MainMenuState && FlxG.state.subState == null)
        {
            if (FlxG.keys.justPressed.P || TouchUtil.pressAction(menuPin))
            {
                Transition.switchState(() -> new Shop(), {
                    assetQuery: Shop.queryAssets,
                    transition: TransitionType.BlackWithThrobber(FadeType.Fade(North), FadeType.Fade(South))
                });
            }
        }
    }

    override function onStateChangeEnd(event:StateChangeScriptEvent):Void
    {
        if (event.targetState is MainMenuState)
        {
            menuPin = new PinSprite(100, 100);
            menuPin.isUnlocked = true;
            menuPin.setupPin('funkbuck', '', '', 0.5, 1);
            menuPin.scrollFactor.set(0, 0);
            event.targetState.add(menuPin);

            #if !mobile
            var keycap01 = new Keycap(125, 125, 'P');
            event.targetState.add(keycap01);
            #end
        }

        super.onStateChangeEnd(event);
    }

    override function onSubStateOpenEnd(event:SubStateScriptEvent):Void
    {
        /**
         * Change this later to be on song end instead?
         * So that mods that don't use the default results can still give FunkBucks on song/week completions.
         * nah.
         */
        if (event.targetState is funkin.play.ResultState)
        {
            if (PlayState.instance == null) return;

            // Don't want Practice or Botplay to count as a 'played song/week' but also to not give any rewards!
            // also stop when in playtest results :whattheshit:
            if (PlayState.instance.isPracticeMode ||
                PlayState.instance.isBotPlayMode ||
                PlayState.instance.isPlaytestResults)
                return;

            var talliesToUse = PlayStatePlaylist.isStoryMode ? Highscore.talliesLevel : Highscore.tallies;
            var scoreToUse:Int = PlayStatePlaylist.isStoryMode ? Std.int(PlayStatePlaylist.campaignScore) : Std.int(PlayState.instance.songScore);

            var scoreData =
            {
                score: scoreToUse,
                tallies:
                {
                    sick: talliesToUse.sick,
                    good: talliesToUse.good,
                    bad: talliesToUse.bad,
                    shit: talliesToUse.shit,
                    missed: talliesToUse.missed,
                    combo: talliesToUse.combo,
                    maxCombo: talliesToUse.maxCombo,
                    totalNotesHit: talliesToUse.totalNotesHit,
                    totalNotes: talliesToUse.totalNotes
                }
            }

            var rank:ScoringRank = Scoring.calculateRank(scoreData) ?? ScoringRank.SHIT;
            
            // Effectively 40 coins per 100k score. (10 per 25k)
            var bucksToAward:Float = scoreToUse / 2500;
            // +50% for All Sicks, the great get richer, yikes.
            if (Highscore.tallies.totalNotes == Highscore.tallies.sick) bucksToAward *= 1.5;
            bucksToAward *= FunkBucks.getFunkBuckBonus();

            // No playing the same songs or weeks multiple times in a row!
            var previousSongs:Array<String> = FBSave.getPrevSongs();
            var currentDailies:Array<String> = FBSave.getDailies();
            var currentSongOrWeek:String = PlayStatePlaylist.isStoryMode ? PlayStatePlaylist.campaignId :
                    Std.string(PlayState.instance.currentChart.song.id + '-' + PlayState.instance.currentVariation);
            var penaltyCount:Int = previousSongs.filter(entry -> entry == currentSongOrWeek).length;
            var repeatPenalty:Float = FunkBucks.penalties[penaltyCount];
            var resultTextColor:String = FunkBucks.penaltyColors[penaltyCount];
            var jewelsToAward:Int = 0;
            var awardNormalCompletionJewel:Bool = false;

            FBSave.addMelodyStonePity(#if keoiki.endlessmode EndlessStatus.isEndless ? Math.floor(EndlessStatus.currentLoopFloat) : #end 1);

            // Sorry Endless Mode...
            // NVM Endless Mode players stay winning!
            #if keoiki.endlessmode
            if (EndlessStatus.isEndless)
            {
                var endlessMultiplier:Float = 0.25;
                endlessMultiplier += Math.min(1.0, 0.25 * (1 * (Math.floor(Math.floor(EndlessStatus.currentLoopFloat) / 12))));
                bucksToAward *= endlessMultiplier;
                resultTextColor = '00BBFF';
            }
            else #end if (currentDailies.contains(currentSongOrWeek))
            {
                FBSave.completedDaily();
                if (FlxG.random.bool(0.5))
                {
                    jewelsToAward = 2;
                }
                else if (FlxG.random.bool(2))
                {
                    jewelsToAward = 1;
                }
                bucksToAward *= 1.5;
                resultTextColor = '00FF00';
                awardNormalCompletionJewel = FlxG.random.bool((Math.pow(FBSave.getMelodyStonePity(), 2) / 1000) * 6);
                currentDailies.remove(currentSongOrWeek);
                FBSave.setDailies(currentDailies);
                trace('Daily Bonus +50%! Remaining dailies: $currentDailies');
            }
            else
            {
                bucksToAward *= repeatPenalty;
                awardNormalCompletionJewel = FlxG.random.bool((Math.pow(FBSave.getMelodyStonePity(), 2) / 1000) * (PlayStatePlaylist.isStoryMode ? 6 : 2));
                trace('Repeat penalty: ${repeatPenalty * 100}%');
            }

            if (#if keoiki.endlessmode EndlessStatus.isEndless && EndlessStatus.currentLoop < 2 #else false #end)
            {
                trace('Not so fast.');
            }
            else
            {
                previousSongs.unshift(currentSongOrWeek);
                while (previousSongs.length > 5)
                {
                    // Make sure we're working with a 5 long array at most.
                    previousSongs.pop();
                }
                FBSave.setPrevSongs(previousSongs);
            }

            // Normal completion jewel stacks with the Daily Song one(s).
            if (awardNormalCompletionJewel)
            {
                jewelsToAward++;
                FBSave.resetMelodyStonePity();
            }
            
            final roundedBucks:Int = Math.ceil(bucksToAward);
            FBSave.addFunkBucks(roundedBucks);
            FBSave.addMelodyStones(jewelsToAward);

            trace(currentSongOrWeek, rank, roundedBucks, jewelsToAward, previousSongs);
            trace(awardNormalCompletionJewel, FBSave.getMelodyStonePity(), (Math.pow(FBSave.getMelodyStonePity(), 2) / 1000) * 2);

            var funkBucksText = new BAText(40, 50, '<b><c=$resultTextColor>${(roundedBucks > 0 ? '+' : '')}$roundedBucks</c></b> ${FBIcon.Buck}');
            funkBucksText.scale.set(0.65, 0.65);
            funkBucksText.alpha = 0;
            funkBucksText.zIndex = 5000;
            event.targetState.add(funkBucksText);
            event.targetState.refresh();

            new FlxTimer().start(37 / 24, _ -> {
                funkBucksText.alpha = 1;
                FlxTween.tween(funkBucksText, { x: funkBucksText.x - 15 }, 0.5, { ease: FlxEase.backOut, type: 16 });
                FunkinSound.playOnce('ui/freeplay/sounds/${roundedBucks >= 0 ? '' : 'un'}favorite', 1.5);
            });

            if (jewelsToAward > 0)
            {
                var jewelsText = new BAText(30, 70, '<b><c=82E9FF>+${jewelsToAward}</c></b> ${FBIcon.Jewel}');
                jewelsText.resetOrigin();
                jewelsText.scale.set(0.65, 0.65);
                jewelsText.alpha = 0;
                jewelsText.zIndex = 5001;
                event.targetState.add(jewelsText);
                event.targetState.refresh();

                new FlxTimer().start(49 / 24, _ -> {
                    jewelsText.alpha = 1;
                    FlxTween.tween(funkBucksText, { y: 20 }, 0.5, { ease: FlxEase.backOut });
                    FlxTween.tween(jewelsText, { x: jewelsText.x - 15 }, 0.75, { ease: FlxEase.backOut, type: 16 });
                    FlxTween.tween(jewelsText.scale, { x: 1.0, y: 1.0 }, 0.75, { ease: FlxEase.bounceOut, type: 16 });
                    FunkinSound.playOnce('ui/funkbucks/sounds/bluejewel', 1.5).pitch = 1.5;
                });
            }

            checkForSpecials(currentSongOrWeek, rank);
        }

        super.onSubStateOpenEnd(event);
    }

    function checkForSpecials(completionID:String, rank:ScoringRank):Void
    {
        #if keoiki.endlessmode
        if (EndlessStatus.isEndless) return;
        #end

        var wantedPinIDs:Array<String> = [];

        // Because of the rating changes there's no 11 or higher star song, so I won't put the 'difficultystar' condition here.... yet.

        switch (completionID)
        {
            case 'sserafim', 'spaghetti-default': wantedPinIDs.push('spaghetti');
            default:
        }

        switch (rank)
        {
            case ScoringRank.PERFECT_GOLD: wantedPinIDs.push('rank-goldperfect');
            case ScoringRank.PERFECT: wantedPinIDs.push('rank-perfect');
            case ScoringRank.EXCELLENT: wantedPinIDs.push('rank-excellent');
            case ScoringRank.GREAT: wantedPinIDs.push('rank-great');
            case ScoringRank.GOOD: wantedPinIDs.push('rank-good');
            case ScoringRank.SHIT: wantedPinIDs.push('rank-shit');
            default: trace('Rank should\'ve defaulted to SHIT?');
        }

        if (wantedPinIDs.length > 0)
        {
            for (pinID in wantedPinIDs)
            {
                FunkBucks.pushPinToUnlockQueue(pinID);
            }
        }
    }

    /**
     * Helper function for adding pins to the unlock queue, ignoring already unlocked pins.
     * 
     * This is for; if other mods want to use the unlock queue, they don't have to check if the pin is already unlocked themselves.
     * 
     * @param pinID The pin ID to unlock.
     */
    public static function pushPinToUnlockQueue(pinID:String):Void
    {
        if (!FBSave.hasPin(pinID))
        {
            FunkBucks.pinUnlockQueue.push(pinID);
        }
    }

    /**
     * Alias to `pushPinToUnlockQueue(pinID)` because I typed it wrong in the tutorial file once.
     * @param pinID The pin ID to unlock.
     */
    public static function addPinToUnlockQueue(pinID:String):Void
    {
        FunkBucks.pushPinToUnlockQueue(pinID);
    }

    public static function startDialogue(clsName:String, ?args:Array<Dynamic>):Dynamic
    {
        return PolymodScriptBridge.instantiate(clsName, 'funkbucks.dialog.DialogBase', args);
    }
}

typedef PinRarity =
{
    // Name of the rarity.
    // The format used to be different but because of cppia bullshit I had to change it, probably?
    name:String,

    // Color of the rarity, in RRGGBB format.
    color:String,

    // Order of the rarity.
    order:Int,

    // An array of the pins.
    pins:Array<PinData>
}

typedef PinData =
{
    // The ID of a pin.
    id:String,

    // The visible name of a pin.
    name:String,

    // The description of a pin.
    // Optional.
    ?description:String,

    // The scale of a pin on the Pin Board.
    // Optional, default: 0.5.
    ?scale:Float,

    // The artist of a pin.
    // Optional.
    ?artist:String,

    // The source of a pin, whether it's based on a mod, or something else.
    // Optional.
    ?source:String,

    // Whether or not a pin can only be unlocked once. Excludes them from Mystery Boxes. 
    // Optional, default: false
    ?special:Bool,

    // The text to display when a pin is locked.
    // Optional, recommended to use when special is true.
    ?lockedText:String,

    // Hides the pin from the board if not unlocked, and doesn't count it towards the pin total.
    ?hidden:Bool,

    // Whether this pin is in pixel art and shouldn't have anti-aliasing.
    ?pixel:Bool,

    // Only assigned by the code for specific purposes, you don't need to set this manually.
    ?rarity:Null<String>
}

typedef BoxData =
{
    id:String,
    name:String,
    description:String,
    revealTime:Int, // Frames until the pin is shown.
    chances:Array<Array<Dynamic>>, // The numerical chance for each rarity as its WEIGHT. Double-check chances in the Box Menu to make sure they're correct.
    cost:Int,
    order:Float,
    ?special:Bool // Is the box only obtainable by special means? This makes it not purchasable. (optional, default: false)
}