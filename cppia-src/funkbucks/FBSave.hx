package funkbucks;

import Date;
import flixel.FlxG;
import flixel.math.FlxMath;
import funkin.data.song.SongRegistry;
import funkin.save.Save;
import funkin.util.Constants;
import funkin.util.ReflectUtil;
using funkin.util.tools.ArrayTools;

//@:nullSafety
class FBSave
{
    // sorry, im doing whatever the fuck Minecraft does with Data and Resource pack versions
    public static final SAVE_VERSION:Int = 20;

    static var data:FBSaveData;

    public static function load():Void
    {
        data = Save.instance.getModOptions('funkbucks');

        // Load default values if there are no saved values, such as when a new player begins their journey to gather all of the Pointless Pins. (roll credits)
        if (ReflectUtil.fields(data).length == 0)
        {
            // Check for any previous data since the modOptions ID above is different.
            if (data.playedVersions == null && ReflectUtil.fields(Save.instance.getModOptions('keoiki.funkbucks')).length > 0)
            {
                data = migrateLegacySave(Save.instance.getModOptions('keoiki.funkbucks'));
            }
            else
            {
                data = getDefaultSaveValues();
            }
            save();
        }
        else // Otherwise, check for missing or null fields and set them to their default values.
        {
            final defaultSaveValues:FBSaveData = getDefaultSaveValues();
            final saveFields:Array<String> = ReflectUtil.fields(defaultSaveValues);
            for (field in saveFields)
            {
                if (!ReflectUtil.hasField(data, field) || ReflectUtil.getField(data, field) == null)
                {
                    ReflectUtil.setField(data, field, ReflectUtil.getField(defaultSaveValues, field));
                }
            }

            // Make sure this is update-to-date.
            data.version = SAVE_VERSION;

            save();
        }
    }

    public static function save():Void
    {
        Save.instance.setModOptions('funkbucks', data);
    }

    /**
     * Returns a new save object with default values.
     */
    public static function getDefaultSaveValues():FBSaveData
    {
        return
        {
            version: SAVE_VERSION,
            obtainedPins: new Map<String, Int>(),
            openedBoxes: new Map<String, Int>(),
            freeBoxes: new Map<String, Int>(),
            previousSongs: new Array(),
            dailies: new Array(),
            dailyDate: -1,
            dailiesCompleted: 0,
            funkbucks: 0,
            funkbucksTotal: 0,
            melodyStones: 0,
            melodyStonesTotal: 0,
            melodyStonePity: 0,
            opheliaAnger: 0,
            opheliaAngerTotal: 0,
            opheliaAngerTime: -1,
            events: new Map<String, Int>(),
            modifierText: 'percentage',
            seenDialogue: new Array(),
            playedVersions: new Array()
        }
    }

    static function migrateLegacySave(prevData:Dynamic):FBSaveData
    {
        var newData:FBSaveData = getDefaultSaveValues();

        trace(prevData);

        // Keep previous stuff
        newData.obtainedPins = prevData.obtainedPins;
        newData.openedBoxes = prevData.openedBoxes;
        newData.previousSongs = prevData.previousSongs;
        newData.dailies = prevData.dailies;
        newData.dailyDate = prevData.dailyDate;
        newData.funkbucks = prevData.funkBucks;
        newData.funkbucksTotal = prevData.funkBucksLifetime;
        newData.opheliaAnger = prevData.opheliaAnger;
        newData.opheliaAngerTotal = prevData.opheliaAngerTotal;
        newData.opheliaAngerTime = prevData.opheliaAngerTime;
        newData.modifierText = prevData.modifierText;

        // These only existed during the development of 2.0, I'd still like to keep these, thanks :D
        // TODO: Delete these before releasing the update.
        newData.melodyStones = prevData.blueJewels ?? 0;
        newData.melodyStonesTotal = prevData.blueJewelsLifetime ?? 0;
        newData.melodyStonePity = prevData.blueJewelPity ?? 0;
        newData.dailiesCompleted = prevData.dailiesCompleted ?? 0;

        // Let's just assume that since there was existing save data, that every versions prior had been played.
        newData.playedVersions.appendUnique(['1.0.0', '1.0.1', '1.1.0', '1.1.1', '1.1.2', '1.2.0', '1.3.0']);

        // Check to see if the unique dialogue about April in 1.3.2 was found, I doubt many will have this lol
        if (prevData.hasPlayedPreviewFour ?? false)
        {
            newData.playedVersions.appendUnique(['1.3.1', '1.3.2']);
        }

        newData.playedVersions.pushUnique('2.0.0');

        return newData;
    }

    // FUNKBUCKS

