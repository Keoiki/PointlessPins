package funkbucks.objects.ui;

import balphabet.BAText;
import flixel.FlxG;
import flixel.FlxSprite;
import flixel.addons.display.FlxSliceSprite;
import flixel.math.FlxRect;
import flixel.tweens.FlxEase;
import flixel.tweens.FlxTween;
import funkin.assets.Assets;
import funkin.assets.Paths;
import funkin.audio.FunkinSound;
import funkin.group.FunkinGroup;
import funkin.util.ReflectUtil;

class MoneyHUD extends FunkinGroup<FlxSprite>
{
    public var buckText:BAText;
    public var jewelText:BAText;
    public var background:FlxSliceSprite;

    public var currentDisplayBucks:Bool = false;
    public var currentDisplayJewels:Bool = false;
    public var currentBGAlpha:Float = 0.75;

    var buckDiffText:BAText;
    var jewelDiffText:BAText;

    final DEFAULT_BACKGROUND_ALPHA:Float = 0.75;

    public function new(x:Float, y:Float)
    {
        super(x, y);

        background = new FlxSliceSprite(Assets.getBitmapData(Paths.image('ui/funkbucks/dialogue/speaker-round')), FlxRect.get(32, 0, 238, 60), 500, 64);
        background.localX = -background.width;
        background.localY = -14;
        background.scrollFactor.set(0, 0);
        background.stretchLeft = true;
        background.stretchRight = true;
        background.color = 0xFF000000;
        background.localAlpha = 0.75;
        this.add(background);

        buckText = new BAText(0, 0, '<b>${FBSave.getFunkBucks()}</b> ${FBIcon.Buck}');
        buckText.alignment = "right";
        buckText.localScale.set(0.65, 0.65);
        buckText.setScrollFactor(0, 0);
        this.add(buckText);
        
        jewelText = new BAText(0, 0, '<b><c=82E9FF>${FBSave.getMelodyStones()}</c></b> ${FBIcon.Jewel}');
        jewelText.alignment = "right";
        jewelText.localScale.set(0.65, 0.65);
        jewelText.setScrollFactor(0, 0);
        jewelText.localX = -(buckText.width - 64);
        this.add(jewelText);

        buckDiffText = new BAText(0, 0, "");
        buckDiffText.alignment = "center";
        buckDiffText.localScale.set(0.4, 0.4);
        buckDiffText.setScrollFactor(0, 0);
        this.add(buckDiffText);

        jewelDiffText = new BAText(0, 0, "");
        jewelDiffText.alignment = "center";
        jewelDiffText.localScale.set(0.4, 0.4);
        jewelDiffText.setScrollFactor(0, 0);
        this.add(jewelDiffText);

        background.localX = -background.width + 15;

        background.localAlpha = 0;
        buckText.localAlpha = 0;
        jewelText.localAlpha = 0;

        setDisplay(true, true);
    }

    var buckSoundTimer:Float;
    override function update(elapsed:Float)
    {
        this.cameras = [FlxG.cameras.list[FlxG.cameras.list.length - 1]];

        if (FlxG.keys.justPressed.F9)
        {
            setDisplay(FlxG.keys.pressed.CONTROL, FlxG.keys.pressed.ALT);
        }

        if (FlxG.keys.justPressed.F10)
        {
            if (FlxG.keys.pressed.CONTROL)
            {
                showBuckChange(FlxG.random.int(-1000, 1000));
            }
            else if (FlxG.keys.pressed.ALT)
            {
                showJewelChange(FlxG.random.int(-1000, 1000));
            }
            else if (FlxG.keys.pressed.SHIFT)
            {
                insufficientFunds(true, true);
            }
        }

        if (background.localAlpha <= 0.01)
        {
            background.width = 1;
        }

        if (buckSoundTimer > 0)
        {
            buckSoundTimer -= elapsed;
            buckSoundTimer = Math.max(0, buckSoundTimer);
        }

        super.update(elapsed);
    }

