import funkin.menus.TitleState;

static var redirectStates:Map<FlxState, string> = [
	MainMenuState => 'mainmenu',
	TitleState => 'mainmenu'
];

function preStateSwitch()
{
	for(redirectState in redirectStates.keys())
		if(Std.isOfType(FlxG.game._requestedState, redirectState))
			FlxG.game._requestedState = new ModState(redirectStates.get(redirectState));
}