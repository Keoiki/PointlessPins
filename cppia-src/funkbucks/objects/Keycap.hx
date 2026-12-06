package funkbucks.objects;

import balphabet.BAText;
import flixel.addons.display.FlxSliceSprite;
import flixel.math.FlxRect;
import funkin.assets.Assets;
import funkin.assets.Paths;
import funkin.group.FunkinGroup;

/**
 * This class displays a cool keycap sprite with a letter.
 */
class Keycap extends FunkinGroup<Dynamic>
{
    public var keycap:FlxSliceSprite;
    public var letter:BAText;

    public function new(x:Float, y:Float, character:String, ?keywidth:Null<Float> = 70, ?isUI:Null<Bool> = true):Void
    {
        super(x, y);

        keycap = new FlxSliceSprite(Assets.getBitmapData(Paths.image('ui/funkbucks/keycap-70x70.png')), FlxRect.get(13, 0, 44, 70), keywidth, 70);
        keycap.zIndex = this.zIndex;
        this.add(keycap);

        letter = new BAText(0, 0, character);
        letter.alignment = 'center';
        letter.localX = keycap.width / 2;
        letter.localY = 10;
        letter.localScale.set(0.6, 0.6);
        letter.zIndex = this.zIndex + 1;
        this.add(letter);

        if (isUI)
        {
            keycap.scrollFactor.set();
            letter.setScrollFactor();
        }
    }

    override function update(elapsed:Float):Void
    {
        this.visible = !FunkBucks.isMouseActive;

        super.update(elapsed);
    }
}