    public static function addFunkBucks(amount:Int = 0, addTotal:Bool = true):Void
    {
        data.funkbucks += amount;
        if (addTotal)
        {
            // Never decrease this value.
            data.funkbucksTotal += Std.int(Math.max(0, amount));
        }
        save();
        trace('Current FunkBucks: ${data.funkbucks}');
        trace('Total FunkBucks: ${data.funkbucksTotal}');
    }

    public static function getFunkBucks():Int
    {
        return data.funkbucks ?? 0;
    }

    public static function getFunkBucksTotal():Int
    {
        return data.funkbucksTotal ?? 0;
    }

    // MELODY STONES

    public static function addMelodyStones(amount:Int = 0, addTotal:Bool = true):Void
    {
        data.melodyStones += amount;
        if (addTotal)
        {
            // Never decrease this value.
            data.melodyStonesTotal += Std.int(Math.max(0, amount));
        }
        save();
    }

    public static function getMelodyStones():Int
    {
        return data.melodyStones ?? 0;
    }

    public static function getMelodyStonesTotal():Int
    {
        return data.melodyStonesTotal ?? 0;
    }

    public static function addMelodyStonePity(amount:Int = 1):Void
    {
        data.melodyStonePity = Std.int(FlxMath.bound(data.melodyStonePity + amount, 0, FunkBucks.maxMelodyStonePity));
        save();
    }

    public static function getMelodyStonePity():Int
    {
        return data.melodyStonePity ?? 0;
    }

    public static function resetMelodyStonePity():Void
    {
        data.melodyStonePity = 0;
        save();
    }

    // PINS

    /**
     * Set a pin as being unlocked, or to add 1 to a pin's unlock count.
     * 
     * Will return early if:
     * - the pin ID wasn't found,
     * - or the pin is `special` and has already been unlocked.
     * 
     * @param pinID The pin ID.
     * @return Whether or not the pin was a brand new one or not.
     */
    public static function setPin(pinID:Null<String>):Bool
    {
        if (pinID == null) throw 'You forgot the pinID in setPin()!';
        if (FunkBucks.fetchPinByID(pinID) == null)
        {
            throw 'Could not find a pin called $pinID! Was the name misspelled?';
        }
        var isNewPin:Bool = !hasPin(pinID);
        var isPinSpecial:Bool = FunkBucks.fetchPinByID(pinID)?.special ?? false;
        if (!isNewPin && isPinSpecial)
        {
            trace('Pin is special and has already been unlocked!');
            return false;
        }
        var pinsMap:Map<String, Int> = getUnlockedPins();
        pinsMap.set(pinID, isNewPin ? 1 : pinsMap.get(pinID) + 1);
        data.obtainedPins = pinsMap;
        save();
        return isNewPin;
    }


    /**
     * Check to see if the player has obtained a pin or not.
     * @param pinID The pin ID to check.
     * @return Bool
     */
    public static function hasPin(pinID:Null<String>):Bool
    {
        if (pinID == null) throw 'You forgot the pinID in hasPin()!';
        return getUnlockedPins().exists(pinID) ? getUnlockedPins().get(pinID) > 0 : false;
    }

    /**
     * Get the unlock count of a pin.
     * @param pinID The pin ID to check.
     * @return The unlock count. Returns 0 for unobtained pins.
     */
    public static function getPin(pinID:Null<String>):Int
    {
        if (pinID == null) throw 'You forgot the pinID in getPin()!';
        return getUnlockedPins().get(pinID) ?? 0;
    }

    /**
     * Get a map of all the pins that the player has unlocked along with their unlock counts.
     * @return Map (PinID -> UnlockCount)
     */
    public static function getUnlockedPins():Map<String, Int>
    {
        return data.obtainedPins ?? new Map<String, Int>();
    }

    /**
     * @return An array of all of the pin IDs that have been unlocked. Doesn't include pin IDs of other unloaded mods.
     */
    public static function getAllUnlockedPinIDs():Array<String>
    {
        if (FunkBucks.debug_pins) return FunkBucks.getAllPinIDs();

        var ids:Array<String> = [];
        for (rarity in FunkBucks.pinData)
        {
            for (pin in rarity.pins)
            {
                if (hasPin(pin.id))
                {
                    ids.push(pin.id);
                }
            }
        }
        return ids;
    }

    /**
     * @return How many unique pins have been unlocked. Doesn't count pins of other unloaded mods.
     */
    public static function getUnlockedPinsCount():Int
    {
        var count:Int = 0;
        for (rarity in FunkBucks.pinData)
        {
            for (pin in rarity.pins)
            {
                if (hasPin(pin.id))
                {
                    count++;
                }
            }
        }
        return count;
    }

    // BOXES 

