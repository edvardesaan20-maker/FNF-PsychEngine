package options;

class HudSettingsSubState extends BaseOptionsMenu
{
	public function new()
	{
		title = Language.getPhrase('hud_menu', 'HUD Settings');
		rpcTitle = 'HUD Settings Menu'; //for Discord Rich Presence

		var option:Option = new Option('Custom HUD',
			'If checked, uses the ClayEngine HUD (time bar, side stats, icon bop).',
			'customHud',
			BOOL);
		addOption(option);

		var option:Option = new Option('Hide HUD',
			'If checked, hides most HUD elements.',
			'hideHud',
			BOOL);
		addOption(option);

		var option:Option = new Option('Time Bar:',
			"What should the Time Bar display?",
			'timeBarType',
			STRING,
			['Time Left', 'Time Elapsed', 'Song Name', 'Disabled']);
		addOption(option);

		var option:Option = new Option('Score Text Grow on Hit',
			"If unchecked, disables the Score text growing\neverytime you hit a note.",
			'scoreZoom',
			BOOL);
		addOption(option);

		var option:Option = new Option('Judgement Counter',
			'If checked, shows the amount of Sicks / Goods / Bads / Shits on the left side.',
			'judgementCounter',
			BOOL);
		addOption(option);

		var option:Option = new Option('NPS Counter',
			'If checked, shows your notes per second.',
			'npsCounter',
			BOOL);
		addOption(option);


		super();
	}
}