    // Stupid ass fix variable because Better Alphabet object's scale isn't updated in time, curse you FunkinGroup!
    var init:Bool = true;
    public function setDisplay(showBucks:Null<Bool>, showJewels:Null<Bool>, ?bgAlpha:Null<Float>):Void
    {
        if (showBucks != null)
        {
            currentDisplayBucks = showBucks;
            if (showBucks)
            {
                FlxTween.tween(buckText, { localAlpha: 1 }, 1, { ease: FlxEase.cubeOut });
            }
            else
            {
                FlxTween.tween(buckText, { localAlpha: 0 }, 1, { ease: FlxEase.cubeOut });
                if ((showJewels || currentDisplayJewels) && showJewels)
                {
                    FlxTween.tween(jewelText, { localX: 0 }, 1, { ease: FlxEase.cubeOut });
                }
            }
        }

        if (showJewels != null)
        {
            currentDisplayJewels = showJewels;
            if (showJewels)
            {
                FlxTween.tween(jewelText, { localAlpha: 1 }, 1, { ease: FlxEase.cubeOut });
                if (showBucks || currentDisplayBucks)
                {
                    FlxTween.tween(jewelText, { localX: -(buckText.width * (init ? buckText.localScale.x : 1) + 20) }, 1, { ease: FlxEase.cubeOut });
                }
            }
            else
            {
                if (currentDisplayBucks)
                {
                    FlxTween.tween(jewelText, { localX: 0 }, 1, { ease: FlxEase.cubeOut });
                }
                FlxTween.tween(jewelText, { localAlpha: 0 }, 1, { ease: FlxEase.cubeOut, onComplete: (_:FlxTween) ->
                {
                    jewelText.localX = 0;
                }});
            }
        }

        // You can pass in these as null to keep their respective displays,
        // but we need these to not be null after this point.
        showBucks ??= currentDisplayBucks;
        showJewels ??= currentDisplayJewels;

        var updateBGWidth:Bool = showBucks || showJewels;
        
        if (!showBucks && !showJewels)
        {
            bgAlpha = 0;
        }
        else if (bgAlpha == null && updateBGWidth)
        {
            bgAlpha = DEFAULT_BACKGROUND_ALPHA;
        }

        if (bgAlpha != null)
        {
            currentBGAlpha = bgAlpha;
            FlxTween.completeTweensOf(background.localAlpha);
            FlxTween.tween(background, { localAlpha: bgAlpha }, 1, { ease: FlxEase.cubeOut });
        }

        if (updateBGWidth)
        {
            final desiredWidth:Float = (showBucks ? buckText.width * (init ? buckText.localScale.x : 1) + 30 : 0) + (showJewels ? jewelText.width * (init ? jewelText.localScale.x : 1) + 30 : 0);
            FlxTween.completeTweensOf(background);
            FlxTween.tween(background, { width: desiredWidth }, 0.95, { ease: FlxEase.cubeOut, onUpdate: (_:FlxTween) ->
            {
                background.localX = -background.width + 15;
            }, onComplete: (_:FlxTween) ->
            {
                background.localX = -background.width + 15;
            }});
        }

        init = false;
    }

    public function showBuckChange(diff:Float, ?noAnim:Bool = false):Void
    {
        if (!currentDisplayBucks)
        {
            buckText.text = '<b>${FBSave.getFunkBucks()}</b> ${FBIcon.Buck}';
            return;
        }

        FlxTween.completeTweensOf(buckText);
        FlxTween.cancelTweensOf(buckDiffText);

        var prefix:String = "";
        var _color:String = "FFFFFF";
        var sound:String = "";

        if (diff != 0)
        {
            if (diff > 0)
            {
                prefix = "+";
                _color = "2BFF31";
                sound = "favorite";
            }
            else
            {
                _color = "FF4C50";
                sound = "unfavorite";
            }
        }

        buckDiffText.localX = -(buckText.width / 2) - 10;
        buckDiffText.localY = 40;
        buckDiffText.text = '<b><c=$_color>$prefix$diff</c></b>';
        FlxTween.tween(buckDiffText, { localY: 60 }, 4, { ease: FlxEase.circOut });
        FlxTween.tween(buckDiffText, { localAlpha: 1 }, 0.2, { ease: FlxEase.cubeOut });
        FlxTween.tween(buckDiffText, { localAlpha: 0 }, 1, { startDelay: 3, ease: FlxEase.cubeOut });

        if (noAnim)
        {
            FlxTween.tween(buckText, { localY: 16 }, 0.6, { ease: FlxEase.bounceOut, type: 16 });
            if (currentDisplayJewels) FlxTween.tween(jewelText, { localX: -(buckText.width + 20) }, 1, { ease: FlxEase.cubeOut });
            if (sound != "") FunkinSound.playOnce('ui/freeplay/sounds/$sound');
            setDisplay(null, null, currentBGAlpha);
        }
        else
        {
            final prevTotal:Float = FBSave.getFunkBucks() - diff;
            final easeToUse:Null<Float->Float> = ReflectUtil.field(FlxEase, 'quadOut');
            FlxTween.num(prevTotal, FBSave.getFunkBucks(), 1.5, { ease: easeToUse, onComplete: function(_:FlxTween)
            {
                buckText.text = '<b>${FBSave.getFunkBucks()}</b> ${FBIcon.Buck}';
                FlxTween.tween(buckText, { localY: 0 }, 1, { ease: FlxEase.cubeOut });
                if (currentDisplayJewels) FlxTween.tween(jewelText, { localX: -(buckText.width + 20) }, 1, { ease: FlxEase.cubeOut });
                setDisplay(null, null, currentBGAlpha);
            }},
            updateBuckValue);
        }
    }