    public static function addOpenedBox(boxID:String = 'cardboard'):Void
    {
        var boxesMap = getOpenedBoxCounts();
        boxesMap.set(boxID, (boxesMap.get(boxID) ?? 0) + 1);
        data.openedBoxes = boxesMap;
        save();
    }

    public static function getOpenedBoxCounts():Map<String, Int>
    {
        return data.openedBoxes ?? new Map<String, Int>();
    }

    public static function getOpenedBoxCount(boxID:Null<String>):Int
    {
        if (boxID == null) throw 'Did you mean to call the other function, the one that\'s the exact same name but ends with an "s"?';
        return getOpenedBoxCounts().get(boxID) ?? 0;
    }

    public static function addFreeBox(boxID:String, amount:Int):Void
    {
        var boxesMap = getFreeBoxCounts();
        boxesMap.set(boxID, (boxesMap.get(boxID) ?? 0) + amount);
        data.freeBoxes = boxesMap;
        save();
    }

    public static function getFreeBoxCounts():Map<String, Int>
    {
        return data.freeBoxes ?? new Map<String, Int>();
    }

    public static function getFreeBoxCount(boxID:Null<String>):Int
    {
        if (boxID == null) throw 'Did you mean to call the other function, the one that\'s the exact same name but ends with an "s"?';
        return getFreeBoxCounts().get(boxID) ?? 0;
    }

    // OPHELIA ANGER

    public static function addOpheliaAnger(anger:Int = 0, addTotal:Bool = true):Void
    {
        // TODO: Implement this when Ophelia is back.
    }

    public static function getOpheliaAnger():Int
    {
        // TODO: Implement this when Ophelia is back.
        return 0;
    }

    public static function getOpheliaAngerTotal():Int
    {
        // TODO: Implement this when Ophelia is back.
        return 0;
    }

    /**
     * DAILIES
     * Each day, 5 songs are randomly picked that will have a +50% FunkBuck modifier on them.
     * The +50% modifier will override any negative modifiers, however the song will still be added to the list of previous songs.
     * The following are not eligible for daily bonuses:
     * 
     * - modded songs,
     * - modded variations to base game songs, and (Subject to be supported in the future)
     * - any and all levels.
     * 
     * (Daily song selection has been moved to `checkForNewDay()`)
     */
    
    /**
     * Set the daily songs to an array of song IDs.
     * @param dailies An array of song IDs.
     */
    public static function setDailies(dailies:Null<Array<String>>):Void
    {
        if (dailies == null) throw 'setDailies() received no array!';
        if (dailies.length == 0) throw 'Put some dailies you muppet!';
        data.dailies = dailies;
        save();
    }

    /**
     * Get the current daily song listing.
     * @return An array of song IDs.
     */
    public static function getDailies():Array<String>
    {
        checkForNewDay();
        data.dailies ??= ['tutorial-default'];
        return data.dailies;
    }

    public static function completedDaily()
    {
        data.dailiesCompleted++;
        save();
    }

    public static function getCompletedDailyCount()
    {
        return data.dailiesCompleted ?? 0;
    }

    /**
     * Check if the current local time has rolled over to the next day (or previous, fucking time traveller >_>)
     * If so, set all daily things in the mod to new values / reset them.
     */
    public static function checkForNewDay():Void
    {
        var date:Date = Date.now();
        var currentDate:Int = date.getDate();

        if (data.dailyDate != currentDate)
        {
            /**
             * Daily Songs
             */
            var baseGameSongIDs:Array<String> = SongRegistry.instance.listBaseGameEntryIds();
            baseGameSongIDs.remove('test'); // Test isn't easily available. (Does it even work properly? No.)
            baseGameSongIDs.remove('tutorial'); // Boring.
            // baseGameSongIDs.remove('spaghetti'); // Fine, you get to go.
            var dailySongs:Array<String> = [];
            for (i in 0...FunkBucks.dailySongCount)
            {
                var songID:String = baseGameSongIDs[FlxG.random.int(0, baseGameSongIDs.length - 1)];
                var songVariations:Array<String> = SongRegistry.instance.fetchEntry(songID).variations;
                songVariations = songVariations.filter(function(variationID:String):Bool
                {
                    @:privateAccess
                    return Constants.DEFAULT_VARIATION_LIST.contains(variationID) || FunkBucks.supportedModdedVariations.contains(variationID);
                });
                dailySongs.push(songID + '-' + songVariations[FlxG.random.int(0, songVariations.length - 1)]);
                // Only one variation per song, thanks!
                baseGameSongIDs.remove(songID);
            }
            setDailies(dailySongs);

            /**
             * Clover Coin Event
             */
            //if (FunkBucks.hasPin('clovercoin'))
            //{

            //}

            data.dailyDate = currentDate;
        }
    }

