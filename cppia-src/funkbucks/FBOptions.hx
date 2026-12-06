package funkbucks;

import funkbucks.FBSave;
import funkin.modding.events.ScriptEvent;
import funkin.modding.module.Module;
import funkin.ui.options.OptionsState;
import funkin.ui.options.OptionsState.OptionsMenuPageName;
import funkin.ui.options.PreferencesMenu;

@:access(funkbucks.FBSave)
class FBOptions extends Module
{
    public function new():Void
    {
        super("FBOptions", -200000, { state: OptionsState });
    }

    override public function onCreate(event:ScriptEvent):Void
    {
        if (FBSave.data.modifierText == null)
        {
            FBSave.data.modifierText = "percentage";
            FBSave.save();
        }
    }

    override public function onStateChangeEnd(event:StateChangeScriptEvent):Void
    {
        /*
        var state:OptionsState = cast(event.targetState, OptionsState);

        @:privateAccess
        // I can't solve an error on this line, so this'll all have to be commented out for now. May 0.9 bring easier option adding.
        var preferences:PreferencesMenu = state.optionsCodex.pages.get(OptionsMenuPageName.Preferences);
        if (preferences != null)
        {
            @:privateAccess
            preferences.createPrefItemEnum(
                "FunkBuck Modifier",
                "Changes how to display the FunkBuck modifier.",
                ["Percentage" => "percentage", "Multiplier" => "multiplier"],
                function(key:String, value:String):Void
                {
                    FBSave.data.modifierText = value;
                    FBSave.save();
                },
                switch (FBSave.data.modifierText)
                {
                    case "multiplier": "Multiplier";
                    default: "Percentage";
                }
            );
        }
        super.onStateChangeEnd(event);
        */
    }
}