package options;

class IconSettingsSubState extends BaseOptionsMenu
{
	public function new()
	{
		title = Language.getPhrase('icon_menu', 'Icon Settings');
		rpcTitle = 'Icon Settings Menu'; //for Discord Rich Presence

		var option:Option = new Option('Win Icons',
			'If checked, icons with a third "winning" frame use it:\nBF at 85-100% health, the opponent at 15-0%.\n(Icon image must be 450x150, three frames of 150x150)',
			'winIcons',
			BOOL);
		addOption(option);

		var option:Option = new Option('Icons Near Bar',
			'If checked, the icons stay at the two ends of the health bar\ninstead of following the point where the colors meet.',
			'iconsNearBar',
			BOOL);
		addOption(option);


		super();
	}
}