    // SEEN DIALOGUE

    /**
     * Register that a specific dialogue has been seen.
     * @param dialogID 
     */
    public static function addSeenDialogue(dialogID:Null<String>)
    {
        if (dialogID == null)
        {
            trace('dialogID in addSeenDialogue() was forgotten!');
            return;
        }

        var _seenDialogues:Array<String> = getSeenDialogues();
        if (!_seenDialogues.contains(dialogID))
        {
            _seenDialogues.push(dialogID);
            data.seenDialogue = _seenDialogues;
            save();
        }
        else
        {
            // trace('User has already seen dialogue: \'$dialogID\'!');
        }
    }

    /**
     * Get an array of the seen dialogues.
     * @return Array<String>
     */
    public static function getSeenDialogues():Array<String>
    {
        return data.seenDialogue ?? [];
    }

    /**
     * Check to see if the player has seen a specific piece of dialogue.
     * @param dialogID 
     * @return Bool
     */
    public static function hasSeenDialogue(dialogID:Null<String>):Bool
    {
        if (dialogID == null)
        {
            trace('dialogID in hasSeenDialogue() was forgotten!');
            return false;
        }
        return getSeenDialogues().contains(dialogID);
    }

    // EVENTS

    /**
     * Get an event's status. 0 indicates default state or that it hasn't happened/started yet.
     * Other values indicate various things and are different depending on the event.
     * @param eventID The Event ID.
     * @return The event status.
     */
    public static function getEvent(eventID:Null<String>):Int
    {
        if (eventID == null) throw 'You forgot the eventID in getEvent()!';
        return getEvents().get(eventID) ?? 0;
    }

    /**
     * Get a map of all registered events.
     * @return Map (EventID -> Status)
     */
    static function getEvents():Map<String, Int>
    {
        return data.events ?? new Map<String, Int>();
    }

    /**
     * Set an event's status to the input value.
     * @param event Event ID.
     * @param value Event Status.
     */
    public static function setEvent(eventID:Null<String>, value:Null<Int>):Void
    {
        if (eventID == null) throw 'You forgot the eventID in setEvent()!';
        if (value == null) throw 'You forgot the value in setEvent()!';
        var _events:Map<String, Int> = getEvents();
        _events.set(eventID, value);
        data.events = _events;
        save();
    }

    /**
     * PREVIOUS SONGS
     * Keeps track of the 5 previous songs or weeks you've played.
     * Used for penalizing repeated plays.
     */

    public static function setPrevSongs(songs:Null<Array<String>>):Void
    {
        if (songs == null) throw 'setPrevSongs() somehow received a null value?';
        data.previousSongs = songs;
        save();
    }

    public static function getPrevSongs():Array<String>
    {
        return data.previousSongs ?? [];
    }
}

typedef FBSaveData =
{
    // The save data version.
    var version:Int;

    // Map of all pin IDs that have been unlocked.
    var obtainedPins:Map<String, Int>;

    // Map of all box IDs that have been opened.
    var openedBoxes:Map<String, Int>;

    // Map of all the current free boxes available.
    var freeBoxes:Map<String, Int>;

    // An array of the previous 5 songs played, used for penalizing repeated songs.
    var previousSongs:Array<String>;

    /**
     * An array of the current remaining dailies.
     * The date of the last daily. Works based on local time.
     * Number of dailies completed.
     */
    var dailies:Array<String>;
    var dailyDate:Int;
    var dailiesCompleted:Int;

    /**
     * Number of FunkBucks currently held.
     * Number of FunkBucks obtained ever. Awards do not increase this value.
     */
    var funkbucks:Int;
    var funkbucksTotal:Int;

    /**
     * Number of Melody Stones currently held.
     * Number of Melody Stones obtained ever. Awards do not increase this value.
     * The current pity for a Melody Stone. Has a range of 0-100, which equals to 0%-20%. (0%-60% on Dailies or Levels)
     */
    var melodyStones:Int;
    var melodyStonesTotal:Int;
    var melodyStonePity:Int;

    /**
     * Ophelia's current anger.
     * Ophelia's total anger.
     * Timestamp of the last initial anger.
     */
    var opheliaAnger:Int;
    var opheliaAngerTotal:Int;
    var opheliaAngerTime:Int;

    /**
     * Map of all event IDs that have been registered.
     * The meaning of each value of each event ID can vary.
     */
    var events:Map<String, Int>;

    // The current modifier format. Either 'multiplier' or 'percentage'.
    var modifierText:String;

    // An array of all the dialogue IDs that have been seen.
    var seenDialogue:Array<String>;

    // Array related to which versions the player has played.
    var playedVersions:Array<String>;
}