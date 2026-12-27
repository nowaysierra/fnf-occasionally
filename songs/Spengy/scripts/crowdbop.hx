var asset;
var restY;

function postCreate() {
    asset = stage.getSprite("sprite_4");
    restY = asset.y;
}

function beatHit(curBeat) {
    if (Conductor.songPosition < 0)
        return;

    FlxTween.cancelTweensOf(asset);
    asset.y = restY + 100;
    FlxTween.tween(asset, {y: 400}, 0.7, {ease: FlxEase.quintOut});
}