package funkbucks;

import funkin.util.FileUtil.FileUtilSandboxed as FileUtil;
import funkin.util.FileUtil.FileWriteMode;
import haxe.zip.Entry;
import lime.utils.Bytes;
using StringTools;

/**
 * i'm tired of zipping this mod manually
 * this could be a .ps1 script but they're scary looking
 */
class ZipUtil
{
    final EXCLUDED_FILES:Array<String> =
    [
        '.gitattributes',
        '.gitignore',
        'astc-data.json',
        'planned-changelog.md',
        'build.ps1',
        'funkbucks_classes.info',
        'version.txt',
        'data/funkbucks/awards.json',
        'scripts/import.hx',
        'scripts/PinStickerPack.hx',
        'ui/quick-panel/buttons/funkbucks-export.hx',
        'ui/quick-panel/buttons/funkbucks-export.json'
    ];

    final EXCLUDED_FOLDERS:Array<String> =
    [
        '.git',
        'astc-images/',
        'fla/',
        'fla-public/',
        'music/',
        'old/',
        'unused/',
        'shared/',
        'export/',
        'data/characters/',
        'data/stickerpacks/',
        'scripts/awards/',
        'scripts/characters/',
        'scripts/dialog/',
        'scripts/objects/',
        'scripts/shaders/',
        'cppia-src/'
    ];

    final EXCLUDED_FILE_EXT:Array<String> =
    [
        '.zip',
        '.fnfmod'
    ];

    final PATH:String = 'mods/PointlessPins/';

    var ASTC_EXCLUDES:Array<String> = [];
    var exportToMobile:Bool = false;
    var zipEntries:Array<Entry> = [];

    public function new(mobile:Bool = false):Void
    {
        exportToMobile = mobile;

        ASTC_EXCLUDES = FileUtil.readJSONFromPath('$PATH/astc-data.json').excludes;
    }

    /**
     * Packages the mod into a zip file. Mobile version images will adhere by the `astc-data.json` exclusion list.
     * Certain paths and files are ignored, since they're not required for the mod to function/shouldn't be public. (such as the whole fla folder :skull:)
     */
    public function packageMod():Void
    {
        final exportPath:String = '$PATH/export/pointlesspins-2_0_0${(exportToMobile ? '-mobile' : '-desktop')}-wip.fnfmod';
        makeEntries(PATH);
        FileUtil.saveFilesAsZIPToPath(zipEntries, exportPath, FileWriteMode.Force);
    }

    /**
     * Recursively create zip entries for all valid files.
     */
    function makeEntries(path:String):Void
    {
        final pathItems:Array<String> = readDirectory(path);
        for (item in pathItems)
        {
            if (!FileUtil.directoryExists(path + item))
            {
                var pathToUse:String = path;
                var itemToUse:String = item;

                if (exportToMobile && pathToUse.contains('images/') && itemToUse.endsWith('.png') && !containsAny(pathToUse.replace(PATH, '') + itemToUse, ASTC_EXCLUDES, true))
                {
                    pathToUse = pathToUse.replace('images/', 'astc-images/images/');
                    itemToUse = itemToUse.replace('.png', '.astc');
                }

                var bytes:Bytes = FileUtil.readBytesFromPath(pathToUse + itemToUse);
                pathToUse.replace('astc-images/', '');
                zipEntries.push(FileUtil.makeZIPEntryFromBytes(path.replace(PATH, '') + itemToUse, bytes));
            }
            else
            {
                makeEntries(path + item + '/');
            }
        }
    }

    /**
     * Reads a directory and automatically filters out excluded files and such.
     */
    function readDirectory(path:String):Array<String>
    {
        var entries:Array<String> = FileUtil.readDir(path);
        return entries.filter(function(entry:String):Bool
        {
            return !containsAny(path + entry, EXCLUDED_FILES) && !containsAny(path + entry, EXCLUDED_FOLDERS) && !containsAny(entry, EXCLUDED_FILE_EXT);
        });
    }

    /**
     * Check to see if a path contains any of the elements of a given array.
     */
    function containsAny(path:String, elements:Array<String>, astc:Bool = false):Bool
    {
        // Early return if we're checking for astc exclusions and there are none.
        if (astc && (ASTC_EXCLUDES == null || ASTC_EXCLUDES.length == 0)) return false;

        var containsElement:Bool = false;
        for (element in elements)
        {
            if (path.contains(element))
            {
                containsElement = true;
                break;
            }
        }
        return containsElement;
    }
}