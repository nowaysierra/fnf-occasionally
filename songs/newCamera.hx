import flixel.FlxObject;
import flixel.FlxObject.FlxCameraFollowStyle;

public var smoothedCamFollow:FlxObject;
public var finalCamFollow:FlxObject;
public var targetOffset:FlxObject;
public var followLerp:FlxObject;
public var _eventOffset:FlxObject;

public var smoothCamFollowMult:Float = 1;
public var followLerpMult:Float = 1;
public var offsetLerpMult:Float = 1;
public var displacementLerpSpeed:Float = 1;

public var preventCameraMovement:Bool = false;
public var camFollowEnabled:Bool = false;
public var cameraMovementTweening:Bool = false;

public function changeFollowObject(type:Int){
    type ??= 0;
    camFollowEnabled = type == 1;
    FlxG.camera.follow([finalCamFollow, camFollow][type], FlxCameraFollowStyle.LOCKON, [1, 0.04][type]);
}

public function setCamPos(x:Float, y:Float){
    x ??= 0;
    y ??= 0;

    for (obj in [camFollow, finalCamFollow, followLerp, smoothedCamFollow]) obj.setPosition(x, y);

    FlxG.camera.snapToTarget();
}

public var forceOnStart:Bool = true;

function postCreate(){
    if (forceOnStart){
        for (char in strumLines.members[curCameraTarget].characters){
            var camPos = char.getCameraPosition();
            camFollow.setPosition(camPos.x, camPos.y);
            FlxG.camera.snapToTarget();
        }
    }

    smoothedCamFollow = new FlxObject(camFollow.x, camFollow.y, 2, 2);
    finalCamFollow = new FlxObject(camFollow.x, camFollow.y, 2, 2);
    followLerp = new FlxObject(camFollow.x, camFollow.y, 2, 2);
    _eventOffset = new FlxObject(0, 0, 2, 2);
    targetOffset = new FlxObject(0, 0, 2, 2);

    FlxG.camera.follow(finalCamFollow, FlxCameraFollowStyle.LOCKON, 1);

    scripts.call('postCameraCreation');
}

public var cameraDisplacement:Float = 20;

public function getDisplacement(char:Character){
    var displacement = FlxPoint.get();

    if (char != null){
        var animName = char.getAnimName();
        if (animName != null)
            switch(animName.split('-')[0]){
                case 'singLEFT': displacement.x -= cameraDisplacement;
                case 'singDOWN': displacement.y += cameraDisplacement;
                case 'singUP': displacement.y -= cameraDisplacement;
                case 'singRIGHT': displacement.x += cameraDisplacement;
            }
    }

    return displacement;
}

var cameraOffset:FlxPoint = FlxPoint.get();

function postUpdate(elapsed:Float){
    smoothedCamFollow.setPosition(
        lerp(smoothedCamFollow.x, camFollow.x + _eventOffset.x, 0.1 * smoothCamFollowMult),
        lerp(smoothedCamFollow.y, camFollow.y + _eventOffset.y, 0.1 * smoothCamFollowMult)
    );

    if (!cameraMovementTweening){
        followLerp.setPosition(
            lerp(followLerp.x, smoothedCamFollow.x, 0.05 * followLerpMult),
            lerp(followLerp.y, smoothedCamFollow.y, 0.05 * followLerpMult)
        );
    }

    var displacement = curCameraTarget == -1 ? FlxPoint.get() : getDisplacement(strumLines.members[curCameraTarget].characters[0]);

    targetOffset.setPosition(
        lerp(targetOffset.x, displacement.x, displacementLerpSpeed),
        lerp(targetOffset.y, displacement.y, displacementLerpSpeed)
    );

    cameraOffset.set(
        lerp(cameraOffset.x, targetOffset.x, 0.04 * offsetLerpMult),
        lerp(cameraOffset.y, targetOffset.y, 0.04 * offsetLerpMult)
    );

    finalCamFollow.setPosition(
        followLerp.x + cameraOffset.x,
        followLerp.y + cameraOffset.y
    );

    if (camFollowEnabled){
        var strumline = strumLines.members[curCameraTarget];
        if (strumline != null && strumline.characters != null && strumline.characters[0] != null){
            var animName = strumline.characters[0].getAnimName();
            if (animName != null)
                switch(animName.split('-')[0]){
                    case 'singLEFT': camFollow.x -= cameraDisplacement;
                    case 'singDOWN': camFollow.y += cameraDisplacement;
                    case 'singUP': camFollow.y -= cameraDisplacement;
                    case 'singRIGHT': camFollow.x += cameraDisplacement;
                }
        }
    }
}