    var _prevBuckValue:Int = 0;
    function updateBuckValue(value:Float):Void
    {
        if (_prevBuckValue != Math.ceil(value))
        {
            buckText.text = '<b>${Math.ceil(value)}</b> ${FBIcon.Buck}';
            buckText.localY += 1 / 25;
            if (buckSoundTimer <= 0.0)
            {
                FunkinSound.playOnce('ui/freeplay/sounds/favorite');
                buckSoundTimer = 0.035;
            }
        }
        _prevBuckValue = Math.ceil(value);
    }

    public function showJewelChange(diff:Float):Void
    {
        jewelText.text = '<b><c=82E9FF>${FBSave.getMelodyStones()}</c></b> ${FBIcon.Jewel}';

        if (!currentDisplayJewels) return;

        FlxTween.completeTweensOf(jewelText);
        FlxTween.cancelTweensOf(jewelDiffText);

        FlxTween.tween(jewelText, { localY: 16 }, 0.6, { ease: FlxEase.bounceOut, type: 16 });

        var prefix:String = "";
        var _color:String = "FFFFFF";
        var sound:String = "";

        if (diff != 0)
        {
            if (diff > 0)
            {
                prefix = "+";
                _color = "2BFF31";
                sound = "bluejewel";
            }
            else
            {
                _color = "FF4C50";
                sound = "bluejewel";
            }
        }

        jewelDiffText.localX = jewelText.localX - (jewelText.width / 2) - 10;
        jewelDiffText.localY = 40;
        jewelDiffText.text = '<b><c=$_color>$prefix$diff</c></b>';
        FlxTween.tween(jewelDiffText, { localY: 60 }, 4, { ease: FlxEase.circOut });
        FlxTween.tween(jewelDiffText, { localAlpha: 1 }, 0.2, { ease: FlxEase.cubeOut });
        FlxTween.tween(jewelDiffText, { localAlpha: 0 }, 1, { startDelay: 3, ease: FlxEase.cubeOut });
        if (sound != "") FunkinSound.playOnce('ui/funkbucks/sounds/$sound');

        setDisplay(null, null, currentBGAlpha);
    }

    public function insufficientFunds(bucks:Bool, jewels:Bool):Void
    {
        // Why are you calling this when both are false?
        if (!bucks && !jewels) return;

        if (bucks && currentDisplayBucks)
        {
            FlxTween.completeTweensOf(buckText);
            FlxTween.tween(buckText, { localX: buckText.localX + FlxG.random.int(-20, 20) }, 1, { ease: FlxEase.cubeOut, type: 16 });
            buckText.forEach((letter) ->
            {
                FlxTween.color(letter, 0.5, 0xFFFF0000, 0xFFFFFFFF);
            });
        }

        if (jewels && currentDisplayJewels)
        {
            FlxTween.completeTweensOf(jewelText);
            FlxTween.tween(jewelText, { localX: jewelText.localX + FlxG.random.int(-20, 20) }, 1, { ease: FlxEase.cubeOut, type: 16 });
            jewelText.forEach((letter) ->
            {
                FlxTween.color(letter, 0.5, 0xFFFF0000, letter.curLetter.colored ? 0xFFFFFFFF : 0xFF82E9FF);
            });
        }
        
        FunkinSound.playOnce('ui/character-select/sounds/locked', 0.5);
    }

    /**
     * Use when state changes are about to happen, to make sure the HUD appears proper, easily testable by going from the Shop to Title State really quick.
     **/
    public function quickFinishTweens():Void
    {
        FlxTween.completeTweensOf(background);
        FlxTween.completeTweensOf(buckText);
        FlxTween.completeTweensOf(jewelText);
        FlxTween.completeTweensOf(buckDiffText);
        FlxTween.completeTweensOf(jewelDiffText);
    }

    override function destroy():Void
    {
        background.destroy();
        buckText.destroy();
        jewelText.destroy();
        buckDiffText.destroy();
        jewelDiffText.destroy();
        super.destroy();
    }
}