package funkbucks.objects;

import flixel.FlxG;
import flixel.math.FlxMath;
import funkbucks.FBSave;
import funkbucks.FBUtil;
import funkbucks.FunkBucks;
import funkin.graphics.FunkinSprite;
import funkin.util.ReflectUtil;

/**
 * Changed from the previous iteration, boxes now roll their rewards themselves, instead of the Box Menu doing it.
 */
class BoxSprite extends FunkinSprite
{
	var pinData:Array<PinRarity>;
    var boxData:Array<BoxData>;
    var boxDataIndex:Int = 0;

    public var bID:String;
    public var name:String;
    public var description:String;
    public var price:Int;
    public var revealTime:Int;
    public var chances:Array<Array<Dynamic>>;

    public var totalWeight:Int;

    public var angerModifier:Float = 1.0;
    public var discountModifier:Float = 1.0;

    override public function new(x:Float, y:Float)
    {
        pinData = FunkBucks.pinData;
        boxData = FunkBucks.boxData;

        super(x, y, 'ui/funkbucks/boxes/${boxData[0].id}', {
            applyStageMatrix: true,
            useRenderTexture: true
        });
        updateBoxInfo(0);
    }

    public function updateBoxInfo(change:Int = 0, forceSpecial:Bool = false):Void
    {
        boxDataIndex = FBUtil.wrapAround(boxDataIndex + change, 0, boxData.length - 1);
        while ((boxData[boxDataIndex].special ?? false) && !forceSpecial)
        {
            boxDataIndex = FBUtil.wrapAround(boxDataIndex + FlxMath.signOf(change), 0, boxData.length - 1);
        }

        bID = boxData[boxDataIndex].id;
        name = boxData[boxDataIndex].name;
        description = boxData[boxDataIndex].description;
        revealTime = boxData[boxDataIndex].revealTime;
        chances = boxData[boxDataIndex].chances;
        totalWeight = 0;

        for (weight in chances)
        {
            totalWeight += weight[1];
        }

        updatePrice();

        if (change != 0)
        {
            loadTextureAtlas('ui/funkbucks/boxes/$bID', null, {
                applyStageMatrix: true,
                useRenderTexture: true
            });
        }

        animation.play("Closed", true);
        animation.curAnim.looped = true;
    }

    public function updateBoxInfoByID(id:String, forceSpecial:Bool = false):Void
    {
        for (i in 0...boxData.length)
        {
            if (boxData[i].id == id)
            {
                updateBoxInfo(i - boxDataIndex, forceSpecial);
                return;
            }
        }
    }

    public function updatePrice():Void
    {
        if (FBSave.getFreeBoxCount(bID) > 0)
        {
            price = 0;
            discountModifier = 0.0;
        }
        else
        {
            price = boxData[boxDataIndex].cost;

            var opheliaAnger:Int = FBSave.getOpheliaAnger();
            if (opheliaAnger > 0)
            {
                angerModifier = 1.0 + (0.2 * opheliaAnger);
                price += Math.floor(price * (angerModifier - 1.0));
            }
            else
            {
                angerModifier = 1.0;
            }

            var discount:Float = FunkBucks.getBoxDiscount();
            price = Math.floor(price * discount);
            discountModifier = (1 - discount) * 100;
        }
    }

    public function rollRandomRarityPin():String
    {
        var rarities:Array<String> = getRarities();
        var odds:Array<Float> = getOdds();
        var resultingRarity:String = rarities[FlxG.random.weightedPick(odds)];
        var rarityPins:Array<String> = FunkBucks.fetchAllPinsByRarity(resultingRarity, false);
        var randomPin = rarityPins[FlxG.random.int(0, rarityPins.length - 1)];
        return randomPin;
    }

    function getRarities():Array<String>
    {
        var rarities:Array<String> = [];
        for (i in 0...chances.length)
        {
            rarities.push(chances[i][0]);
        }
        return rarities;
    }

    function getOdds():Array<Float>
    {
        var odds:Array<Float> = [];
        for (i in 0...chances.length)
        {
            odds.push(chances[i][1]);
        }
        return odds;
    }
}