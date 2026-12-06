package funkbucks.ui.quickpanel;

import funkin.ui.quickpanel.PanelEntry;
import funkin.ui.transition.FadeType;
import funkin.ui.transition.Transition;
import funkin.ui.transition.Transition.TransitionType;
import funkin.ui.quickpanel.QuickPanelState;
import funkin.ui.quickpanel.PanelActions;

class FunkBucksShopPanelEntry extends PanelEntry
{
    public function new()
    {
        super('funkbucks');
    }

    override public function onAccept():Void
    {
        QuickPanelState.stopMusic();
        Transition.switchState(() -> new funkbucks.states.Shop(), {
            assetQuery: funkbucks.states.Shop.queryAssets,
            transition: TransitionType.BlackWithThrobber(FadeType.Fade(North), FadeType.Fade(South))
        });
    }
}