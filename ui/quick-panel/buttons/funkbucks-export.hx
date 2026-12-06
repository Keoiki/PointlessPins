package funkbucks.ui.quickpanel;

import funkbucks.ZipUtil;
import funkin.ui.quickpanel.PanelEntry;
import funkin.ui.quickpanel.PanelActions;

class FunkBucksExportPanelEntry extends PanelEntry
{
    public function new()
    {
        super('funkbucks-export');
    }

    override public function onAccept():Void
    {
        new ZipUtil(FlxG.keys.pressed.M).packageMod();
    }
}