package funkbucks.objects.shop;

import balphabet.BAText;
import flixel.FlxSprite;
import funkbucks.FBSave;
import funkbucks.FunkBucks;
import funkbucks.FunkXP;
import funkin.graphics.FunkinSprite;
import funkin.group.FunkinGroup;

class StatsSheet extends FunkinGroup<FlxSprite>
{
    public function new(x:Float, y:Float):Void
    {
        super(x, y);

        var statsPaper:FunkinSprite = new FunkinSprite(0, 0).loadTexture("ui/funkbucks/shop/stats-sheet");
        statsPaper.zIndex = 0;
        statsPaper.localX = -19;
        statsPaper.localY = -60;
        this.add(statsPaper);

        var statNames:BAText = new BAText(0, 0, '${FBIcon.Buck} FunkBucks earned:
${FBIcon.Jewel} Melody Stones earned:
${FBIcon.Boxes} Total Boxes opened:
${FBIcon.CardboardBox} Cardboard Boxes opened:
${FBIcon.SmallGiftbox} Small Giftboxes opened:
${FBIcon.FancyCoffret} Fancy Coffrets opened:
${FBIcon.GlimmeringPouch} Glimmering Pouches opened:
${FBIcon.Calendar} Daily Songs completed:
<s=0.75>LVL: ${FunkXP.level} - ${FunkXP.xp % 100} / 100 XP</s>', { baseColor: "2D2E48" });
        statNames.zIndex = 1;
        statNames.localScale.set(0.5, 0.5);
        this.add(statNames);

        var statCounts:BAText = new BAText(0, 0, '${FBSave.getFunkBucksTotal()}
${FBSave.getMelodyStonesTotal()}
${FBSave.getOpenedBoxCount("cardboard") + FBSave.getOpenedBoxCount("smallgiftbox") + FBSave.getOpenedBoxCount("fancycoffret") + FBSave.getOpenedBoxCount("glimmeringpouch")}
${FBSave.getOpenedBoxCount("cardboard")}
${FBSave.getOpenedBoxCount("smallgiftbox")}
${FBSave.getOpenedBoxCount("fancycoffret")}
${FBSave.getOpenedBoxCount("glimmeringpouch")}
${FBSave.getCompletedDailyCount()}', { baseColor: "2D2E48", alignment: "right" });
        statCounts.zIndex = 2;
        statCounts.localX = 700;
        statCounts.localScale.set(0.5, 0.5);
        this.add(statCounts);
    }
}