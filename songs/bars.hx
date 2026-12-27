var topBar;
var bottomBar;

function create() {
    var barHeight = 130;

    topBar = new FlxSprite(0, -90);
    topBar.makeGraphic(FlxG.width, barHeight, 0xFF000000);
    topBar.cameras = [camHUD];
    add(topBar);

    bottomBar = new FlxSprite(0, FlxG.height - 50);
    bottomBar.makeGraphic(FlxG.width, barHeight, 0xFF000000);
    bottomBar.cameras = [camHUD];
    add(bottomBar);
}