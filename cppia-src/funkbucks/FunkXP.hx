package funkbucks;

import funkbucks.FBSave;
import funkin.data.song.SongRegistry;
import funkin.save.Save;

/**
 * Funk XP
 * 
 */
//@:nullSafety
class FunkXP
{
    public static var xp(default, null):Int = 0;

    @:isVar public static var level(get, never):Int;

    public static function get_level():Int
    {
        return Math.floor(xp / 100);
    }

    // Good lord

    @:unreflective
    static final COMMON_PINS:Array<String> =
    [
        'boyfriend', 'girlfriend', 'daddydearest', 'spookykids', 'monster', 'pico',
        'mommymearest', 'senpai', 'spirit', 'tankmancaptain', 'darnell', 'nene',
        'otis', 'henchman', 'steve', 'boombox', 'microphone', 'abot',
        'spraycan', 'knife', 'bulletcasing', 'bundleofcash', 'musicdisk', 'apple',
        'rank-good', 'cardboardbox', 'haxe', 'red-amongus-week1', 'henry-stickmin', 'salty-ssn',
        'itsumi-ssn', 'connor-ssn', 'baba-biy', 'penguin-ltf'
    ];

    @:unreflective
    static final UNCOMMON_PINS:Array<String> =
    [
        'boyfriend-christmas', 'girlfriend-christmas', 'monster-christmas', 'pico-christmas', 'nene-christmas', 'santa',
        'pico-picoschool', 'boyfriend-picoschool', 'songcapsule', 'arrow-left', 'arrow-down', 'arrow-up',
        'arrow-right', 'rank-great', 'smallgiftbox', 'haxeflixel', 'gooey', 'flora',
        'green-amongus-week2', 'opheebop-blob-ssn', 'glitch-ssn', 'strawberry-celeste', 'secretcoin-gd', 'fireice-adofai'
    ];

    @:unreflective
    static final RARE_PINS:Array<String> =
    [
        'nessie-funkinnews', 'ophelia', 'april', 'funkbuck', 'haxeui', 'pushpin',
        'pinhead', 'difficultystar', 'rank-excellent', 'fancycoffret', 'qt', 'sky-redux',
        'sky', 'opheebop-ssn', 'nikku-hotline', 'hatkid-ahit'
    ];

    @:unreflective
    static final EPIC_PINS:Array<String> =
    [
        'melodystone', 'ophelia-business', 'polymod', 'funkbuck-pixel', 'rank-perfect', 'glimmeringpouch',
        'psychic-mindgames', 'kb', 'smoothjazz-mdk', 'violastro-vv'
    ];

    @:unreflective
    static final LEGENDARY_PINS:Array<String> =
    [
        'hundrec',
        'whitty',
        'hex',
        'rank-goldperfect'
    ];

    @:unreflective
    static final MYTHIC_PINS:Array<String> =
    [
        'weekend1kid',
        'true',
        'charon-adofai'
    ];

    /**
     * There may have been or are still, mods that added their own versions of songs in variations they don't already have, like High (Pico Mix) for example.
     * Well, we don't wanna check for those since they're not real, yet!
     */
    @:unreflective
    static final VALID_SONG_VARIATIONS:Map<String, Array<String>> =
    [
        'tutorial' => ['default'],
        'bopeebo' => ['default', 'pico', 'erect'],
        'fresh' => ['default', 'pico', 'erect'],
        'dadbattle' => ['default', 'pico', 'erect'],
        'spookeez' => ['default', 'pico', 'erect'],
        'south' => ['default', 'pico', 'erect'],
        'monster' => ['default'],
        'pico' => ['default', 'pico', 'erect'],
        'philly-nice' => ['default', 'pico', 'erect'],
        'blammed' => ['default', 'pico', 'erect'],
        'satin-panties' => ['default', 'erect'],
        'high' => ['default', 'erect'],
        'milf' => ['default'],
        'cocoa' => ['default', 'pico', 'erect'],
        'eggnog' => ['default', 'pico', 'erect'],
        'winter-horrorland' => ['default'],
        'senpai' => ['default', 'pico', 'erect'],
        'roses' => ['default', 'pico', 'erect'],
        'thorns' => ['default', 'erect'],
        'ugh' => ['default', 'pico', 'erect'],
        'guns' => ['default', 'pico'],
        'stress' => ['default', 'pico'],
        'darnell' => ['default', 'bf', 'erect'],
        'lit-up' => ['default', 'bf'],
        '2hot' => ['default'],
        'blazin' => ['default'],
        'spaghetti' => ['default']
    ];

    public static function calculateXP():Int
    {
        var totalXP:Int = 0;

        /**
         * SONGS
         */
        var baseGameSongIDs:Array<String> = SongRegistry.instance.listBaseGameEntryIds();
        baseGameSongIDs.remove('test');

        for (songID in baseGameSongIDs)
        {
            var songVariations:Array<String> = SongRegistry.instance.fetchEntry(songID).variations;
            songVariations = songVariations.filter(function(variationID:String):Bool
            {
                return VALID_SONG_VARIATIONS.get(songID).contains(variationID);
            });

            final result:Array<Dynamic> = getSongXP(songID, songVariations);
            totalXP += result[0];
            trace('Song $songID: $result');
        }

        /**
         * PINS
         */
        final commons:Array<Dynamic> = getPinXP(COMMON_PINS, 2);
        totalXP += commons[0];
        trace('Common pins: $commons');

        final uncommons:Array<Dynamic> = getPinXP(UNCOMMON_PINS, 4);
        totalXP += uncommons[0];
        trace('Uncommon pins: $uncommons');

        final rares:Array<Dynamic> = getPinXP(RARE_PINS, 8);
        totalXP += rares[0];
        trace('Rare pins: $rares');

        final epics:Array<Dynamic> = getPinXP(EPIC_PINS, 15);
        totalXP += epics[0];
        trace('Epic pins: $epics');

        final legendaries:Array<Dynamic> = getPinXP(LEGENDARY_PINS, 25);
        totalXP += legendaries[0];
        trace('Legendary pins: $legendaries');

        final mythics:Array<Dynamic> = getPinXP(MYTHIC_PINS, 40);
        totalXP += mythics[0];
        trace('Mythic pins: $mythics');

        xp = totalXP;
        
        return totalXP;
    }

    public static function getPinXP(pinArray:Array<String>, xpPer:Int):Array<Dynamic>
    {
        var total:Int = 0;
        var cap:Int = 0;
        for (pin in pinArray)
        {
            if (FBSave.hasPin(pin))
            {
                total += xpPer;
            }
            cap += xpPer;
        }
        return [total, cap, total / cap];
    }

    public static function getSongXP(songID:String, variations:Array<String>):Array<Dynamic>
    {
        var total:Int = 0;
        var cap:Int = 0;
        for (variationID in variations)
        {
            if (variationID == 'erect')
            {
                if (Save.instance.getSongScore(songID, 'nightmare', variationID).score > 0)
                {
                    total += 7;
                }
                else if (Save.instance.getSongScore(songID, 'erect', variationID).score > 0)
                {
                    total += 4;
                }
                cap += 7;
            }
            else
            {
                if (Save.instance.getSongScore(songID, 'hard', variationID).score > 0)
                {
                    total += 5;
                }
                else if (Save.instance.getSongScore(songID, 'normal', variationID).score > 0)
                {
                    total += 3;
                }
                else if (Save.instance.getSongScore(songID, 'easy', variationID).score > 0)
                {
                    total += 1;
                }
                cap += 5;
            }
        }
        return [total, cap, total / cap];
    }
}