function startCameraTween(x:Float, y:Float, duration:Float, ease:String, easeParams:Dynamic){
    var tween = FlxTween.tween(followLerp, {x: x, y: y}, duration,{
            ease: CoolUtil.flxeaseFromString(ease, easeParams),
            onComplete: function(_){
                followLerp.setPosition(x, y);
                smoothedCamFollow.setPosition(x, y);
                camFollow.setPosition(x, y);
                finalCamFollow.setPosition(x + cameraOffset.x, y + cameraOffset.y);
                cameraMovementTweening = false;
            }
        }
    );

    eventsTween.set("cameraMovement", tween);
    cameraMovementTweening = true;
}

function onEvent(e){
    var event = e.event;

    switch e.event.name{
        case 'Camera Movement':
            e.cancel();

            var tween = eventsTween.get("cameraMovement");

            if (tween != null){
                if (tween.onComplete != null) tween.onComplete(tween);
                tween.cancel();
            }

            if (event.params[5] != null) _eventOffset.x = event.params[5];
            if (event.params[6] != null) _eventOffset.y = event.params[6];

            curCameraTarget = event.params[0];
            moveCamera();

            if (strumLines.members[curCameraTarget] != null){
                if (event.params[1] == false){
                    targetOffset.setPosition(0, 0);
                    cameraOffset.set(0, 0);

                    var camPos = strumLines.members[curCameraTarget].characters[0].getCameraPosition();

                    for (obj in [smoothedCamFollow, camFollow, followLerp]) obj.setPosition(camPos.x, camPos.y);
                    finalCamFollow.setPosition(camPos.x, camPos.y);
                    cameraMovementTweening = false;
                    FlxG.camera.snapToTarget();
                }
                else if (event.params[3] != null && event.params[3] != "CLASSIC"){
                    var camPos = strumLines.members[curCameraTarget].characters[0].getCameraPosition();
                    if (event.params[5] != null) camPos.x += event.params[5];
                    if (event.params[6] != null) camPos.y += event.params[6];
                    startCameraTween(camPos.x, camPos.y, (Conductor.stepCrochet / 1000) * (event.params[2] == null ? 4 : event.params[2]), event.params[3], event.params[4]);
                }
            }

        case 'Camera Position':
            e.cancel();

            var tween = eventsTween.get("cameraMovement");

            if (tween != null){
                if (tween.onComplete != null) tween.onComplete(tween);
                tween.cancel();
            }

            curCameraTarget = -1;

            var isOffset = event.params[6] == true;
            var targetX = isOffset ? camFollow.x + event.params[0] : event.params[0];
            var targetY = isOffset ? camFollow.y + event.params[1] : event.params[1];

            camFollow.setPosition(targetX, targetY);

            if (event.params[2] == false){
                for (obj in [smoothedCamFollow, camFollow, followLerp]) obj.setPosition(targetX, targetY);

                cameraMovementTweening = false;
                targetOffset.setPosition(0, 0);
                cameraOffset.set(0, 0);
                FlxG.camera.snapToTarget();
            }
            else if (event.params[4] != null && event.params[4] != "CLASSIC"){
                startCameraTween(targetX, targetY, (Conductor.stepCrochet / 1000) * (event.params[3] == null ? 4 : event.params[3]), event.params[4], event.params[5]);
            }
    }
}