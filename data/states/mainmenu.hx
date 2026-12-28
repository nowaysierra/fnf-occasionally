import funkin.options.OptionsMenu;
import funkin.editors.EditorPicker;

import funkin.menus.ModSwitchMenu;
import funkin.menus.credits.CreditsMain;

import funkin.menus.FreeplayState;
import flixel.addons.display.FlxBackdrop;

import flixel.addons.display.FlxGridOverlay;
import flixel.util.FlxAxes;

import flixel.tweens.FlxEase;
import flixel.effects.FlxFlicker;

var menuItems;
var curSelected = 0;
var leaving = false;
static var hasFlashed = false;
var bgs = [];

function create(){
    var grid = FlxGridOverlay.create(22, 22, 1280, 720, true, 0xFFA3A3A3, 0xFF292929);
    
    var backdrop = new FlxBackdrop(grid.pixels, FlxAxes.XY);
        backdrop.velocity.y = 35;
        backdrop.velocity.x = 95;
        backdrop.alpha = 0.5;
    
    var vignette = new FlxSprite();
    vignette.loadGraphic(Paths.image("vignette"));
    vignette.setGraphicSize(1920, 1080);
    vignette.screenCenter();
    
    var blackb = new FlxSprite();
        blackb.loadGraphic(Paths.image("blackbars"));

    var littlebob = new FlxSprite();
    littlebob.loadGraphic(Paths.image("menuportraits/littlebob"));
    littlebob.setGraphicSize(700, 750);
    littlebob.x = 280;
    littlebob.y = -400;

    var logo = new FlxSprite();
    logo.loadGraphic(Paths.image("logo"));
    logo.setGraphicSize(380, 235);
    logo.x = 50;
    logo.y = 56;

    var bg2 = new FlxSprite();
    bg2.loadGraphic(Paths.image("test"));
    bg2.x = 10;

    var flashw = new FlxSprite();
    flashw.makeGraphic(FlxG.width, FlxG.height, 0xFFFFFFFF);

    var bgNames = ["gradient", "gradient1", "gradient2"];

    for (i in 0...bgNames.length) {
    var b = new FlxSprite();
    b.loadGraphic(Paths.image(bgNames[i]));
    b.setGraphicSize(1920, 1080);
    b.screenCenter();
    b.alpha = (i == 0) ? 1 : 0;
    bgs.push(b);
    add(b);
}
    add(backdrop);
    add(bg2);
    add(vignette);
    add(blackb);
    add(logo);

    var names = ["freeplay", "options", "credits"];

    menuItems = new FlxTypedGroup();
    add(menuItems);


        for (i in 0...names.length) {
        var item = new FlxSprite(0, 300 + (i * 120));
        item.frames = Paths.getFrames("menus/mainmenu/" + names[i]);
        item.animation.addByPrefix("idle", names[i] + " basic", 24);
        item.animation.addByPrefix("selected", names[i] + " white", 24);
        item.animation.play("idle");
        item.scale.set(0.8, 0.8);
        item.updateHitbox();
        item.antialiasing = true;
            if (!hasFlashed) {
             item.x = -600;
                FlxTween.tween(item, {x: 50}, 0.8, {ease:FlxEase.quartOut, startDelay:0.3 + (0.1 * i)});
            } else {
        item.x = 50;
    }

        item.ID = i;
        menuItems.add(item);
    }

    if (FlxG.sound.music == null || !FlxG.sound.music.playing)
    FlxG.sound.playMusic(Paths.music("freakyMenu"), 0.5);

    changeSelection(0);

    if(!hasFlashed) {
    add(flashw);
    FlxTween.tween(flashw, {alpha: 0}, 1, {startDelay: 0.3});
    } else {}

    hasFlashed = true;
}

function changeSelection(change) {
    curSelected += change;

    if (curSelected < 0)
        curSelected = menuItems.length - 1;
    if (curSelected >= menuItems.length)
        curSelected = 0;
    
    FlxG.sound.play(Paths.sound("menu/scroll"), 0.7);

    for (item in menuItems.members) {
        if (item.ID == curSelected) {
            item.animation.play("selected");
            FlxTween.cancelTweensOf(item.scale);
            item.scale.set(0.95, 0.95);
            FlxTween.tween(item.scale, {x: 0.8, y: 0.8}, 0.5, {ease:FlxEase.quartOut});
            item.alpha = 1;
            for (i in 0...bgs.length) {
            FlxTween.cancelTweensOf(bgs[i]);
              FlxTween.tween(bgs[i], {alpha: (i == curSelected) ? 1 : 0}, 0.3, {ease: FlxEase.quadOut});
}

        } else {
            item.animation.play("idle");
                item.alpha = 0.6;

    }
}
}

function update(elapsed) {
    
    if (subState != null)
    return;

    if (controls.UP_P)
        changeSelection(-1);
    if (controls.DOWN_P)
        changeSelection(1);

    if (controls.SWITCHMOD)
    openSubState(new ModSwitchMenu());

    if (FlxG.keys.justPressed.SEVEN)
        openSubState(new EditorPicker());

    if (controls.ACCEPT && !leaving) {
        leaving = true;
        FlxFlicker.flicker(menuItems.members[curSelected], 1, 0.06, false);
        for (item in menuItems.members) {
        if (item.ID != curSelected) {
        FlxTween.cancelTweensOf(item);
        FlxTween.tween(item, {alpha: 0}, 0.5, {ease: FlxEase.quadOut});
    }
}
        FlxG.sound.play(Paths.sound("menu/confirm"), 0.7);

     new FlxTimer().start(1, function(t) {
        switch (curSelected) {
            case 0: FlxG.switchState(new FreeplayState());
            case 1: FlxG.switchState(new OptionsMenu());
            case 2: FlxG.switchState(new CreditsMain());
        }
    });
}
}