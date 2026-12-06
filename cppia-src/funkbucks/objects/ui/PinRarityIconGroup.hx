package funkbucks.objects.ui;

import flixel.FlxState;
import flixel.util.FlxSort;
import funkbucks.FunkBucks;
import funkbucks.states.PinBoard;
import funkin.graphics.FunkinSprite;
import funkin.group.FunkinGroup;
import funkin.util.ReflectUtil;
import funkin.util.TouchUtil;
import openfl.filters.BitmapFilter;
import openfl.filters.DropShadowFilter;

class PinRarityIconGroup extends FunkinGroup<FunkinSprite>
{
    final SELECTED_FILTER:Array<BitmapFilter> =
    [
        new DropShadowFilter(0, 0, 0xFFFFFF, 1, 4, 4, 40, 1, false, false, false)
    ];

    final ICON_X_DIFF:Float = 100;

    public var currentRarity(default, set):String = "Common";

    public function set_currentRarity(value:String):String
    {
        currentRarity = value;
        for (i in 0...rarityObjects.length)
        {
            if (rarityOrder[i] == currentRarity)
            {
                rarityObjects[i].filters = SELECTED_FILTER;
                rarityObjects[i].localScale.set(1.2, 1.2);
                rarityObjects[i].localY = -rarityObjects[i].height - 10;
            }
            else
            {
                rarityObjects[i].filters = null;
                rarityObjects[i].localScale.set(1.0, 1.0);
                rarityObjects[i].localY = -rarityObjects[i].height;
            }
        }
        return currentRarity;
    }

    var rarityOrder:Array<String> = [];
    var rarityObjects:Array<FunkinSprite> = [];

    public var parentState:PinBoard;
    public var noControl:Bool = false;

    public function new(x:Float, y:Float)
    {
        super(x, y);

        var validRarities:Array<PinRarity> = FunkBucks.pinData.filter(function(rarity:PinRarity)
        {
            return rarity.pins.length > 0;
        });

        final rarityCount:Int = validRarities.length;
        for (i in 0...rarityCount)
        {
            var rarityIcon:FunkinSprite = new FunkinSprite(0, 0).loadTexture('ui/funkbucks/pin-board/rarities/${validRarities[i].name}');
            if (rarityIcon.frames == null) rarityIcon.loadTexture('ui/funkbucks/pin-board/rarities/Common');
            rarityIcon.localX = ICON_X_DIFF * i - ICON_X_DIFF / 2 * rarityCount + 10;
            rarityIcon.localY = -rarityIcon.height;
            this.add(rarityIcon);
            rarityOrder.push(validRarities[i].name);
            rarityObjects.push(rarityIcon);
        }
    }

    override function update(elapsed:Float):Void
    {
        super.update(elapsed);

        if (noControl || parentState == null) return;

        for (i in 0...rarityObjects.length)
        {
            if (TouchUtil.pressAction(rarityObjects[i], camera))
            {
                parentState.quickSwitchRarity(i - rarityOrder.indexOf(currentRarity));
            }
        }
    }
}