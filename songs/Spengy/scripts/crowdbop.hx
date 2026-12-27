var asset;
var restY;

function postCreate() {
    asset = stage.getSprite("sprite_4");
    restY = asset.y;
}

function beatHit(curBeat) {
    FlxTween.cancelTweensOf(asset);
    asset.y = restY + 100;
    FlxTween.tween(asset, {y: 425}, 0.7, {ease: FlxEase.quartOut});
}